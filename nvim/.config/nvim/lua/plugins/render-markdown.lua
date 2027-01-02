-- Pipetable uses :set (not :setlocal) on both refresh and buffer leave.
-- Until it exposes an opt-out, exclude wrap from its private list before setup.
local function exclude_wrap()
	local init = require("pipetable.manager").init
	local nups = type(init) == "function" and debug.getinfo(init, "u").nups or 0
	for i = 1, nups do
		local name, options = debug.getupvalue(init, i)
		if name == "WO_NAMES" and vim.islist(options) then
			local index = vim.fn.index(options, "wrap")
			if index >= 0 then
				table.remove(options, index + 1)
			end
			return
		end
	end
	vim.notify("Pipetable's window options changed; check Markdown wrapping", vim.log.levels.WARN)
end

-- Pipetable's arrow and hjkl mappings pass only a direction, ignoring the count.
local function enable_table_counts()
	local nav = require("pipetable.navigate")
	local move_col, move_row = nav.move_col, nav.move_row

	nav.move_col = function(buf, step)
		move_col(buf, step * vim.v.count1)
	end

	nav.move_row = function(buf, step, selecting)
		local count = vim.v.count1
		if count == 1 then
			return move_row(buf, step, selecting)
		end

		-- Native j/k follows relative numbers, including folds but not virtual borders.
		local state = require("pipetable.state").get(buf)
		local tbl = state.tables[state.active.ti]
		vim.cmd.normal({ count .. (step < 0 and "k" or "j"), bang = true })
		local line = vim.fn.line(".") - 1
		if not selecting and (line < tbl.range[1] or line > tbl.range[2]) then
			-- Sync the new location now, even if the previous table move is still pending.
			state.internal_move = false
			return require("pipetable.manager").on_cursor(buf)
		end

		-- The Markdown separator has a line number but no selectable cells.
		if line == tbl.delim_lnum then
			line = line + step
		end
		local row = nav.row_index_for_lnum(tbl, line)
		move_row(buf, row - state.active.row, selecting)
	end
end

return {
	{
		"MeanderingProgrammer/render-markdown.nvim",
		ft = "markdown",
		dependencies = {
			"nvim-treesitter/nvim-treesitter",
			"nvim-mini/mini.nvim",
			{
				"dpezto/obsidian-query.nvim",
				opts = { picker = { backend = "telescope", style = "rich" } },
			},
		},
		opts = {
			-- Keep the bullet and center the icon in the three columns of [ ].
			checkbox = { bullet = true, left_pad = 1 },
			-- Pipetable draws tables and keeps the active row concealed.
			pipe_table = { enabled = false },
			win_options = { concealcursor = { rendered = "nvic" } },
		},
		config = function(_, opts)
			opts.custom_handlers = {
				markdown = require("obsidian-query").handler,
				markdown_inline = require("obsidian-query.inline").handler,
			}
			require("render-markdown").setup(opts)
		end,
	},
	{
		"dominic-righthere/markdown-pipetable.nvim",
		ft = "markdown",
		opts = {
			-- Let the window width limit the table instead of capping each column at 40.
			column = { max_width = math.huge },
			border = { style = "rows" },
		},
		config = function(_, opts)
			exclude_wrap()
			require("pipetable").setup(opts)
			enable_table_counts()
		end,
	},
	{
		"delphinus/md-render.nvim",
		version = "*",
		cmd = "MdRender",
	},
}
