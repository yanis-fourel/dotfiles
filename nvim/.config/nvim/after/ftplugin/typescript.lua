local group = vim.api.nvim_create_augroup("ts-remove-unused-imports", { clear = false })
vim.api.nvim_clear_autocmds({ group = group, buf = 0 })
vim.api.nvim_create_autocmd("BufWritePre", {
	group = group,
	buf = 0,
	callback = function(event)
		local client = vim.lsp.get_clients({ bufnr = event.buf, name = "ts_ls" })[1]
		if not client then
			return
		end

		-- The direct command skips the code-action provider's wait for diagnostics.
		client:request_sync("workspace/executeCommand", {
			command = "_typescript.organizeImports",
			arguments = { vim.api.nvim_buf_get_name(event.buf), { mode = "RemoveUnused" } },
		}, 1000, event.buf)
	end,
})
