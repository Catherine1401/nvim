-- Phím chỉ có trong file Go. action: tên hàm trong lua/config/go/<module>.lua, chỉ nạp khi bấm
local function key(lhs, module, action, desc, arg)
	return {
		lhs,
		function()
			require("config.go." .. module)[action](arg)
		end,
		ft = "go",
		desc = desc,
	}
end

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
		require("config.go.panel").setup()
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
		-- Hay dùng (test nằm ở neotest.lua)
		{ "<leader>ja", "<cmd>GoAlt<cr>", ft = "go", desc = "Chuyển giữa file code và file test" },
		key("<leader>jb", "commands", "build", "Build thử cả dự án"),
		key("<leader>jc", "coverage", "run", "Tô dòng đã/chưa được test"),
		key("<leader>jd", "debug", "program", "Debug chương trình"),
		{ "<leader>je", "<cmd>GoIfErr<cr>", ft = "go", desc = "Chèn if err != nil" },
		key("<leader>jg", "edit", "add_tags", "Thêm tag json cho struct"),
		key("<leader>ji", "edit", "implement", "Sinh hàm để implement interface"),
		vim.tbl_extend("force", key("<leader>jj", "edit", "json_to_struct", "Đổi JSON đang chọn thành struct"), { mode = "x" }),
		key("<leader>jm", "commands", "tidy", "go mod tidy"),
		key("<leader>jr", "commands", "run", "Chạy chương trình"),
		key("<leader>js", "edit", "fill_struct", "Điền sẵn field của struct"),
		key("<leader>ju", "edit", "generate_tests", "Sinh khung test cho hàm"),
		{ "<leader>jx", "<cmd>Telescope commands default_text=Go<cr>", ft = "go", desc = "Mọi lệnh Go" },
		-- Công cụ khác
		key("<leader>va", "edit", "generate_tests", "Sinh khung test cho mọi hàm trong file", "all"),
		{ "<leader>vb", "<cmd>GoDocBrowser<cr>", ft = "go", desc = "Mở tài liệu trên trình duyệt" },
		key("<leader>vc", "edit", "comment", "Viết comment tài liệu"),
		key("<leader>vd", "commands", "download", "go mod download"),
		key("<leader>ve", "edit", "enum", "Sinh hàm cho enum"),
		key("<leader>vf", "commands", "fix", "go fix"),
		key("<leader>vg", "commands", "generate", "go generate"),
		key("<leader>vh", "coverage", "hide", "Ẩn màu coverage"),
		key("<leader>vl", "commands", "lint", "Soi lỗi bằng golangci-lint"),
		key("<leader>vm", "edit", "mock", "Sinh mock"),
		vim.tbl_extend("force", key("<leader>vo", "commands", "outline", "Bật/tắt cấu trúc của package"), { ft = { "go", "guihua" } }),
		{ "<leader>vr", "<cmd>GoGenReturn<cr>", ft = "go", desc = "Sinh biến nhận giá trị trả về" },
		key("<leader>vs", "edit", "fill_switch", "Điền đủ case của switch"),
		key("<leader>vt", "edit", "remove_tags", "Xoá mọi tag của struct"),
		key("<leader>vu", "commands", "vulncheck", "Tìm lỗ hổng bảo mật"),
		key("<leader>vv", "commands", "vet", "go vet"),
		key("<leader>vx", "edit", "generate_tests", "Sinh khung test cho hàm public", "exported"),
	},
}
