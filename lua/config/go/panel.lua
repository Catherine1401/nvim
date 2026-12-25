-- Khung ở dưới chạy mọi lệnh Go và in output trực tiếp; con trỏ luôn ở lại trong code
local M = {}

M.FILETYPE = "go-output"
local PANEL_HEIGHT = 15
local SCROLLBACK = 100000
local FOLLOW_DELAY_MS = 20
local STOP_WAIT_MS = 1500
local QUIT_WAIT_MS = 500

-- buf: buffer của lần chạy gần nhất; root: thư mục để tìm file khi bấm Enter; jobs: job id -> thông tin; turn: số thứ tự lượt chạy mới nhất
local state = { buf = nil, chan = nil, root = nil, jobs = {}, turn = 0 }

local function panel_win()
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == M.FILETYPE then
			return win
		end
	end
end

local function open_win(buf)
	local win = vim.api.nvim_open_win(buf, false, { split = "below", win = -1, height = PANEL_HEIGHT })
	vim.wo[win].number = false
	vim.wo[win].relativenumber = false
	vim.wo[win].signcolumn = "no"
	vim.wo[win].winfixheight = true
end

-- Cuộn tới dòng cuối có chữ, trừ khi người dùng đang đứng trong khung để đọc
local function follow()
	local win = panel_win()
	if not win or win == vim.api.nvim_get_current_win() then
		return
	end
	vim.api.nvim_win_call(win, function()
		local last = math.max(vim.fn.prevnonblank("$"), 1)
		vim.api.nvim_win_set_cursor(win, { last, 0 })
		-- Không dùng "normal! zb": nó làm rớt tổ hợp phím người dùng đang gõ dở
		vim.fn.winrestview({ topline = math.max(last - vim.api.nvim_win_get_height(win) + 1, 1) })
	end)
end

local function write(chan, data)
	if pcall(vim.api.nvim_chan_send, chan, data) then
		-- Terminal ghi vào buffer ở vòng lặp sau nên phải đợi rồi mới cuộn
		vim.defer_fn(follow, FOLLOW_DELAY_MS)
	end
end

-- Cửa sổ code để mở file: bỏ qua khung output, cây test, quickfix và cửa sổ nổi
local function code_win()
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		local buf = vim.api.nvim_win_get_buf(win)
		if vim.api.nvim_win_get_config(win).relative == "" and vim.bo[buf].buftype == "" then
			return win
		end
	end
end

local function open_file(path, line, col)
	local win = code_win()
	if win then
		vim.api.nvim_set_current_win(win)
	else
		vim.cmd("aboveleft split")
	end
	vim.cmd.edit(vim.fn.fnameescape(path))
	line = math.min(line, vim.api.nvim_buf_line_count(0))
	vim.api.nvim_win_set_cursor(0, { line, math.max(col - 1, 0) })
end

-- Go test chỉ in tên file, không in thư mục, nên không thấy ngay thì tìm theo tên trong dự án
local function goto_location()
	local file, line, col = vim.api.nvim_get_current_line():match("([^%s:]+%.go):(%d+):?(%d*)")
	if not file then
		return vim.notify("Dòng này không có vị trí file:dòng", vim.log.levels.INFO)
	end
	line, col = tonumber(line), tonumber(col) or 1
	for _, path in ipairs({ file, state.root .. "/" .. file }) do
		if vim.startswith(path, "/") and vim.uv.fs_stat(path) then
			return open_file(path, line, col)
		end
	end
	local found = vim.fs.find(vim.fs.basename(file), { path = state.root, type = "file", limit = math.huge })
	if #found == 0 then
		vim.notify("Không tìm thấy " .. file, vim.log.levels.WARN)
	elseif #found == 1 then
		open_file(found[1], line, col)
	else
		vim.ui.select(found, { prompt = "Mở file nào?" }, function(path)
			if path then
				open_file(path, line, col)
			end
		end)
	end
end

-- Phím gõ trong khung (chế độ terminal) được chuyển cho chương trình đang chạy
local function send_input(_, _, _, data)
	for job in pairs(state.jobs) do
		pcall(vim.fn.chansend, job, data)
	end
end

-- Mỗi lần chạy dùng buffer mới để chỉ còn output của lần này
local function reset()
	local old, win = state.buf, panel_win()
	state.buf = vim.api.nvim_create_buf(false, true)
	vim.bo[state.buf].scrollback = -1
	if win then
		vim.api.nvim_win_set_buf(win, state.buf)
	else
		open_win(state.buf)
	end
	state.chan = vim.api.nvim_open_term(state.buf, { on_input = send_input })
	vim.bo[state.buf].scrollback = SCROLLBACK
	vim.bo[state.buf].filetype = M.FILETYPE
	vim.keymap.set("n", "<CR>", goto_location, { buffer = state.buf, desc = "Mở file ở dòng lỗi" })
	if old and vim.api.nvim_buf_is_valid(old) then
		vim.api.nvim_buf_delete(old, { force = true })
	end
