-- Collection of various small independent plugins/modules
return {
	"nvim-mini/mini.nvim",
	config = function()
		-- Better Around/Inside textobjects
		--
		-- Examples:
		--  - va)  - [V]isually select [A]round [)]paren
		--  - yinq - [Y]ank [I]nside [N]ext [']quote
		--  - ci'  - [C]hange [I]nside [']quote
		require("mini.ai").setup({ n_lines = 500 })

		-- Add/delete/replace surroundings (brackets, quotes, etc.)
		--
		-- - Saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
		-- - Sd'   - [S]urround [D]elete [']quotes
		-- - Sr)'  - [S]urround [R]eplace [)] [']
		local surround = require("mini.surround")
		surround.setup({
			mappings = {
				add = "Sa", -- Add surrounding in Normal and Visual modes
				delete = "Sd", -- Delete surrounding
				find = "Sf", -- Find surrounding (to the right)
				find_left = "SF", -- Find surrounding (to the left)
				highlight = "Sh", -- Highlight surrounding
				replace = "Sr", -- Replace surrounding
			},
		})
		vim.keymap.set("n", "Sn", surround.update_n_lines, { desc = "Set surround search range" })
	end,
}
