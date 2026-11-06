-- chạy task trong justfile
return {
	"nxuv/just.nvim",
	dependencies = { "nvim-lua/plenary.nvim" },
	cmd = { "Just", "JustSelect", "JustStop", "JustCreateTemplate" },
	opts = {},
}
