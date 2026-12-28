vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("diagnostic")
require("options")
require("keymaps")
require("autocmd")

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins")

vim.cmd.packadd("nvim.undotree")
vim.api.nvim_create_user_command("UndoTree", "Undotree", { desc = "Toggle the undo tree" })
