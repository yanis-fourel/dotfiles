-- Pipetable runs the equivalent of :set nowrap on every refresh, even outside tables.
-- Preserve both the current buffer's setting and the window default for new buffers.
local function preserve_wrap()
	local manager = require("pipetable.manager")
	local refresh = manager.refresh
	manager.refresh = function(buf)
		local win = manager.win_for(buf or vim.api.nvim_get_current_buf())
		if not win then
			return
		end
		local global = { win = win, scope = "global" }
		local wrap, default = vim.wo[win].wrap, vim.api.nvim_get_option_value("wrap", global)
		refresh(buf)
		if vim.wo[win].wrap ~= wrap then
			vim.wo[win][0].wrap = wrap
		end
		if vim.api.nvim_get_option_value("wrap", global) ~= default then
			vim.api.nvim_set_option_value("wrap", default, global)
		end
	end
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
		dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.nvim" },
		opts = {
			-- Keep the bullet and center the icon in the three columns of [ ].
			checkbox = { bullet = true, left_pad = 1 },
			-- Pipetable draws tables and keeps the active row concealed.
			pipe_table = { enabled = false },
			win_options = { concealcursor = { rendered = "nvic" } },
		},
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
			require("pipetable").setup(opts)
			preserve_wrap()
			enable_table_counts()
		end,
	},
	{
		"delphinus/md-render.nvim",
		version = "*",
		cmd = "MdRender",
	},
}
