-- Android: build, chạy, logcat, Gradle tasks cho module native của app React Native
return {
	"iamironz/android-nvim-plugin",
	keys = {
		{ "<leader>pm", "<cmd>AndroidMenu<cr>", desc = "Android: Menu" },
		{ "<leader>pb", "<cmd>AndroidBuild<cr>", desc = "Android: Build, install and run" },
		{ "<leader>pr", "<cmd>AndroidRun<cr>", desc = "Android: Run" },
		{ "<leader>ps", "<cmd>AndroidRunStop<cr>", desc = "Android: Stop" },
		{ "<leader>pl", "<cmd>AndroidLogcat<cr>", desc = "Android: Logcat" },
		{ "<leader>pg", "<cmd>AndroidGradleTasks<cr>", desc = "Android: Gradle tasks" },
	},
	opts = {
		-- Tắt phím mặc định <leader>a* vì nhóm a đã thuộc Claude Code
		keymaps = { enabled = false },
	},
	config = function(_, opts)
		require("android").setup(opts)
		-- Project React Native để Gradle trong android/ nên plugin cần tìm thêm thư mục này
		require("config.android_root").setup()
	end,
}
