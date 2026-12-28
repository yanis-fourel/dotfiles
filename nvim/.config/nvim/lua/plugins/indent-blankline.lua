return {
	"lukas-reineke/indent-blankline.nvim",
	main = "ibl",
	opts = {
		scope = {
			enabled = true,
			show_exact_scope = true,
			show_end = false,
			include = {
				node_type = { lua = { "return_statement", "table_constructor" } },
			},
		},
	},
}
