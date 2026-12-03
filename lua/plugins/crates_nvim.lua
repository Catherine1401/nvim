-- Phím riêng cho buffer Cargo.toml, gắn khi LSP nội bộ của crates.nvim attach
local function set_keys(_, bufnr)
	local crates = require("crates")
	local function map(lhs, rhs, desc)
		vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = desc })
	end
	map("<leader>uv", crates.show_versions_popup, "Danh sách phiên bản crate")
	map("<leader>uf", crates.show_features_popup, "Bật/tắt feature crate")
	map("<leader>uu", crates.update_all_crates, "Cập nhật mọi crate (bản tương thích)")
	map("<leader>un", crates.upgrade_all_crates, "Nâng mọi crate lên bản mới nhất")
end

return {
	"saecki/crates.nvim",
	tag = "stable",
	event = { "BufRead Cargo.toml" },
	config = function()
		require("crates").setup({
			-- LSP chạy trong nvim: gợi ý qua blink.cmp, code action (gra) và hover (K)
			lsp = {
				enabled = true,
				on_attach = set_keys,
				actions = true,
				completion = true,
				hover = true,
			},
		})
	end,
}
