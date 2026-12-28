return {
	"mason-org/mason-lspconfig.nvim",
	dependencies = {
		{ "mason-org/mason.nvim", opts = {} },
		"neovim/nvim-lspconfig",
	},
	config = function()
		require("mason-lspconfig").setup()

		vim.api.nvim_create_autocmd("LspAttach", {
			group = vim.api.nvim_create_augroup("lsp-keymaps", { clear = true }),
			callback = function(event)
				local function map(keys, func, desc)
					vim.keymap.set("n", keys, func, { buf = event.buf, desc = "LSP: " .. desc })
				end

				map("ga", function()
					require("telescope.builtin").diagnostics({ severity = 1, root_dir = true })
				end, "Goto lsp error list")

				map("gq", function()
					require("telescope.builtin").diagnostics({ severity = 2, root_dir = true })
				end, "Goto lsp warning list")

				map("gd", vim.lsp.buf.definition, "[G]oto [D]efinition")
				map("gr", vim.lsp.buf.references, "[G]oto [R]eferences")
				map("gI", vim.lsp.buf.implementation, "[G]oto [I]mplementation")
				map("gt", vim.lsp.buf.type_definition, "[G]oto [T]ype Definition")

				map("gl", function()
					vim.diagnostic.open_float(nil, { focusable = true })
				end, "Open LSP Diagnostic Float")

				map("g0", require("telescope.builtin").lsp_document_symbols, "Document Symbols")
				map("gw", require("telescope.builtin").lsp_dynamic_workspace_symbols, "Workspace [S]ymbols")

				map("<leader>r", vim.lsp.buf.rename, "[Re]name")
				map("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction")
				map("K", vim.lsp.buf.hover, "Hover Documentation")
				map("gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
			end,
		})

		local python = require("lspconf.python")
		vim.lsp.config("ruff", {
			root_markers = python.root_markers,
			cmd = python.server("ruff", "server"),
		})

		vim.lsp.config("basedpyright", {
			root_markers = python.root_markers,
			cmd = python.server("basedpyright-langserver", "--stdio"),
			before_init = function(_, config)
				local interpreter = python.venv_bin(config.root_dir, "python")
				if interpreter then
					config.settings.python = { pythonPath = interpreter }
				end
			end,
			settings = {
				basedpyright = {
					analysis = {
						diagnosticMode = "workspace",
						typeCheckingMode = "standard",
					},
				},
			},
		})

		-- System language servers aren't auto-enabled by Mason.
		for _, server in ipairs({ "clangd", "zls" }) do
			if vim.fn.executable(server) == 1 then
				vim.lsp.enable(server)
			end
		end

		vim.lsp.config("ada_language_server", {
			cmd = { "ada_language_server" },
			filetypes = { "ada" },
		})
	end,
}
