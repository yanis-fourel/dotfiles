local python = require("lspconf.python")

local function find_ruff_cmd(_, ctx)
	local root = vim.fs.root(ctx.buf, python.root_markers)
	return python.venv_bin(root, "ruff") or "ruff"
end

return {
	"stevearc/conform.nvim",
	event = { "BufWritePre" },
	cmd = { "ConformInfo" },
	opts = {
		formatters_by_ft = {
			python = { "ruff_fix", "ruff_format", "ruff_organize_imports" },
			lua = { "stylua" },
			javascript = { "prettier" },
			typescript = { "prettier" },
			go = { "gofmt" },
			ada = { lsp_format = "prefer" },
		},

		format_on_save = {
			timeout_ms = 1000,
		},

		formatters = {
			ruff_fix = {
				command = find_ruff_cmd,
				args = { "check", "--fix", "--exit-zero", "--stdin-filename", "$FILENAME", "-" },
				stdin = true,
			},
			ruff_format = {
				command = find_ruff_cmd,
				args = { "format", "--stdin-filename", "$FILENAME", "-" },
				stdin = true,
			},
			ruff_organize_imports = {
				command = find_ruff_cmd,
				args = { "check", "--select", "I", "--fix", "--exit-zero", "--stdin-filename", "$FILENAME", "-" },
				stdin = true,
			},
		},
	},
}
