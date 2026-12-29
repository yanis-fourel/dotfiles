-- From the repository root: nvim -u NONE -i NONE --headless -l nvim/.config/nvim/tests/pipetable.lua
local api = vim.api
local config = vim.fn.fnamemodify(arg[0], ":p:h:h")
local lazy = vim.fn.stdpath("data") .. "/lazy/"
vim.opt.runtimepath =
	{ config, lazy .. "markdown-pipetable.nvim", lazy .. "obsidian.nvim", vim.env.VIMRUNTIME, config .. "/after" }
vim.g.mapleader = " "
vim.cmd("filetype plugin on")

local vault = vim.fn.tempname()
vim.fn.mkdir(vault .. "/.obsidian", "p")
local obsidian = require("plugins.obsidian")
obsidian.init()
obsidian.opts.workspaces = { { name = "test", path = vault } }
obsidian.opts.lsp = { enabled = false }
require("obsidian").setup(obsidian.opts)
vim.cmd("runtime plugin/obsidian.lua")

for _, spec in ipairs(require("plugins.render-markdown")) do
	if spec[1] == "dominic-righthere/markdown-pipetable.nvim" then
		spec.config(spec, spec.opts)
	end
end

local pipetable = require("pipetable")
local lines = {
	"- [ ] Above",
	"[[Example]]",
	"two",
	"",
	"| A | B | C |",
	"| --- | --- | --- |",
	"| 1 | a | b |",
	"| 2 | a | b |",
	"| 3 | a | b |",
	"| 4 | a | b |",
	"| 5 | a | b |",
	"",
	"Below",
}
vim.fn.writefile(lines, vault .. "/table.md")
vim.cmd.edit(vault .. "/table.md")
assert(vim.b.obsidian_buffer)
vim.wo.relativenumber = true
vim.cmd.redraw()

local function press(keys, line, status)
	api.nvim_feedkeys(vim.keycode(keys), "mx", false)
	api.nvim_exec_autocmds("CursorMoved", { buffer = 0 })
	assert(vim.fn.line(".") == line, keys .. ": landed on line " .. vim.fn.line("."))
	assert(pipetable.status() == status, keys .. ": unexpected status " .. pipetable.status())
	assert(vim.bo.modifiable == (status == ""), keys .. ": incorrect editability")
end

press("<Space>c", 1, "")
assert(api.nvim_get_current_line() == "- [x] Above")
press("<Space>c", 1, "")
assert(api.nvim_get_current_line() == lines[1])
press("<CR>", 2, "")
local gf = vim.fn.maparg("gf", "n", false, true).callback
assert(gf():find("follow_link"))
press("<CR>", 3, "") -- Enter no longer follows the link.
assert(gf() == "gf") -- Keep Neovim's file motion outside links.

press("11G", 11, "TBL NAV 6:1")
vim.v.errmsg = ""
press("<Space>c", 11, "TBL NAV 6:1")
assert(vim.v.errmsg == "", vim.v.errmsg)
-- Returning from the floating editor fires BufEnter in the note each time.
for _ = 1, 2 do
	press("<CR>", 1, "")
	assert(api.nvim_get_current_line() == "5")
	press("<CR>", 11, "TBL NAV 6:1")
end
press("3<Up>", 8, "TBL NAV 3:1")
press("2<Right>", 8, "TBL NAV 3:3")
press("3k", 5, "TBL NAV 1:3") -- header at its relative number
press("2<Down>", 7, "TBL NAV 2:3")
press("2j", 9, "TBL NAV 4:3")
press("3<Up>", 5, "TBL NAV 1:3") -- separator: continue upwards
press("<Down>", 7, "TBL NAV 2:3") -- single steps still skip the separator
press("4<Up>", 3, "")
assert(vim.fn.maparg("<CR>", "n") == "", "Enter should be unmapped outside tables")
press("5j", 8, "TBL NAV 3:1")
press("v", 8, "TBL VIS 3:1")
press("9j", 11, "TBL VIS 6:1") -- selections stay in the table
press("<Esc>", 11, "TBL NAV 6:1")
press("2<Down>", 13, "")
vim.cmd("2,3fold")
press("7G", 7, "TBL NAV 2:1")
press("5k", 1, "") -- a closed fold counts once
assert(vim.deep_equal(api.nvim_buf_get_lines(0, 0, -1, false), lines))
print("Pipetable and checkbox checks passed")