end

-- Mọi tiến trình con cháu: dừng riêng tiến trình cha thì file test vẫn chạy ngầm
local function tree_pids(pid)
	local pids = { pid }
	for _, child in ipairs(vim.api.nvim_get_proc_children(pid)) do
		vim.list_extend(pids, tree_pids(child))
	end
	return pids
end

local function signal(pids, name)
	for _, pid in ipairs(pids) do
		pcall(vim.uv.kill, pid, name)
	end
end

-- Dừng các job (mọi job, hoặc chỉ job có id này); trả về danh sách pid đã gửi tín hiệu
local function terminate(id)
	local pids = {}
	for job, info in pairs(state.jobs) do
		if not id or info.id == id then
			info.stopped = true
			local ok, pid = pcall(vim.fn.jobpid, job)
			if ok then
				vim.list_extend(pids, tree_pids(pid))
			end
		end
	end
	signal(pids, "sigterm")
	return pids
end

function M.is_running(id)
	for _, info in pairs(state.jobs) do
		if not id or info.id == id then
			return true
		end
	end
	return false
end

-- Dừng và đợi thoát hẳn để output cũ không lẫn vào lần chạy sau; quá hạn thì buộc dừng
function M.stop(id)
	if not M.is_running(id) then
		return false
	end
	local pids = terminate(id)
	local function stopped()
		return not M.is_running(id)
	end
	if not vim.wait(STOP_WAIT_MS, stopped, 10) then
		signal(pids, "sigkill")
		vim.wait(STOP_WAIT_MS, stopped, 10)
	end
	return true
end

-- Dừng lệnh cũ và nhận lượt chạy mới; is_current() cho biết lượt này đã bị lượt sau thay chưa
function M.take_turn()
	M.stop()
	state.turn = state.turn + 1
	local turn = state.turn
	return function()
		return state.turn == turn
	end
end

function M.print(text)
	if state.chan then
		write(state.chan, (text:gsub("\n", "\r\n")))
	end
end

-- Chạy lệnh trong khung. opts: cwd, env, id, root, title, on_data(text), on_exit(code, stopped)
function M.start(cmd, opts)
	if not M.is_running() then
		reset()
	end
	state.root = opts.root or opts.cwd
	local chan = state.chan
	local info = { id = opts.id, stopped = false }
	if opts.title then
		write(chan, opts.title .. "\r\n")
	end
	local ok, job = pcall(vim.fn.jobstart, cmd, {
		cwd = opts.cwd,
		env = opts.env,
		pty = true,
		width = vim.o.columns,
		height = PANEL_HEIGHT,
		on_stdout = function(_, data)
			local text = table.concat(data, "\n")
			write(chan, text)
			if opts.on_data then
				opts.on_data(text)
			end
		end,
		on_exit = function(id, code)
			state.jobs[id] = nil
			if info.stopped then
				write(chan, "\r\n■ Đã dừng\r\n")
			end
			opts.on_exit(code, info.stopped)
		end,
	})
	if ok and job > 0 then
		state.jobs[job] = info
	else
		write(chan, "Không chạy được: " .. table.concat(cmd, " ") .. "\r\n")
		opts.on_exit(1, false)
	end
end

function M.toggle()
	local win = panel_win()
	if win then
		if #vim.api.nvim_tabpage_list_wins(0) > 1 then
			vim.api.nvim_win_close(win, true)
		end
	elseif state.buf and vim.api.nvim_buf_is_valid(state.buf) then
		open_win(state.buf)
		follow()
	else
		vim.notify("Chưa chạy lệnh Go nào", vim.log.levels.INFO)
	end
end

-- Đóng cửa sổ code cuối cùng bằng :q thì đóng luôn khung và cây test, để không kẹt lại
local function close_with_last_code_win()
	local current, helpers = vim.api.nvim_get_current_win(), {}
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		local filetype = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
		local is_helper = filetype == M.FILETYPE or filetype == "neotest-summary"
		if win == current and (is_helper or vim.api.nvim_win_get_config(win).relative ~= "") then
			return
		elseif is_helper then
			table.insert(helpers, win)
		elseif win ~= current and vim.api.nvim_win_get_config(win).relative == "" then
			return
		end
	end
	for _, win in ipairs(helpers) do
		vim.api.nvim_win_close(win, true)
	end
end

function M.setup()
	local group = vim.api.nvim_create_augroup("GoPanel", {})
	vim.api.nvim_create_autocmd("QuitPre", { group = group, callback = close_with_last_code_win })
	vim.api.nvim_create_autocmd("VimLeavePre", {
		group = group,
		callback = function()
			local pids = terminate()
			if #pids > 0 then
				vim.wait(QUIT_WAIT_MS, function()
					return not M.is_running()
				end, 10)
				signal(pids, "sigkill")
			end
		end,
	})
end

return M
