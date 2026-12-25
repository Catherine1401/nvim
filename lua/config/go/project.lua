-- Tìm gốc dự án, lưu file và chạy lệnh Go trong khung output
local panel = require("config.go.panel")

local M = {}

local NS_PER_SECOND = 1e9

function M.notify(message, level)
	vim.notify(message, level or vim.log.levels.WARN, { title = "Go" })
end

-- Gốc module của file đang mở, không phụ thuộc nvim được mở từ thư mục nào
function M.root()
	return vim.fs.root(0, "go.mod")
end

function M.root_or_warn()
	local root = M.root()
	if not root then
		M.notify("File này không nằm trong dự án Go nào (không thấy go.mod)")
	end
	return root
end

-- Đường dẫn package của file đang mở so với gốc module, dạng ./sub
function M.package(root)
	local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
	return dir == root and "." or "./" .. vim.fs.relpath(root, dir)
end

-- Công cụ Go đọc file trên đĩa nên phải lưu mọi file Go đang sửa dở trước khi chạy
function M.save()
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		local is_go = vim.api.nvim_buf_is_loaded(buf) and vim.tbl_contains({ "go", "gomod" }, vim.bo[buf].filetype)
		if is_go and vim.bo[buf].modified and vim.bo[buf].buftype == "" and vim.api.nvim_buf_get_name(buf) ~= "" then
			vim.api.nvim_buf_call(buf, function()
				vim.cmd("silent update")
			end)
		end
	end
end

-- Chạy lệnh ở gốc module: dừng lệnh trước, lưu file, in lệnh và kết quả. on_exit nhận mã thoát
function M.run(cmd, cwd, on_exit)
	M.save()
	panel.take_turn()
	local started = vim.uv.hrtime()
	panel.start(cmd, {
		cwd = cwd,
		title = "$ " .. table.concat(cmd, " "),
		on_exit = function(code, stopped)
			local seconds = (vim.uv.hrtime() - started) / NS_PER_SECOND
			if not stopped then
				panel.print(code == 0 and ("\n✔ Xong (%.1fs)\n"):format(seconds) or ("\n✘ Lỗi, mã thoát %d (%.1fs)\n"):format(code, seconds))
			end
			-- Lệnh có thể đã sửa file (go fix, go generate)
			vim.cmd("silent! checktime")
			if on_exit then
				on_exit(code, stopped)
			end
		end,
	})
end

return M
