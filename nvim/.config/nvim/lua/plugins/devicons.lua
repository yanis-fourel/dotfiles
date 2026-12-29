return {
	"nvim-tree/nvim-web-devicons",
	opts = {
		-- Use Kanagawa's crystal blue for YAML icons and Markdown fence labels.
		override_by_extension = {
			yaml = { icon = "", color = "#7E9CD8", cterm_color = "110", name = "Yaml" },
			yml = { icon = "", color = "#7E9CD8", cterm_color = "110", name = "Yml" },
		},
	},
}
