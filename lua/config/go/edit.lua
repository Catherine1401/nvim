-- Sinh và sửa code Go; ưu tiên gopls vì làm trên nội dung đang mở, không cần lưu file trước
local project = require("config.go.project")

local M = {}

-- Node thuộc một trong các loại: bao quanh con trỏ, không có thì node đầu tiên bắt đầu trên dòng hiện tại
local function find_node(types)
	local row = vim.fn.line(".") - 1
	local col = math.max(vim.fn.col(".") - 1, vim.fn.indent(".") > 0 and #vim.fn.getline("."):match("^%s*") or 0)
	local root = vim.treesitter.get_parser(0, "go"):parse()[1]:root()
	local function search(node)
		for child in node:iter_children() do
			local first, _, last = child:range()
			if first <= row and last >= row then
				if first == row and vim.tbl_contains(types, child:type()) then
					return child
				end
				local found = search(child)
				if found then
					return found
				end
			end
		end
	end
	local on_line = search(root)
	local node = root:named_descendant_for_range(row, col, row, col)
	while node and not vim.tbl_contains(types, node:type()) do
		node = node:parent()
	end
	return node or on_line, on_line
end

-- Chạy một code action của gopls tại node, không phụ thuộc con trỏ đang ở cột nào
local function apply_action(kind, node)
	local row, col = node:start()
	vim.lsp.buf.code_action({
		apply = true,
		context = { only = { kind }, diagnostics = {} },
		range = { start = { row + 1, col }, ["end"] = { row + 1, col } },
	})
end

function M.fill_struct()
	-- literal_value: phần tử viết tắt {...} trong slice hoặc map
	local around, on_line = find_node({ "composite_literal", "literal_value" })
	local same_line = around and around:start() == vim.fn.line(".") - 1
	local node = same_line and around or on_line or around
	if not node then
		return project.notify("Đặt con trỏ ở dòng có struct cần điền, ví dụ u := User{}")
	end
	apply_action("refactor.rewrite.fillStruct", node)
end

function M.fill_switch()
	local node = find_node({ "expression_switch_statement", "type_switch_statement" })
	if not node then
		return project.notify("Đặt con trỏ trong lệnh switch")
	end
	apply_action("refactor.rewrite.fillSwitch", node)
end

-- Tag của mọi field trong struct chứa con trỏ
local function struct_tags(kind)
	local node = find_node({ "type_declaration" })
	local fields = node and vim.treesitter.query.parse("go", "(field_declaration_list) @fields")
	for _, list in (fields and fields:iter_captures(node, 0) or function() end) do
		if list:named_child_count() > 0 then
			local first, last = list:named_child(0), list:named_child(list:named_child_count() - 1)
			local start_row, start_col = first:start()
			local end_row, end_col = last:end_()
			return vim.lsp.buf.code_action({
				apply = true,
				context = { only = { kind }, diagnostics = {} },
				-- Cột cuối tính cả ký tự đó; lố qua cuối dòng thì gopls từ chối
				range = { start = { start_row + 1, start_col }, ["end"] = { end_row + 1, end_col - 1 } },
			})
		end
	end
	project.notify("Đặt con trỏ trong một struct có field")
end

function M.add_tags()
	struct_tags("refactor.rewrite.addTags")
end

function M.remove_tags()
	struct_tags("refactor.rewrite.removeTags")
end

-- Chèn dòng "// Tên " phía trên khai báo rồi gõ tiếp
function M.comment()
	local node = find_node({ "function_declaration", "method_declaration", "type_declaration" })
	if not node then
		return project.notify("Đặt con trỏ trong hàm hoặc type cần viết comment")
	end
	local row = node:start()
	if row > 0 and vim.startswith(vim.fn.getline(row), "//") then
		vim.api.nvim_win_set_cursor(0, { row, 0 })
		return project.notify("Đã có comment ở đây", vim.log.levels.INFO)
	end
	local spec = node:type() == "type_declaration" and node:named_child(0) or node
	local name = vim.treesitter.get_node_text(spec:field("name")[1], 0)
	vim.api.nvim_buf_set_lines(0, row, row, false, { "// " .. name .. " " })
	vim.api.nvim_win_set_cursor(0, { row + 1, 0 })
	vim.cmd("startinsert!")
end

-- Chạy công cụ dòng lệnh; thành công thì gọi on_done(output), lỗi thì báo một lần
local function tool(cmd, opts, on_done)
	if vim.fn.executable(cmd[1]) == 0 then
		return project.notify("Chưa cài " .. cmd[1] .. "; chạy :GoInstallBinary " .. cmd[1])
	end
	vim.system(cmd, vim.tbl_extend("force", { text = true }, opts), vim.schedule_wrap(function(result)
		if result.code ~= 0 then
			return project.notify(vim.trim(result.stderr ~= "" and result.stderr or result.stdout), vim.log.levels.ERROR)
		end
		on_done(result.stdout)
	end))
end

-- Sinh các hàm để type dưới con trỏ thỏa mãn một interface
function M.implement()
	local node = find_node({ "type_declaration" })
	local spec = node and node:named_child(0)
	if not spec or spec:type() ~= "type_spec" or spec:field("type")[1]:type() == "interface_type" then
		return project.notify("Đặt con trỏ trong type sẽ implement interface")
	end
	local buf, name = vim.api.nvim_get_current_buf(), vim.treesitter.get_node_text(spec:field("name")[1], 0)
	local _, _, last = node:range()
	-- Đánh dấu chỗ chèn để vẫn đúng nếu người dùng sửa file trong lúc chờ
	local ns = vim.api.nvim_create_namespace("go_implement")
	local anchor = vim.api.nvim_buf_set_extmark(buf, ns, last, 0, {})
	vim.ui.input({ prompt = "Interface (ví dụ io.Reader): " }, function(interface)
		if not interface or vim.trim(interface) == "" then
			return
		end
		project.save()
		local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(buf))
		local receiver = name:sub(1, 1):lower() .. " *" .. name
		tool({ "impl", "-dir", dir, receiver, vim.trim(interface) }, { cwd = dir }, function(output)
			local row = vim.api.nvim_buf_get_extmark_by_id(buf, ns, anchor, {})[1] + 1
			local lines = vim.split(vim.trim(output), "\n")
			table.insert(lines, 1, "")
			vim.api.nvim_buf_set_lines(buf, row, row, false, lines)
		end)
	end)
