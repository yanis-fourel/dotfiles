vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
	callback = function()
		vim.hl.hl_op()
	end,
})

-- Open help as vertical split
vim.api.nvim_create_autocmd("BufEnter", {
	pattern = "*.txt",
	group = vim.api.nvim_create_augroup("help_group", { clear = true }),
	command = "if &buftype == 'help' | wincmd L | endif",
})

-- Replace Neovim's W325 notification, but keep the recovery prompt for
-- stale, foreign or unreadable swap files. swapinfo returns pid 0 if dead.
vim.api.nvim_create_autocmd("SwapExists", {
	group = vim.api.nvim_create_augroup("nvim.swapfile", { clear = true }),
	desc = "Silently edit alongside another local instance of mine",
	callback = function()
		local info = vim.fn.swapinfo(vim.v.swapname)
		local user = vim.uv.os_get_passwd()
		if not info.error and info.pid > 0 and user and info.user == user.username and info.host == vim.fn.hostname() then
			vim.v.swapchoice = "e"
		end
	end,
})

-- Reload clean buffers only; leave unsaved edits and conflict warnings to Neovim.
vim.opt.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
	group = vim.api.nvim_create_augroup("check_external_changes", { clear = true }),
	command = "checktime",
})
