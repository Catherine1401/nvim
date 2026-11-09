return {
	"wa11breaker/flutter-bloc.nvim",
	dependencies = {
		"nvimtools/none-ls.nvim", -- Required for code actions
	},
	opts = {
		bloc_type = "default", -- Choose from: 'default', 'equatable', 'freezed'
		use_sealed_classes = false,
		enable_code_actions = true,
	},
	config = function(_, opts)
		-- none-ls phải setup thì mới tạo client null-ls cung cấp code action của bloc
		require("null-ls").setup()
		require("flutter-bloc").setup(opts)
	end,
}
