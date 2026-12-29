vim.keymap.set("n", "<leader>c", function()
	-- Pipetable locks the buffer while navigating cells.
	if vim.bo.modifiable then
		require("obsidian.actions").toggle_checkbox()
	end
end, { buffer = true, desc = "Toggle Markdown [C]heckbox" })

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
silent! nunmap <buffer> <leader>c
silent! nunmap <buffer> [oi
silent! nunmap <buffer> ]oi
silent! nunmap <buffer> yoi
]]