end

-- Đổi JSON đang chọn thành struct: chọn cả dòng thì thay luôn, chọn một phần thì chèn xuống dưới
function M.json_to_struct()
	local mode, buf = vim.fn.mode(), vim.api.nvim_get_current_buf()
	local from, to = vim.fn.getpos("v"), vim.fn.getpos(".")
	local text = vim.fn.getregion(from, to, { type = mode })
	local first, last = math.min(from[2], to[2]), math.max(from[2], to[2])
	vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
	tool({ "gojsonstruct" }, { stdin = text }, function(output)
		local lines = vim.split(vim.trim((output:gsub("^package main%s*", ""))), "\n")
		if mode ~= "V" then
			table.insert(lines, 1, "")
		end
		vim.api.nvim_buf_set_lines(buf, mode == "V" and first - 1 or last, last, false, lines)
	end)
end

-- Sinh khung test. scope: "all", "exported", hoặc nil cho hàm dưới con trỏ
function M.generate_tests(scope)
	local file = vim.api.nvim_buf_get_name(0)
	if vim.endswith(file, "_test.go") then
		return project.notify("Đang ở file test; mở file code rồi chạy lại (<leader>ja)")
	end
	local flags = { "-" .. (scope or "only") }
	if not scope then
		local node = find_node({ "function_declaration", "method_declaration" })
		if not node then
			return project.notify("Đặt con trỏ trong hàm cần sinh test")
		end
		local name = vim.treesitter.get_node_text(node:field("name")[1], 0)
		table.insert(flags, "^" .. name .. "$")
	end
	project.save()
	local cmd = vim.list_extend(vim.list_extend({ "gotests" }, flags), { "-w", file })
	tool(cmd, { cwd = vim.fs.dirname(file) }, function(output)
		local names = {}
		for name in output:gmatch("Generated (%S+)") do
			table.insert(names, name)
		end
		vim.cmd("silent! checktime")
		if #names == 0 then
			return project.notify("Không có gì để sinh (test đã có sẵn hoặc không có hàm phù hợp)", vim.log.levels.INFO)
		end
		project.notify("Đã sinh " .. table.concat(names, ", ") .. "; bấm <leader>ja để mở", vim.log.levels.INFO)
	end)
end

-- Sinh hàm cho các type có comment ENUM(...)
function M.enum()
	if vim.fn.search([[^//.*ENUM(]], "nw") == 0 then
		return project.notify("File chưa có type nào kèm comment // ENUM(a, b, c)")
	end
	project.save()
	local file = vim.api.nvim_buf_get_name(0)
	tool({ "go-enum", "-f", file }, { cwd = vim.fs.dirname(file) }, function()
		vim.cmd("silent! checktime")
		project.notify("Đã sinh " .. vim.fs.basename(file):gsub("%.go$", "_enum.go"), vim.log.levels.INFO)
	end)
end

-- Sinh mock cho mọi interface trong file, đặt ở thư mục mocks cạnh file
function M.mock()
	if vim.fn.search([[\<interface\s*{]], "nw") == 0 then
		return project.notify("File này không có interface nào")
	end
	project.save()
	local file = vim.api.nvim_buf_get_name(0)
	local dir, name = vim.fs.dirname(file), vim.fs.basename(file)
	local target = "mocks/" .. name
	tool({ "mockgen", "-source=" .. name, "-destination=" .. target, "-package=mocks" }, { cwd = dir }, function()
		project.notify("Đã sinh " .. target, vim.log.levels.INFO)
	end)
end

return M
