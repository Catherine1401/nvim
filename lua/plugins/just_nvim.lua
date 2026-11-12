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
	config = function(_, opts)
		require("just").setup(opts)
		-- Plugin im lặng khi chạy task nên tự thêm thông báo bắt đầu/xong/lỗi/dừng
		require("config.just_notify").setup()
		-- Ô nhập tham số hiện mặc định trong ngoặc và để trống, nhập đè không phải xóa
		require("config.just_args").setup()
		-- Con trỏ vào quickfix khi chạy task, đóng quickfix thì về editor chứ không về neo-tree
		require("config.just_focus").setup()
	end,
}
