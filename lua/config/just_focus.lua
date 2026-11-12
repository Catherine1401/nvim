local M = {}

-- Cửa sổ file thật (không float, không phải neo-tree/quickfix/scratch)
local function is_file_win(win)
	return vim.api.nvim_win_is_valid(win)
		and vim.api.nvim_win_get_config(win).relative == ""
		and vim.bo[vim.api.nvim_win_get_buf(win)].buftype == ""
end

-- Cửa sổ editor để quay về: ưu tiên cửa sổ gốc, không có thì lấy cửa sổ file đầu tiên của tab
local function editor_win(origin)
	if is_file_win(origin) then
		return origin
	end
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if is_file_win(win) then
			return win
		end
	end
end

-- Đưa con trỏ vào quickfix của task; đóng quickfix thì về editor thay vì neo-tree
local function focus_qf(origin)
	local qf = vim.fn.getqflist({ winid = 0 }).winid
	if qf == 0 then
		return
	end
	vim.api.nvim_set_current_win(qf)
	vim.api.nvim_create_autocmd("WinClosed", {
		group = vim.api.nvim_create_augroup("just_focus_close", {}),
		pattern = tostring(qf),
		once = true,
		callback = vim.schedule_wrap(function()
			local current = vim.api.nvim_get_current_win()
			local target = editor_win(origin)
			if target and not is_file_win(current) then
				vim.api.nvim_set_current_win(target)
			end
		end),
	})
end

-- Bọc Job:new của plenary: just.nvim tạo job ngay sau khi mở quickfix và trả con trỏ về cửa sổ gốc
function M.setup()
	local Job = require("plenary.job")
	local new = Job.new
	Job.new = function(self, opts)
		local job = new(self, opts)
		if opts.command == "just" then
			local origin = vim.api.nvim_get_current_win()
			vim.schedule(function()
				focus_qf(origin)
			end)
		end
		return job
	end
end

return M
