local M = {}

-- Gom diagnostic LSP gốc của buffer để dartls biết cần fix gì
local function lsp_diagnostics(buf)
	local list = {}
	for _, diagnostic in ipairs(vim.diagnostic.get(buf)) do
		local lsp = diagnostic.user_data and diagnostic.user_data.lsp
		if lsp then
			table.insert(list, lsp)
		end
	end
	return list
end

-- Ghi lại buffer mà không kích hoạt lại autocmd lưu; bỏ qua khi đang gõ ở insert mode
local function write_back(buf)
	if not vim.api.nvim_buf_is_valid(buf) or not vim.bo[buf].modified or vim.fn.mode():sub(1, 1) == "i" then
		return
	end
	vim.api.nvim_buf_call(buf, function()
		vim.cmd("noautocmd silent update")
	end)
end

-- Format buffer bằng dartls bất đồng bộ; bỏ kết quả nếu buffer đã bị sửa thêm
local function format_async(buf, client, on_done)
	local tick = vim.b[buf].changedtick
	local params = vim.api.nvim_buf_call(buf, function()
		return vim.lsp.util.make_formatting_params()
	end)
	client:request("textDocument/formatting", params, function(err, edits)
		if not err and edits and vim.api.nvim_buf_is_valid(buf) and vim.b[buf].changedtick == tick then
			vim.lsp.util.apply_text_edits(edits, buf, client.offset_encoding)
		end
		on_done()
	end, buf)
end

-- Chờ dartls phân tích xong nội dung vừa lưu (diagnostic cập nhật) hoặc hết 3 giây
local function await_diagnostics(buf, on_done)
	local finished = false
	local id
	local function finish()
		if finished then
			return
		end
		finished = true
		pcall(vim.api.nvim_del_autocmd, id)
		on_done()
	end
	id = vim.api.nvim_create_autocmd("DiagnosticChanged", { buffer = buf, callback = finish })
	vim.defer_fn(finish, 3000)
end

-- Chạy source.fixAll của dartls bất đồng bộ; gọi on_done khi xong hoặc bỏ qua
local function fix_all_async(buf, client, on_done)
	local diagnostics = lsp_diagnostics(buf)
	if not vim.api.nvim_buf_is_valid(buf) or #diagnostics == 0 then
		return on_done()
	end
	local tick = vim.b[buf].changedtick
	local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
	params.range = { start = { line = 0, character = 0 }, ["end"] = { line = vim.api.nvim_buf_line_count(buf), character = 0 } }
	params.context = { only = { "source.fixAll" }, diagnostics = diagnostics }
	client:request("textDocument/codeAction", params, function(err, actions)
		local action = not err and actions and actions[1]
		-- Buffer đã bị sửa thêm thì bỏ fix, lần lưu sau sẽ chạy lại
		if not action or not action.command or not vim.api.nvim_buf_is_valid(buf) or vim.b[buf].changedtick ~= tick then
			return on_done()
		end
		-- dartls trả fixAll dạng command; edit về qua workspace/applyEdit trước khi command trả lời
		client:request("workspace/executeCommand", action.command, function()
			on_done()
		end, buf)
	end, buf)
end

-- Sau khi ghi file: format, rồi fixAll; nếu fixAll sửa gì thì format lại, mỗi bước xong đều ghi lại
local function post_save(buf)
	local client = vim.lsp.get_clients({ bufnr = buf, name = "dartls" })[1]
	if not client or vim.b[buf].dart_saving then
		return
	end
	vim.b[buf].dart_saving = true
	local function release()
		if vim.api.nvim_buf_is_valid(buf) then
			vim.b[buf].dart_saving = false
			write_back(buf)
		end
	end
	format_async(buf, client, function()
		write_back(buf)
		await_diagnostics(buf, function()
			if not vim.api.nvim_buf_is_valid(buf) then
				return
			end
			local tick = vim.b[buf].changedtick
			fix_all_async(buf, client, function()
				if vim.api.nvim_buf_is_valid(buf) and vim.b[buf].changedtick ~= tick then
					return format_async(buf, client, release)
				end
				release()
			end)
		end)
	end)
end

-- Lưu file dart không bị chặn: ghi ngay, format + fixAll chạy nền
function M.setup()
	vim.api.nvim_create_autocmd("BufWritePost", {
		group = vim.api.nvim_create_augroup("flutter_save", { clear = true }),
		pattern = "*.dart",
		callback = function(event)
			post_save(event.buf)
		end,
	})
end

return M
