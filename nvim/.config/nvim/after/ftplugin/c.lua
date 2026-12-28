-- Exclusive creation also protects existing symlinks and concurrent Neovim sessions.
local path = vim.fn.expand("~/.clang-format")
local fd, err, code = vim.uv.fs_open(path, "wx", 420)
if not fd then
	if code ~= "EEXIST" then
		vim.notify(err, vim.log.levels.ERROR)
	end
	return
end

local config = [[
BasedOnStyle: LLVM
IndentWidth: 4
AllowShortFunctionsOnASingleLine: Empty
IndentPPDirectives: AfterHash
QualifierAlignment: Left
]]
local written, write_err = vim.uv.fs_write(fd, config, 0)
vim.uv.fs_close(fd)
if written ~= #config then
	vim.notify(write_err or ("Incomplete write to " .. path), vim.log.levels.ERROR)
end
