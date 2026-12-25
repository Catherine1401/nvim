return {
	"ray-x/go.nvim",
	dependencies = { "ray-x/guihua.lua", "neovim/nvim-lspconfig" },
	ft = { "go", "gomod" },
	config = function()
		-- gopls do go.nvim dựng, dùng capabilities của blink.cmp và phím LSP sẵn có (nhóm UserLspConfig)
		require("go").setup({
			lsp_cfg = { capabilities = require("blink.cmp").get_lsp_capabilities() },
			lsp_keymaps = false,
			-- Binary goimports vừa format vừa sắp import; mặc định 'gopls' chỉ sắp import
			goimports = "goimports",
			-- DAP do nvim_dap_ui.lua lo: tắt sign emoji, UI trùng, phím một chữ và virtual text của go.nvim
			icons = false,
			dap_debug_gui = false,
			dap_debug_keymap = false,
			dap_debug_vt = false,
			-- Tắt inlay hint (kiểu biến, tên tham số như int, w:, a...:) mà go.nvim bật mặc định
			lsp_inlay_hints = { enable = false },
		})
		-- Format đồng bộ trước khi ghi: bản chạy nền của go.nvim ghi đè nhầm file khác nếu chuyển file ngay sau khi lưu
		vim.api.nvim_create_autocmd("BufWritePre", {
			group = vim.api.nvim_create_augroup("GoFormat", {}),
			pattern = "*.go",
			callback = function(ev)
				-- Code đang sai cú pháp thì vẫn lưu, không báo thêm vì gopls đã báo
				require("conform").format({ bufnr = ev.buf, formatters = { "goimports" }, timeout_ms = 2000, quiet = true })
			end,
		})
	end,
	keys = {
		{ "<leader>jt", "<cmd>GoTestFunc<cr>", ft = "go", desc = "Chạy test gần con trỏ" },
		{ "<leader>jf", "<cmd>GoTestFile<cr>", ft = "go", desc = "Chạy test của file" },
		{ "<leader>jp", "<cmd>GoTestPkg<cr>", ft = "go", desc = "Chạy test của package" },
	},
}
