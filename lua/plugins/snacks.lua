return {
	"folke/snacks.nvim",
	init = function()
		-- Đưa shim bin/inkscape lên PATH để magick vẽ SVG bằng rsvg-convert
		vim.env.PATH = vim.fn.stdpath("config") .. "/bin:" .. vim.env.PATH
	end,
	---@type snacks.Config
	opts = {
		image = {
			enabled = true,
			formats = {
				"png",
				"jpg",
				"jpeg",
				"gif",
				"bmp",
				"webp",
				"tiff",
				"heic",
				"avif",
				"mp4",
				"mov",
				"avi",
				"mkv",
				"webm",
				"pdf",
				"icns",
				"svg", -- thêm dòng này
			},
		},
		-- các module khác của bạn giữ nguyên...
	},
}
