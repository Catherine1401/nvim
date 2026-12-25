-- Các lệnh go chạy trong khung output, luôn tính từ gốc module của file đang mở
local project = require("config.go.project")

local M = {}

-- Tạo hàm chạy một lệnh ở gốc module
local function at_root(cmd)
	return function()
		local root = project.root_or_warn()
		if root then
			project.run(vim.deepcopy(cmd), root)
		end
	end
end

M.build = at_root({ "go", "build", "-o", "/dev/null", "./..." })
M.vet = at_root({ "go", "vet", "./..." })
M.lint = at_root({ "golangci-lint", "run", "./..." })
M.vulncheck = at_root({ "govulncheck", "./..." })
M.download = at_root({ "go", "mod", "download" })
M.tidy = at_root({ "go", "mod", "tidy" })

function M.fix()
	local root = project.root_or_warn()
	if root then
		project.run({ "go", "fix", project.package(root) }, root)
	end
end

function M.generate()
	local file = vim.api.nvim_buf_get_name(0)
	if vim.fn.search("^//go:generate ", "nw") == 0 then
		return project.notify("File này không có dòng //go:generate nào")
	end
	project.run({ "go", "generate", vim.fs.basename(file) }, vim.fs.dirname(file))
end

-- File lẻ ngoài module vẫn chạy được bằng go run <file>
function M.run()
	local root, file = project.root(), vim.api.nvim_buf_get_name(0)
	if root then
		project.run({ "go", "run", project.package(root) }, root)
	else
		project.run({ "go", "run", file }, vim.fs.dirname(file))
	end
end

-- Bật/tắt cây cấu trúc package; go.nvim cần đứng trong thư mục của package
function M.outline()
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "guihua" and vim.api.nvim_win_get_config(win).relative == "" then
			return vim.api.nvim_win_close(win, true)
		end
	end
	if not project.root_or_warn() then
		return
	end
	-- Cây mở ra sau một lúc và cướp con trỏ, nên trả con trỏ về code
	local origin = vim.api.nvim_get_current_win()
	vim.api.nvim_create_autocmd("FileType", {
		group = vim.api.nvim_create_augroup("GoOutline", {}),
		pattern = "guihua",
		once = true,
		callback = vim.schedule_wrap(function()
			if vim.api.nvim_win_is_valid(origin) then
				vim.api.nvim_set_current_win(origin)
			end
		end),
	})
	local ignored = vim.o.eventignore
	vim.o.eventignore = "DirChanged,DirChangedPre"
	local previous = vim.fn.chdir(vim.fs.dirname(vim.api.nvim_buf_get_name(0)))
	pcall(vim.cmd, "GoPkgOutline")
	vim.fn.chdir(previous)
	vim.o.eventignore = ignored
end

return M
