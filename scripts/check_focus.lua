-- Kiểm tra con trỏ về cửa sổ code khi rời/đóng khung phụ lúc neo-tree đang mở. check.lua tự gọi file này
local SETTLE_MS = 60
local TREE_WAIT_MS = 5000

local failures = {}

local function settle()
	vim.wait(SETTLE_MS)
end

local function press(keys)
	vim.api.nvim_feedkeys(vim.keycode(keys), "mx", false)
	settle()
end

local function name(win)
	local buf = vim.api.nvim_win_get_buf(win)
	return vim.bo[buf].filetype ~= "" and vim.bo[buf].filetype or vim.bo[buf].buftype
end

-- Mỗi khung phụ: hàm mở khung và để con trỏ đứng trong đó, ở cột đầu (ngay dưới neo-tree)
local HELPERS = {
	quickfix = function()
		vim.fn.setqflist({ { text = "x" } })
		vim.cmd("botright copen")
	end,
	terminal = function()
		vim.cmd("botright split | terminal")
	end,
	scratch = function()
		vim.cmd("botright new | setlocal buftype=nofile")
	end,
	go_output = function()
		require("config.go.panel").start({ "true" }, { cwd = "/", on_exit = function() end })
		settle()
		vim.cmd("wincmd b")
	end,
}

local EXITS = {
	["Ctrl-k"] = "<C-k>",
	["Ctrl-w k"] = "<C-w>k",
	[":q"] = ":q<CR>",
	["Ctrl-w c"] = "<C-w>c",
	["q"] = "q",
}

-- Khung không gắn phím q thì bỏ qua cách thoát bằng q
local function has_exit(key)
	return key ~= "q" or vim.fn.maparg("q", "n") ~= ""
end

local function check(label, code)
	local current = vim.api.nvim_get_current_win()
	if current ~= code then
		table.insert(failures, label .. ": cursor went to " .. name(current))
	end
end

local function check_exits(layout, code)
	for helper, open in pairs(HELPERS) do
		for exit, keys in pairs(EXITS) do
			vim.api.nvim_set_current_win(code)
			open()
			settle()
			if vim.api.nvim_get_current_win() == code then
				table.insert(failures, helper .. ": helper window did not get focus")
			elseif has_exit(exit) then
				press(keys)
				check(("%s, %s, %s"):format(layout, helper, exit), code)
			end
			for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
				if win ~= code and not vim.w[win].keep then
					vim.api.nvim_win_close(win, true)
				end
			end
		end
	end
end

local function keep_all()
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		vim.w[win].keep = true
	end
end

local function run()
	vim.cmd.edit(vim.env.MYVIMRC)
	local code = vim.api.nvim_get_current_win()
	vim.cmd("Neotree show")
	vim.wait(TREE_WAIT_MS, function()
		return #vim.api.nvim_tabpage_list_wins(0) > 1
	end)
	settle()
	if #vim.api.nvim_tabpage_list_wins(0) < 2 then
		return table.insert(failures, "neo-tree did not open")
	end
	keep_all()
	check_exits("one code window", code)
	vim.api.nvim_set_current_win(code)
	vim.cmd("rightbelow vsplit")
	keep_all()
	check_exits("two code windows", vim.api.nvim_get_current_win())
	-- Người dùng chủ động đứng ở neo-tree thì khung khác tự đóng không được kéo con trỏ đi
	HELPERS.scratch()
	local helper = vim.api.nvim_get_current_win()
	vim.cmd("Neotree focus")
	settle()
	local tree = vim.api.nvim_get_current_win()
	vim.api.nvim_win_close(helper, true)
	settle()
	check("background close while in neo-tree", tree)
end

local ok, err = xpcall(run, debug.traceback)
if not ok then
	table.insert(failures, err)
end
if #failures > 0 then
	io.stdout:write("[focus] " .. table.concat(failures, "\n[focus] ") .. "\n")
	vim.cmd("cquit 1")
end
vim.cmd("qa!")
