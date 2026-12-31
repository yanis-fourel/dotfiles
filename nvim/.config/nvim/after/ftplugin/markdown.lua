vim.keymap.set("n", "<leader><enter>", function()
	-- Pipetable locks the buffer while navigating cells.
	if vim.bo.modifiable then
		require("obsidian.actions").toggle_checkbox()
	end
end, { buffer = true, desc = "Toggle Markdown Checkbox" })

-- Pipetable temporarily replaces these mappings while navigating a table.
local function insert_column(side)
	if not vim.bo.modifiable then
		return
	end

	local buf = vim.api.nvim_get_current_buf()
	local state = require("pipetable.state").get(buf)
	local manager = require("pipetable.manager")
	-- After q or Esc the cursor can still be on an existing table.
	state.internal_move = false
	manager.on_cursor(buf)
	if state.mode == "table-navigate" then
		return require("pipetable.ops").insert_col(buf, side)
	end

	-- Reuse an empty line and keep the table separate from adjacent blocks.
	local row = vim.fn.line(".")
	local start = vim.fn.getline(row):find("%S") and row or row - 1
	local header = start + 1
	local lines = { "|     |", "| --- |", "|     |" }
	if vim.fn.getline(start):find("%S") then
		table.insert(lines, 1, "")
		header = header + 1
	end
	if vim.fn.getline(row + 1):find("%S") then
		table.insert(lines, "")
	end
	vim.api.nvim_buf_set_lines(buf, start, row, false, lines)
	vim.api.nvim_win_set_cursor(0, { header, 0 })
	state.dirty = true
	manager.on_cursor(buf)
end

for key, side in pairs({ ["<leader>tic"] = "right", ["<leader>tiC"] = "left" }) do
	vim.keymap.set("n", key, function()
		insert_column(side)
	end, { buffer = true, desc = "Insert table or column " .. side })
end

if not vim.b.obsidian_keys_set then
	vim.keymap.set("n", "gf", function()
		if require("obsidian.api").cursor_link() then
			require("obsidian.actions").follow_link()
		else
			vim.cmd.normal({ vim.v.count1 .. "gf", bang = true })
		end
	end, { buffer = true, desc = "Follow Markdown link" })
end

local images = require("markdown_images")
local map = function(lhs, action, desc)
	vim.keymap.set("n", lhs, action, { buffer = true, desc = desc .. " inline Markdown images" })
end

map("[oi", images.enable, "Enable")
map("]oi", images.disable, "Disable")
map("yoi", images.toggle, "Toggle")
vim.api.nvim_buf_create_user_command(0, "MdImages", images.toggle, { desc = "Toggle inline Markdown images" })

vim.b.undo_ftplugin = (vim.b.undo_ftplugin or "")
	.. [[

call v:lua.require'markdown_images'.disable()
silent! delcommand -buffer MdImages
silent! nunmap <buffer> gf
silent! nunmap <buffer> <leader>c
silent! nunmap <buffer> <leader>tic
silent! nunmap <buffer> <leader>tiC
silent! nunmap <buffer> [oi
silent! nunmap <buffer> ]oi
silent! nunmap <buffer> yoi
]]
