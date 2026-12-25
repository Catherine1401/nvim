-- Debug chương trình và test Go bằng dlv, luôn build từ thư mục của package
local project = require("config.go.project")

local M = {}

local ADAPTER = "go_dlv"
local LISTENER = "go_debug_launch_error"

local function register()
	local dap = require("dap")
	dap.adapters[ADAPTER] = function(callback, config)
		callback({
			type = "server",
			port = "${port}",
			executable = { command = "dlv", args = { "dap", "-l", "127.0.0.1:${port}" }, cwd = config.program },
		})
	end
	-- Lỗi biên dịch chỉ nằm trong REPL nên mở REPL ra khi không khởi động được
	dap.listeners.after.launch[LISTENER] = function(session, err)
		if err and session.config.type == ADAPTER then
			vim.schedule(function()
				dap.repl.open({ height = 12 }, "belowright split")
			end)
		end
	end
end

-- File chạy tạm nằm ngoài dự án để thoát giữa chừng không để lại __debug_bin
local function config(mode)
	register()
	return {
		name = "Go " .. mode,
		type = ADAPTER,
		request = "launch",
		mode = mode,
		outputMode = "remote",
		output = vim.fn.tempname(),
	}
end

-- neotest-golang nối thêm -test.run vào bảng này nên mỗi lần phải trả bảng mới
function M.test_config()
	return config("test")
end

function M.has_breakpoint()
	if next(require("dap.breakpoints").get()) then
		return true
	end
	project.notify("Chưa có breakpoint nào; đặt bằng <leader>kb rồi chạy lại")
	return false
end

-- Đang debug dở thì kết thúc phiên cũ rồi mới chạy phiên mới
function M.restart(start)
	local dap = require("dap")
	if dap.session() then
		dap.terminate({ on_done = vim.schedule_wrap(start) })
	else
		start()
	end
end

function M.program()
	local root = project.root_or_warn()
	if not root or not M.has_breakpoint() then
		return
	end
	local is_main = vim.fn.search([[^package main\>]], "nw") > 0
	if not is_main or vim.endswith(vim.api.nvim_buf_get_name(0), "_test.go") then
		return project.notify("File này không thuộc chương trình chạy được (package main); debug test thì dùng <leader>jk")
	end
	project.save()
	local launch = config("debug")
	launch.program = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
	launch.cwd = root
	M.restart(function()
		require("dap").run(launch)
	end)
end

return M
