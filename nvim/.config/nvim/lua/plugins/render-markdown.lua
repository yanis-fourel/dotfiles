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
		main = "pipetable",
		opts = {},
	},
	{
		"delphinus/md-render.nvim",
		version = "*",
		cmd = "MdRender",
	},
}
