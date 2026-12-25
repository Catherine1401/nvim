local M = {}

-- Đưa con trỏ vào quickfix của task; đóng quickfix thì config.window_focus đưa về editor
local function focus_qf()
	local qf = vim.fn.getqflist({ winid = 0 }).winid
	if qf ~= 0 then
		vim.api.nvim_set_current_win(qf)
	end
end

-- Bọc Job:new của plenary: just.nvim tạo job ngay sau khi mở quickfix và trả con trỏ về cửa sổ gốc
function M.setup()
	local Job = require("plenary.job")
	local new = Job.new
	Job.new = function(self, opts)
		local job = new(self, opts)
		if opts.command == "just" then
			vim.schedule(focus_qf)
		end
		return job
	end
end

return M
