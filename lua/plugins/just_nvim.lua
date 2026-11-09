-- chạy task trong justfile
return {
	"nxuv/just.nvim",
	dependencies = { "nvim-lua/plenary.nvim" },
	cmd = { "Just", "JustSelect", "JustStop", "JustCreateTemplate" },
	keys = {
		{ "<leader>ss", "<cmd>JustSelect<cr>", desc = "Just: Select task" },
		{ "<leader>sr", "<cmd>Just<cr>", desc = "Just: Run default task" },
		{ "<leader>sq", "<cmd>JustStop<cr>", desc = "Just: Stop task" },
		{ "<leader>sc", "<cmd>JustCreateTemplate<cr>", desc = "Just: Create justfile" },
		{
			"<leader>sl",
			function()
				-- Quickfix đang mở thì đóng, chưa mở thì mở
				vim.cmd(vim.fn.getqflist({ winid = 0 }).winid ~= 0 and "cclose" or "copen")
			end,
			desc = "Just: Toggle output",
		},
	},
	opts = {
		-- Mở quickfix cho mọi task, không chỉ task lỗi hoặc task tên run
		open_qf_on_any = true,
	},
}
