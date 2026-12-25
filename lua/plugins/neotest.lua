-- Hai phím bật/tắt cửa sổ cũng dùng được khi đang đứng trong chính cửa sổ đó
local PANEL_FT = { "go", "neotest-summary", "go-output" }

-- action: tên hàm trong lua/config/go/test.lua, chỉ nạp khi bấm
local function key(lhs, action, desc)
	return {
		lhs,
		function()
			require("config.go.test")[action]()
		end,
		ft = "go",
		desc = desc,
	}
end

return {
	"nvim-neotest/neotest",
	dependencies = {
		"nvim-neotest/nvim-nio",
		"nvim-lua/plenary.nvim",
		"nvim-treesitter/nvim-treesitter",
		{ "fredrikaverpil/neotest-golang", version = "*" },
	},
	keys = {
		key("<leader>jt", "nearest", "Chạy test (hoặc case) gần con trỏ"),
		key("<leader>jf", "file", "Chạy test của file"),
		key("<leader>jp", "package", "Chạy test của package"),
		key("<leader>jy", "all", "Chạy mọi test của dự án"),
		key("<leader>jl", "last", "Chạy lại lần test trước"),
		key("<leader>jk", "debug", "Debug test gần con trỏ"),
		{ "<leader>jq", function() require("config.go.test").stop() end, ft = PANEL_FT, desc = "Dừng test hoặc lệnh Go đang chạy" },
		key("<leader>jw", "watch", "Bật/tắt tự chạy lại test khi lưu"),
		key("<leader>jn", "next_failed", "Tới test lỗi kế tiếp"),
		key("<leader>jo", "output", "Output của test gần con trỏ"),
		{ "<leader>jz", function() require("config.go.panel").toggle() end, ft = PANEL_FT, desc = "Bật/tắt khung output" },
		{ "<leader>jv", function() require("neotest").summary.toggle() end, ft = PANEL_FT, desc = "Bật/tắt cây test" },
	},
	config = function()
		require("neotest").setup({
			adapters = {
				require("neotest-golang")({
					-- gotestsum ghi kết quả ra file nên không hỏng khi test in ký tự lạ; máy chưa cài thì dùng go test
					runner = vim.fn.executable("gotestsum") == 1 and "gotestsum" or "go",
					-- Nhận cả test viết theo suite của testify
					testify_enabled = true,
					dap_mode = "manual",
					dap_manual_config = require("config.go.debug").test_config,
				}),
			},
			default_strategy = require("config.go.test").strategy,
			consumers = { go = require("config.go.test").consumer },
			-- Khung của config.go.panel đã hiện output và lỗi; quickfix của neotest tự bật và cướp con trỏ
			output = { open_on_run = false },
			output_panel = { enabled = false },
			quickfix = { enabled = false },
		})
	end,
}
