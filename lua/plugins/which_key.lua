return {
	{
		"folke/which-key.nvim",
		event = "VeryLazy", -- Load sau cùng để không chặn khởi động
		init = function()
			vim.o.timeout = true
			vim.o.timeoutlen = 300 -- Thời gian chờ 300ms là chuẩn vàng
		end,
		opts = {
			-- 1. CẤU HÌNH GIAO DIỆN (UI)
			-- Dùng preset 'modern' cho đẹp (có viền bo, màu sắc dịu)
			preset = "modern",

			-- Tùy chỉnh độ trễ hiển thị
			delay = function(ctx)
				return ctx.plugin and 0 or 200
			end,

			-- Cấu hình cửa sổ popup
			win = {
				border = "rounded", -- Viền bo tròn đồng bộ với hệ thống
				padding = { 1, 2 }, -- Khoảng cách lề cho thoáng
				title = true, -- Hiện tiêu đề phím đang ấn
			},

			-- Cấu hình Icon
			icons = {
				breadcrumb = "»", -- Dấu phân cách breadcrumb
				separator = "➜", -- Dấu mũi tên chỉ dẫn
				group = "+", -- Dấu cộng cho nhóm (folder)
				rules = false, -- Tắt rules tự động nếu cậu muốn tự kiểm soát icon
			},

			-- 2. ĐỊNH NGHĨA NHÓM PHÍM (SPEC V3)
			-- Đây là cú pháp mới nhất của WhichKey v3
			spec = {
				{
					mode = { "n", "v" }, -- Áp dụng cho Normal và Visual mode

					-- Nhóm các phím chức năng lại với nhau
					{ "<leader>b", group = "Buffer" },
					{ "<leader>f", group = "File/Find" },
					{ "<leader>g", group = "Git" },
					{ "<leader>d", group = "Diagnostics" },
					{ "<leader>c", group = "Conflict" },
					{ "<leader>a", group = "AI/Claude Code" },
					{ "<leader>m", group = "Markdown/Multicursor" },

					-- Nhóm riêng cho Flutter (Cậu là Flutter dev mà)
					{ "<leader>r", group = "Flutter Tools", icon = " " },
					{ "<leader>o", group = "Codex" },
					{ "<leader>j", group = "Go" },
					{ "<leader>v", group = "Go: công cụ khác" },
					{ "<leader>k", group = "Debug" },
					{ "<leader>h", group = "Notebook" },
					{ "<leader>s", group = "Just" },
					{ "<leader>l", group = "Java" },
					{ "<leader>p", group = "Android" },
					{ "<leader>u", group = "Rust" },
				},
			},
		},

		-- Cấu hình phím tắt kích hoạt thủ công
		keys = {
			{
				"<leader>?",
				function()
					require("which-key").show({ global = false })
				end,
				desc = "Buffer Local Keymaps (Which-Key)",
			},
		},
	},
}
