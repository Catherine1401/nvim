local M = {}

local TITLE = "Just"
local NS_PER_SECOND = 1e9

local function notify(message, level)
	vim.notify(message, level, { title = TITLE })
end

-- Dòng lệnh đầy đủ của job, ví dụ "just r staging"
local function command_line(opts)
	return table.concat(vim.list_extend({ opts.command }, opts.args or {}), " ")
end

-- Thông báo lúc bắt đầu và lúc kết thúc của một job just
local function attach(job, opts)
	local line = command_line(opts)
	local started = vim.uv.hrtime()
	notify("Running: " .. line, vim.log.levels.INFO)
	job:add_on_exit_callback(vim.schedule_wrap(function(_, code)
		local seconds = (vim.uv.hrtime() - started) / NS_PER_SECOND
		-- JustStop gọi shutdown() không tham số nên code là nil
		if code == nil then
			notify(string.format("Stopped: %s (%.1fs)", line, seconds), vim.log.levels.WARN)
		elseif code == 0 then
			notify(string.format("Finished: %s (%.1fs)", line, seconds), vim.log.levels.INFO)
		else
			notify(string.format("Failed: %s (exit %d, %.1fs)", line, code, seconds), vim.log.levels.ERROR)
		end
	end))
end

-- Bọc Job:new của plenary để mọi job chạy lệnh just đều có thông báo
function M.setup()
	local Job = require("plenary.job")
	local new = Job.new
	Job.new = function(self, opts)
		local job = new(self, opts)
		if opts.command == "just" then
			attach(job, opts)
		end
		return job
	end
end

return M
