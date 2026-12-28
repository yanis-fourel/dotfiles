return {
	"Wansmer/treesj",
	cmd = { "TSJToggle", "TSJJoin", "TSJSplit" },
	keys = {
		{ "<leader>m", "<cmd>TSJToggle<CR>", desc = "Toggle split/join" },
	},
	opts = {
		use_default_keymaps = false,
		max_join_length = 4096,
	},
}
