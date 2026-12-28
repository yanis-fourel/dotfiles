return {
	{
		"rebelot/kanagawa.nvim",
		priority = 1000,
		config = function()
			vim.o.background = "dark"
			vim.cmd.colorscheme("kanagawa")

			vim.keymap.set("n", "<leader>fc", function()
				require("telescope.builtin").colorscheme({ enable_preview = true })
			end, { desc = "[F]ind [C]olorscheme" })
		end,
	},
	{ "ellisonleao/gruvbox.nvim", lazy = true },
	{
		"sainnhe/everforest",
		lazy = true,
		init = function()
			vim.g.everforest_background = "hard"
		end,
	},
	{ "folke/tokyonight.nvim", lazy = true },
	{ "EdenEast/nightfox.nvim", lazy = true },
	{ "sainnhe/sonokai", lazy = true },
	{ "navarasu/onedark.nvim", lazy = true, opts = { style = "darker" } },
	{ "catppuccin/nvim", name = "catppuccin", lazy = true },
	{ "Mofiqul/dracula.nvim", lazy = true },
}
