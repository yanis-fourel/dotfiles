local M = {}

-- Use the nearest project for both LSP clients and Conform, even when :cd is elsewhere.
M.root_markers = {
	{
		".venv",
		"pyproject.toml",
		"pyrightconfig.json",
		"setup.py",
		"setup.cfg",
		"requirements.txt",
		"Pipfile",
		"ruff.toml",
		".ruff.toml",
		".git",
	},
}

function M.venv_bin(root, name)
	if root then
		local path = vim.fs.joinpath(root, ".venv", "bin", name)
		if vim.fn.executable(path) == 1 then
			return path
		end
	end
end

function M.server(name, arg)
	return function(dispatchers, config)
		local command = M.venv_bin(config.root_dir, name) or name
		return vim.lsp.rpc.start({ command, arg }, dispatchers, { cwd = config.root_dir })
	end
end

return M
