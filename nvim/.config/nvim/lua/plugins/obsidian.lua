local function note_keymaps()
	if vim.b.obsidian_keys_set then
		return
	end
	vim.b.obsidian_keys_set = true

	local actions = require("obsidian.actions")
	local function map(lhs, rhs, desc, expr)
		vim.keymap.set("n", lhs, rhs, { buffer = true, desc = "Obsidian " .. desc, expr = expr })
	end
	map("gf", function()
		return require("obsidian.api").cursor_link() and "<cmd>Obsidian follow_link<CR>" or "gf"
	end, "Follow Link", true)
	map("<C-a>", actions.increment, "Increment", true)
	map("<C-x>", actions.decrement, "Decrement", true)
	map("]o", function()
		actions.nav_link("next", true)
	end, "Next Link")
	map("[o", function()
		actions.nav_link("prev", true)
	end, "Previous Link")
end

local workspaces, seen = {}, {}
local function add_vault(path)
	local real = vim.uv.fs_realpath(path)
	if real and not seen[real] then
		seen[real] = true
		table.insert(workspaces, { path = real })
	end
end

-- Obsidian defaults to the first workspace when outside a vault.
add_vault(vim.fn.expand("~/vault"))
for _, config in ipairs(vim.fn.glob("~/Sync/Obsidian/*/.obsidian", true, true)) do
	add_vault(vim.fs.dirname(config))
end

return {
	"obsidian-nvim/obsidian.nvim",
	version = "*",
	ft = "markdown",
	cmd = "Obsidian",
	dependencies = { "nvim-telescope/telescope.nvim" },
	init = function()
		-- Don't let Obsidian reclaim <CR> when Pipetable's cell editor closes.
		vim.g.obsidian_default_keymap = false
	end,
	keys = {
		{ "<leader>fv", "<cmd>Obsidian workspace<CR>", desc = "Find [V]ault" },
		{ "<leader>f<leader>", "<cmd>Obsidian dailies<CR>", desc = "Obsidian [D]ailies" },
		{
			"<leader>fo",
			function()
				if vim.bo.filetype == "oil" then
					local workspace = require("obsidian.workspace")
					local dir = require("oil").get_current_dir()
					local vault = dir and workspace.find(dir, Obsidian.workspaces)
					if vault and vault ~= Obsidian.workspace then
						workspace.set(vault)
					end
				end
				vim.cmd("Obsidian quick_switch")
			end,
			desc = "Find [O]bsidian notes",
		},
	},
	opts = {
		legacy_commands = false,
		cache = { enabled = true },
		picker = { name = "telescope.nvim" },
		workspaces = workspaces,
		ui = { enable = false },
		callbacks = { enter_note = note_keymaps },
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
		templates = { folder = "templates" },
		daily_notes = {
			folder = "daily/",
			date_format = "YYYY-MM-DD",
			template = "Daily template.md",
			default_tags = {}, -- Use only the tags from the template.
		},
	},
}
