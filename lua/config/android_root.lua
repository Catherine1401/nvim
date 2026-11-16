local M = {}

local SETTINGS_FILES = { "settings.gradle", "settings.gradle.kts" }

-- File tồn tại thật, dùng khi plugin không truyền hàm exists
local function default_exists(path)
	local stat = vim.uv.fs_stat(path)
	return stat ~= nil and stat.type == "file"
end

-- Thư mục android/ của project React Native nằm ngay dưới dir, nil nếu không có
local function rn_android_dir(dir, exists)
	local android_dir = dir .. "/android"
	for _, name in ipairs(SETTINGS_FILES) do
		if exists(android_dir .. "/" .. name) then
			return android_dir
		end
	end
end

-- Thư mục con trực tiếp của dir có android/ chứa settings.gradle, dùng khi cwd là gốc repo
local function child_android_dir(dir, exists)
	for name, kind in vim.fs.dir(dir) do
		local android_dir = kind == "directory" and rn_android_dir(dir .. "/" .. name, exists)
		if android_dir then
			return android_dir
		end
	end
end

-- Bọc find_root: đi ngược lên không thấy settings.gradle thì tìm android/ ở từng thư mục cha
function M.setup()
	local workspace = require("android.gradle.workspace")
	local find_root = workspace.find_root
	workspace.find_root = function(start_path, exists)
		local root = find_root(start_path, exists)
		if root or not start_path then
			return root
		end
		local check = exists or default_exists
		for dir in vim.fs.parents(start_path .. "/_") do
			local android_dir = rn_android_dir(dir, check)
			if android_dir then
				return android_dir
			end
		end
		-- Không có file đang mở (menu, cwd làm đường dẫn) thì thử thêm các thư mục con
		local stat = vim.uv.fs_stat(start_path)
		if stat and stat.type == "directory" then
			return child_android_dir(start_path, check)
		end
	end
end

return M
