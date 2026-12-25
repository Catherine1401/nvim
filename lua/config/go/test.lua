-- Chạy test qua neotest, output đi vào khung của config.go.panel
local panel = require("config.go.panel")
local project = require("config.go.project")

local M = {}

local EOF_WAIT_MS = 200

-- client: truy cập kết quả của neotest; last: hàm chạy lại lần test trước
local state = { client = nil, last = nil }

-- neotest-golang báo lỗi nội bộ khi file kết quả rỗng (bị dừng trước khi có test nào chạy), nên ghi một sự kiện rỗng
local function fill_empty_result(command)
	for _, arg in ipairs(command) do
		local path = arg:match("^%-%-jsonfile=(.+)$")
		local stat = path and vim.uv.fs_stat(path)
		if path and (not stat or stat.size == 0) then
			vim.fn.writefile({ "{}" }, path)
		end
	end
end

-- Strategy cho neotest: chạy lệnh trong khung và chuyển output cho adapter
function M.strategy(spec, context)
	local nio = require("nio")
	nio.scheduler()
	local id = context.position.id
	-- Chế độ tự chạy khi lưu có thể gọi lại lúc lần trước chưa xong
	panel.stop(id)
	local path = vim.fn.tempname()
	local file = assert(io.open(path, "w"))
	local chunks, finished = nio.control.queue(), nio.control.future()
	local exit_code
	panel.start(spec.command, {
		id = id,
		cwd = spec.cwd,
		env = spec.env,
		root = vim.fs.root(context.position.path, "go.mod"),
		on_data = function(text)
			if io.type(file) == "file" then
				file:write(text)
				chunks.put_nowait(text)
			end
		end,
		on_exit = function(code)
			-- Phần output cuối có thể tới sau sự kiện thoát
			vim.defer_fn(function()
				file:close()
				fill_empty_result(spec.command)
				exit_code = code
				finished.set()
			end, EOF_WAIT_MS)
		end,
	})
	return {
		is_complete = function() return exit_code ~= nil end,
		output = function() return path end,
		stop = function() panel.stop(id) end,
		attach = function() end,
		output_stream = function()
			return function()
				if chunks.size() > 0 then
					return chunks.get()
				end
				return nio.first({ chunks.get, finished.wait })
			end
		end,
		result = function()
			finished.wait()
			return exit_code
		end,
	}
end

-- Consumer rỗng của neotest, chỉ để lấy client
function M.consumer(client)
	state.client = client
	return {}
end

local function is_test_file()
	if vim.endswith(vim.api.nvim_buf_get_name(0), "_test.go") then
		return true
	end
	project.notify("Đây không phải file test; bấm <leader>ja để sang file test")
	return false
end

-- Tên hàm Benchmark/Fuzz chứa con trỏ; neotest không biết hai loại này nên sẽ chạy nhầm hàm phía trên
local function special_func()
	local node = vim.treesitter.get_node()
	while node and node:type() ~= "function_declaration" do
		node = node:parent()
	end
	local name = node and vim.treesitter.get_node_text(node:field("name")[1], 0) or ""
	return name:match("^Benchmark.*") or name:match("^Fuzz.*")
end

local function run_special(name)
	local root = project.root_or_warn()
	if not root then
		return
	end
	local package = project.package(root)
	local pattern = "^" .. name .. "$"
	local cmd = vim.startswith(name, "Fuzz") and { "go", "test", "-v", "-run=" .. pattern, package }
		or { "go", "test", "-run=^$", "-bench=" .. pattern, "-benchmem", package }
	state.last = function()
		project.run(cmd, root)
	end
	state.last()
end

-- Tiến trình rỗng cho lượt chạy đã bị lượt sau thay thế trước khi kịp bắt đầu
local function skipped_process(spec)
	local path = vim.fn.tempname()
	fill_empty_result(spec.command)
	vim.fn.writefile({}, path)
	return {
		is_complete = function() return true end,
		output = function() return path end,
		stop = function() end,
		attach = function() end,
		output_stream = function() return function() end end,
		result = function() return 1 end,
	}
