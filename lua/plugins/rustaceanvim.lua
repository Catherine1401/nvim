return {
	"mrcjkb/rustaceanvim",
	version = "^9",
	-- Plugin tự lazy-load theo filetype rust, README yêu cầu không để lazy.nvim trì hoãn
	lazy = false,
	keys = {
		{ "<leader>ur", "<cmd>RustLsp runnables<cr>", ft = "rust", desc = "Chọn và chạy target" },
		{ "<leader>ut", "<cmd>RustLsp testables<cr>", ft = "rust", desc = "Chọn và chạy test" },
		{ "<leader>ud", "<cmd>RustLsp debuggables<cr>", ft = "rust", desc = "Chọn target để debug" },
		{ "<leader>ua", "<cmd>RustLsp codeAction<cr>", ft = "rust", desc = "Code action (gom nhóm)" },
		{ "<leader>uh", "<cmd>RustLsp hover actions<cr>", ft = "rust", desc = "Hover kèm hành động" },
		{ "<leader>ue", "<cmd>RustLsp expandMacro<cr>", ft = "rust", desc = "Bung macro" },
		{ "<leader>ux", "<cmd>RustLsp explainError<cr>", ft = "rust", desc = "Giải thích mã lỗi kế tiếp" },
		{ "<leader>ug", "<cmd>RustLsp renderDiagnostic<cr>", ft = "rust", desc = "Lỗi đầy đủ như cargo build" },
		{ "<leader>uc", "<cmd>RustLsp openCargo<cr>", ft = "rust", desc = "Mở Cargo.toml" },
		{ "<leader>uo", "<cmd>RustLsp openDocs<cr>", ft = "rust", desc = "Mở docs.rs của symbol" },
		{ "<leader>up", "<cmd>RustLsp parentModule<cr>", ft = "rust", desc = "Về module cha" },
	},
}
