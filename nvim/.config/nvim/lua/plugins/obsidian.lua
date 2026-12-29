return {
	"obsidian-nvim/obsidian.nvim",
	version = "*",
	ft = "markdown",
	cmd = "Obsidian",
	dependencies = { "nvim-telescope/telescope.nvim" },
	keys = {
		{ "<leader>fv", "<cmd>Obsidian workspace<CR>", desc = "Find [V]ault" },
		{ "<leader>f<leader>", "<cmd>Obsidian dailies<CR>", desc = "Obsidian [D]ailies" },
		{ "<leader>fo", "<cmd>Obsidian quick_switch<CR>", desc = "Find [O]bsidian notes" },
	},
	opts = {
		legacy_commands = false,
		picker = { name = "telescope.nvim" },
		workspaces = {
			{ name = "ndara", path = "~/Sync/Obsidian/ndara" },
			{ name = "vault2027", path = "~/Sync/Obsidian/vault2027" },
		},
		ui = { enable = false },
		checkbox = { order = { " ", "x" } },
		note_id_func = function(title, dir)
			-- Keep the title verbatim, but don't overwrite a note with the same name.
			local base = title or "Untitled"
			local id = base
			local n = 2
			while dir and (dir / (id .. ".md")):exists() do
				id = base .. " " .. n
				n = n + 1
			end
			return id
		end,
		daily_notes = {
			folder = "daily/",
			date_format = "YYYY-MM-DD",
			default_tags = { "daily" },
		},
	},
}