end

-- neotest chuẩn bị ở nền nên lệnh có thể tới muộn, sau khi người dùng đã bấm lệnh khác
local function strategy_for_turn()
	local is_current = panel.take_turn()
	return function(spec, context)
		require("nio").scheduler()
		return is_current() and M.strategy(spec, context) or skipped_process(spec)
	end
end

local function run_neotest(args)
	project.save()
	args.strategy = strategy_for_turn()
	state.last = function()
		project.save()
		require("neotest").run.run_last({ strategy = strategy_for_turn() })
	end
	require("neotest").run.run(args)
end

function M.nearest()
	if not is_test_file() then
		return
	end
	vim.treesitter.get_parser(0, "go"):parse()
	local special = special_func()
	if special then
		run_special(special)
	else
		run_neotest({})
	end
end

function M.file()
	if is_test_file() then
		run_neotest({ vim.api.nvim_buf_get_name(0) })
	end
end

function M.package()
	run_neotest({ vim.fs.dirname(vim.api.nvim_buf_get_name(0)) })
end

function M.all()
	local root = project.root_or_warn()
	if root then
		run_neotest({ root })
	end
end

function M.last()
	if state.last then
		state.last()
	else
		project.notify("Chưa chạy test nào", vim.log.levels.INFO)
	end
end

function M.debug()
	if not is_test_file() or not require("config.go.debug").has_breakpoint() then
		return
	end
	if special_func() then
		return project.notify("Chưa hỗ trợ debug hàm Benchmark/Fuzz")
	end
	project.save()
	require("config.go.debug").restart(function()
		require("neotest").run.run({ strategy = "dap" })
	end)
end

function M.stop()
	local running = panel.is_running()
	panel.take_turn()
	if not running then
		project.notify("Không có lệnh Go nào đang chạy", vim.log.levels.INFO)
	end
end

function M.watch()
	if is_test_file() then
		project.save()
		require("neotest").watch.toggle(vim.api.nvim_buf_get_name(0))
	end
end

function M.output()
	if is_test_file() then
		require("neotest").output.open({ enter = true, auto_close = true })
	end
end

-- Vị trí mọi test lỗi của lần chạy gần nhất, xếp theo file rồi theo dòng
local function failed_positions()
	local found = {}
	for _, adapter in ipairs(state.client:get_adapters()) do
		local tree = state.client:get_position(nil, { adapter = adapter })
		for id, result in pairs(state.client:get_results(adapter)) do
			local node = result.status == "failed" and tree and tree:get_key(id)
			if node and node:data().type == "test" then
				local range = node:closest_value_for("range")
				table.insert(found, { path = node:data().path, line = range[1] + 1, col = range[2] })
			end
		end
	end
	table.sort(found, function(a, b)
		if a.path ~= b.path then
			return a.path < b.path
		end
		return a.line < b.line
	end)
	return found
end

-- Tới test lỗi kế tiếp trong cả dự án, hết thì quay lại từ đầu
function M.next_failed()
	require("neotest")
	local nio = require("nio")
	local path, line = vim.api.nvim_buf_get_name(0), vim.fn.line(".")
	nio.run(function()
		local found = state.client and failed_positions() or {}
		nio.scheduler()
		if #found == 0 then
			return project.notify("Không có test nào lỗi", vim.log.levels.INFO)
		end
		local target = found[1]
		for _, pos in ipairs(found) do
			if pos.path > path or (pos.path == path and pos.line > line) then
				target = pos
				break
			end
		end
		vim.cmd("normal! m'")
		if target.path ~= path then
			vim.cmd.edit(vim.fn.fnameescape(target.path))
		end
		vim.api.nvim_win_set_cursor(0, { target.line, target.col })
	end)
end

return M
