-- Rời hoặc đóng khung phụ (output, quickfix, terminal...) thì con trỏ về cửa sổ code gần nhất, không rơi vào neo-tree
local M = {}

-- Hai cửa sổ xếp chồng cách nhau tối đa một dòng (thanh trạng thái hoặc đường kẻ)
local MAX_GAP = 1

-- Các cửa sổ code đã đứng, cũ trước mới sau. Cần cả danh sách vì split/new thoáng là code rồi mới thành khung phụ
local history = {}

-- Cửa sổ file thật: không nổi, không phải neo-tree/quickfix/terminal/scratch
function M.is_code_win(win)
	return vim.api.nvim_win_is_valid(win)
		and vim.api.nvim_win_get_config(win).relative == ""
		and vim.bo[vim.api.nvim_win_get_buf(win)].buftype == ""
end

-- Cửa sổ code để quay về trong tab hiện tại: cái vừa đứng gần nhất, không có thì cái đầu tiên
function M.code_win()
	local tab = vim.api.nvim_get_current_tabpage()
	for i = #history, 1, -1 do
		if M.is_code_win(history[i]) and vim.api.nvim_win_get_tabpage(history[i]) == tab then
			return history[i]
		end
	end
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
		if M.is_code_win(win) then
			return win
		end
	end
end

function M.focus_code()
	local win = M.code_win()
	if win then
		vim.api.nvim_set_current_win(win)
	end
	return win ~= nil
end

-- Hai cửa sổ có chạm nhau theo chiều dọc không (upper nằm ngay trên lower)
local function is_stacked(upper, lower)
	local upper_row, upper_col = unpack(vim.api.nvim_win_get_position(upper))
	local lower_row, lower_col = unpack(vim.api.nvim_win_get_position(lower))
	local gap = lower_row - upper_row - vim.api.nvim_win_get_height(upper)
	return gap >= 0
		and gap <= MAX_GAP
		and upper_col < lower_col + vim.api.nvim_win_get_width(lower)
		and lower_col < upper_col + vim.api.nvim_win_get_width(upper)
end

-- Đi lên/xuống từ khung phụ: khung rộng hết màn hình nằm sát cả neo-tree lẫn code nên phải chọn code
local function move(direction)
	local origin, code = vim.api.nvim_get_current_win(), M.code_win()
	local adjacent = code
		and not M.is_code_win(origin)
		and is_stacked(direction == "k" and code or origin, direction == "k" and origin or code)
	if adjacent then
		vim.api.nvim_set_current_win(code)
	else
		vim.cmd.wincmd({ direction, count = vim.v.count1 })
	end
end

-- Đóng cửa sổ đang đứng: Neovim có thể chọn neo-tree làm cửa sổ kế tiếp nên phải đưa về code
local function on_closed(event)
	local closed = tonumber(event.match)
	local is_float = vim.api.nvim_win_get_config(closed).relative ~= ""
	if is_float or closed ~= vim.api.nvim_get_current_win() then
		return
	end
	-- Chỉ xét cửa sổ có sẵn trong tab lúc đóng: khung vừa mở ngay sau đó hoặc tab khác là do người dùng chọn
	local before = vim.api.nvim_tabpage_list_wins(0)
	vim.schedule(function()
		local current = vim.api.nvim_get_current_win()
		if vim.tbl_contains(before, current) and not M.is_code_win(current) then
			M.focus_code()
		end
	end)
end

function M.setup()
	local group = vim.api.nvim_create_augroup("WindowFocus", {})
	vim.api.nvim_create_autocmd({ "WinEnter", "BufWinEnter", "WinLeave" }, {
		group = group,
		callback = function()
			local current = vim.api.nvim_get_current_win()
			if M.is_code_win(current) and history[#history] ~= current then
				history = vim.tbl_filter(function(win)
					return win ~= current and vim.api.nvim_win_is_valid(win)
				end, history)
				table.insert(history, current)
			end
		end,
	})
	vim.api.nvim_create_autocmd("WinClosed", { group = group, callback = on_closed })
	for direction, desc in pairs({ j = "Xuống dưới", k = "Lên trên" }) do
		for _, lhs in ipairs({ "<C-" .. direction .. ">", "<C-w>" .. direction, "<C-w><C-" .. direction .. ">" }) do
			vim.keymap.set("n", lhs, function()
				move(direction)
			end, { desc = desc })
		end
	end
end

return M
