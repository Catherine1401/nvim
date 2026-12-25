-- Đo coverage cả dự án và tô dòng đã/chưa được test, khớp theo đường dẫn đầy đủ của file
local project = require("config.go.project")
local panel = require("config.go.panel")

local M = {}

local NS = vim.api.nvim_create_namespace("go_coverage")
local SIGN = "▎"
local SIGN_PRIORITY = 5

-- files: đường dẫn file -> danh sách đoạn code { first, last, covered }
local state = { files = {} }

local function mark(buf)
	vim.api.nvim_buf_clear_namespace(buf, NS, 0, -1)
	local lines = {}
	for _, block in ipairs(state.files[vim.api.nvim_buf_get_name(buf)] or {}) do
		for line = block.first, block.last do
			-- Dòng có đoạn chưa chạy thì tính là chưa được test
			lines[line] = lines[line] ~= false and block.covered
		end
	end
	local count = vim.api.nvim_buf_line_count(buf)
	for line, covered in pairs(lines) do
		if line <= count then
			vim.api.nvim_buf_set_extmark(buf, NS, line - 1, 0, {
				sign_text = SIGN,
				sign_hl_group = covered and "DiagnosticOk" or "DiagnosticError",
				priority = SIGN_PRIORITY,
			})
		end
	end
end

local function mark_all()
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == "go" then
			mark(buf)
		end
	end
end

-- Đọc file coverage của go test; trả về phần trăm câu lệnh đã chạy, nil nếu không có dữ liệu
local function load_profile(path, root)
	local module = table.concat(vim.fn.readfile(root .. "/go.mod"), "\n"):match("module%s+\"?([^%s\"]+)")
	local total, covered = 0, 0
	state.files = {}
	for _, text in ipairs(vim.uv.fs_stat(path) and vim.fn.readfile(path) or {}) do
		local name, first, last, statements, hits = text:match("^(.+):(%d+)%.%d+,(%d+)%.%d+ (%d+) (%d+)$")
		if name and vim.startswith(name, module .. "/") then
			local file = root .. name:sub(#module + 1)
			state.files[file] = state.files[file] or {}
			table.insert(state.files[file], { first = tonumber(first), last = tonumber(last), covered = tonumber(hits) > 0 })
			total = total + tonumber(statements)
			covered = covered + (tonumber(hits) > 0 and tonumber(statements) or 0)
		end
	end
	return total > 0 and covered / total * 100 or nil
end

function M.run()
	local root = project.root_or_warn()
	if not root then
		return
	end
	local profile = vim.fn.tempname()
	project.run({ "go", "test", "-coverprofile=" .. profile, "./..." }, root, function(_, stopped)
		if stopped then
			return
		end
		local percent = load_profile(profile, root)
		os.remove(profile)
		mark_all()
		panel.print(percent and ("Coverage cả dự án: %.1f%%\n"):format(percent) or "Không có dữ liệu coverage\n")
	end)
	vim.api.nvim_create_autocmd("BufReadPost", {
		group = vim.api.nvim_create_augroup("GoCoverage", {}),
		pattern = "*.go",
		callback = function(ev)
			mark(ev.buf)
		end,
	})
end

function M.hide()
	state.files = {}
	mark_all()
end

return M
