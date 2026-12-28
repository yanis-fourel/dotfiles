return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		local ts = require("nvim-treesitter")
		vim.treesitter.language.register("hyprlang", "hypr")

		-- Upstream doesn't ship tmux; its grammar repository includes Neovim queries.
		vim.api.nvim_create_autocmd("User", {
			pattern = "TSUpdate",
			callback = function()
				local parsers = require("nvim-treesitter.parsers")
				parsers.tmux = parsers.tmux
					or {
						install_info = {
							url = "https://github.com/Freed-Wu/tree-sitter-tmux",
							revision = "aefc10952f29591208623f8c5e28885fcdbc1379",
							queries = "queries",
						},
					}
			end,
		})

		ts.install({
			"bash",
			"c",
			"cpp",
			"diff",
			"html",
			"hyprlang",
			"javascript",
			"json",
			"lua",
			"luadoc",
			"markdown",
			"python",
			"rust",
			"typescript",
			"vim",
			"vimdoc",
			"yaml",
		})

		vim.api.nvim_create_autocmd("FileType", {
			callback = function(event)
				local lang = vim.treesitter.language.get_lang(event.match)
				local parser = require("nvim-treesitter.parsers")[lang]
				if not parser or not parser.install_info or parser.tier == 4 then
					return
				end

				local function highlight()
					if
						vim.api.nvim_buf_is_loaded(event.buf)
						and vim.bo[event.buf].filetype == event.match
						and #vim.treesitter.query.get_files(lang, "highlights") > 0
					then
						vim.treesitter.start(event.buf, lang)
					end
				end

				if vim.list_contains(ts.get_installed("parsers"), lang) then
					highlight()
				else
					-- Start highlighting in the original buffer when installation finishes.
					ts.install({ lang }):await(vim.schedule_wrap(function(err, installed)
						if not err and installed then
							highlight()
						end
					end))
				end
			end,
		})
	end,
}
