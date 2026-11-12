local M = {}

local CANCEL = "\27cancel"

-- Ô nhập tham số của just.nvim để trống và hiện mặc định: Enter nhận mặc định, gõ thẳng để đổi
function M.setup()
	local input = vim.fn.input
	vim.fn.input = function(prompt, default, ...)
		-- Chỉ xử lý lời gọi từ just.nvim và tham số có mặc định, còn lại giữ nguyên
		if not debug.getinfo(2, "S").source:find("just.nvim", 1, true) or not default or default == "" then
			return input(prompt, default, ...)
		end
		local param = prompt:gsub(": $", "")
		-- Plugin lấy mặc định nguyên văn từ justfile nên bỏ dấu nháy bao quanh
		local value = default:match('^"(.*)"$') or default:match("^'(.*)'$") or default
		local answer = input({ prompt = string.format("%s [%s]: ", param, value), default = "", cancelreturn = CANCEL })
		-- Esc trả chuỗi rỗng để plugin hủy task thay vì chạy với mặc định
		if answer == CANCEL then
			return ""
		end
		return answer == "" and value or answer
	end
end

return M
