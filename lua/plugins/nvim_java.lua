-- Java và Spring Boot: jdtls, debug, test, Spring Boot Tools (tự cài qua mason)
return {
	"nvim-java/nvim-java",
	ft = "java",
	config = function()
		require("java").setup()
		-- Dùng capabilities của blink.cmp cho jdtls giống các server khác
		vim.lsp.config("jdtls", { capabilities = require("blink.cmp").get_lsp_capabilities() })
		vim.lsp.enable("jdtls")
	end,
	keys = {
		{ "<leader>lr", "<cmd>JavaRunnerRunMain<cr>", ft = "java", desc = "Java: Chạy ứng dụng" },
		{ "<leader>ls", "<cmd>JavaRunnerStopMain<cr>", ft = "java", desc = "Java: Dừng ứng dụng" },
		{ "<leader>ll", "<cmd>JavaRunnerToggleLogs<cr>", ft = "java", desc = "Java: Bật/tắt log" },
		{ "<leader>lt", "<cmd>JavaTestRunCurrentMethod<cr>", ft = "java", desc = "Java: Chạy test gần con trỏ" },
		{ "<leader>lc", "<cmd>JavaTestRunCurrentClass<cr>", ft = "java", desc = "Java: Chạy test của class" },
		{ "<leader>ld", "<cmd>JavaTestDebugCurrentMethod<cr>", ft = "java", desc = "Java: Debug test gần con trỏ" },
		{ "<leader>lb", "<cmd>JavaBuildBuildWorkspace<cr>", ft = "java", desc = "Java: Build workspace" },
		{ "<leader>lp", "<cmd>JavaProfile<cr>", ft = "java", desc = "Java: Profile" },
	},
}
