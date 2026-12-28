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
