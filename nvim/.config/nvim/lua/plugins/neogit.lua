return {
	"NeogitOrg/neogit",
	cmd = { "Neogit", "NeogitCommit", "NeogitLogCurrent", "NeogitResetState" },
	keys = {
		{ "<leader>gs", "<cmd>Neogit<CR>", desc = "[G]it [S]tatus (and more)" },
	},
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-telescope/telescope.nvim",
		{
			"esmuellert/codediff.nvim",
			cmd = "CodeDiff",
			opts = { diff = { layout = "inline" } },
		},
	},
	opts = { diff_viewer = "codediff" },
}
