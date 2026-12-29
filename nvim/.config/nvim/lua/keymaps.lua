-- TODO: That plugin to automatically toggle
-- Set highlight on search, but clear on pressing <Esc> in normal mode
vim.opt.hlsearch = true
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- Visual wrapping (window-local)
vim.keymap.set("n", "[ow", "<cmd>setlocal wrap<CR>", { desc = "Enable visual wrap" })
vim.keymap.set("n", "]ow", "<cmd>setlocal nowrap<CR>", { desc = "Disable visual wrap" })
vim.keymap.set("n", "yow", "<cmd>setlocal wrap!<CR>", { desc = "Toggle visual wrap" })

-- Hard wrapping at 80 columns (buffer-local)
vim.keymap.set("n", "[o8", "<cmd>setlocal tw=80 fo+=t<CR>", { desc = "Enable hard wrap at 80 columns" })
vim.keymap.set("n", "]o8", "<cmd>setlocal tw=0<CR>", { desc = "Disable hard wrap" })
vim.keymap.set("n", "yo8", function()
	local enabled = vim.bo.textwidth == 80 and vim.bo.formatoptions:find("t")
	vim.cmd(enabled and "setlocal tw=0" or "setlocal tw=80 fo+=t")
	print("Hard wrap: " .. (enabled and "off" or "80 columns"))
end, { desc = "Toggle hard wrap at 80 columns" })

-- Diagnostic keymaps
vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show diagnostic [E]rror messages" })
vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Open diagnostic [Q]uickfix list" })

vim.keymap.set("n", "<leader><leader>x", ":source %<CR>", { desc = "Sources current file" })
vim.keymap.set("n", "/", "/\\v")
vim.keymap.set("n", "^", "0^", { noremap = true })

vim.keymap.set("x", "<leader>p", '"_dP')

vim.keymap.set("n", "<leader>yq", "<cmd>%!yq<CR>")
vim.keymap.set("n", "<leader>jq", "<cmd>%!jq --tab<CR>")
vim.keymap.set("v", "<leader>jq", "<cmd>'<,'>!jq --tab<CR>")
vim.keymap.set("n", "<leader><leader>jq", "<cmd>%!jq --tab -c<CR>")
vim.keymap.set("v", "<leader><leader>jq", "<cmd>'<,'>!jq --tab -c<CR>")

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

local function move_line(delta)
	return function()
		local row, col = unpack(vim.api.nvim_win_get_cursor(0))
		local target = row + delta
		if target < 1 or target > vim.api.nvim_buf_line_count(0) then
			return
		end
		-- :move places the line after the given address.
		vim.cmd.move(delta < 0 and target - 1 or target)
		vim.api.nvim_win_set_cursor(0, { target, col })
	end
end
vim.keymap.set({ "n", "i" }, "<C-Up>", move_line(-1), { desc = "Move line up" })
vim.keymap.set({ "n", "i" }, "<C-Down>", move_line(1), { desc = "Move line down" })

-- Map j and k to gj/gk, but only when no count is given
-- However, for larger jumps like 6j add the current position to the jump list
local function vertical_move(motion)
	local BIG = 5

	return function()
		local count = vim.v.count or 1
		if count > BIG then
			vim.cmd("mark '")
		end
		if count == 0 then
			return "g" .. motion
		end
		return motion
	end
end
vim.keymap.set("n", "<Up>", vertical_move("k"), { remap = true, expr = true })
vim.keymap.set("n", "<Down>", vertical_move("j"), { remap = true, expr = true })
vim.keymap.set("n", "<Left>", "h", { remap = true })
vim.keymap.set("n", "<Right>", "l", { remap = true })

vim.keymap.set("n", "<M-S-m>", "<C-w><Left>", { desc = "Move focus to the left window" })
vim.keymap.set("n", "<M-S-n>", "<C-w><Down>", { desc = "Move focus to the right window" })
vim.keymap.set("n", "<M-S-e>", "<C-w><Up>", { desc = "Move focus to the lower window" })
vim.keymap.set("n", "<M-S-i>", "<C-w><Right>", { desc = "Move focus to the upper window" })

-- TODO luafy: vim.keymap.set('c','<expr>', '%% getcmdtype() == ':' ? expand('%:h').'/' : '%%'')
vim.cmd([[ cnoremap <expr> %% getcmdtype() == ':' ? expand('%:h').'/' : '%%' ]])

vim.keymap.set("n", "<leader>1", "1gt")
vim.keymap.set("n", "<leader>2", "2gt")
vim.keymap.set("n", "<leader>3", "3gt")
vim.keymap.set("n", "<leader>4", "4gt")
vim.keymap.set("n", "<leader>5", "5gt")
vim.keymap.set("n", "<leader>6", "6gt")
vim.keymap.set("n", "<leader>7", "7gt")
vim.keymap.set("n", "<leader>8", "8gt")
vim.keymap.set("n", "<leader>9", "9gt")

-- Rename all occurences of the word under cursor
vim.keymap.set("n", "<leader><leader>re", "yiw:%s///g<c-F>hhhhpla")

vim.keymap.set("i", "<C-z>", "<cmd>normal zz<CR>")

vim.api.nvim_create_user_command("UnicodeFix", [[%s/\\u\(\x\{4\}\)/\=nr2char('0x'.submatch(1),1)/g]], {})

vim.keymap.set("x", "*", function()
	local anchor = vim.fn.getpos("v")
	local cursor = vim.fn.getpos(".")
	local first = math.min(anchor[2], cursor[2])
	local last = math.max(anchor[2], cursor[2])
	local path = vim.fn.expand("%:.")
	local lines = vim.fn.getregion(anchor, cursor, {
		type = vim.fn.mode(),
		exclusive = vim.o.selection == "exclusive",
	})

	table.insert(lines, 1, ("%s:%d~%d\n```"):format(path, first, last))
	table.insert(lines, "```")
	vim.cmd([[normal! "zy]])
	vim.fn.setreg("+", table.concat(lines, "\n"), "v")
end, { desc = "Copy relative path, line range, and selection" })
