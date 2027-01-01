-- From the repository root: nvim -u NONE -i NONE --headless -l nvim/.config/nvim/tests/codediff.lua
local config = vim.fn.fnamemodify(arg[0], ":p:h:h")
local lazy = vim.fn.stdpath("data") .. "/lazy/"
vim.opt.runtimepath = { config, lazy .. "codediff.nvim", lazy .. "nui.nvim", vim.env.VIMRUNTIME }
vim.cmd("filetype on")
vim.cmd("runtime plugin/codediff.lua")
local spec = require("plugins.codediff")
spec.config(spec, spec.opts)

local before, after = vim.fn.tempname() .. ".md", vim.fn.tempname() .. ".md"
vim.fn.writefile({ "Before" }, before)
vim.fn.writefile({ ("Long paragraph "):rep(30) }, after)
local rendered
vim.api.nvim_create_autocmd("User", {
	pattern = "CodeDiffRender",
	callback = function(event)
		rendered = event.data.layout
	end,
})

local function check(command, layout)
	rendered = nil
	vim.cmd(command)
	assert(
		vim.wait(3000, function()
			return rendered == layout
		end),
		"did not render " .. layout
	)
	local win = require("codediff").get_session().modified.winid
	assert(vim.wo[win].wrap == (layout == "inline"), "wrong wrapping in " .. layout)
end

-- The same file should keep its local override outside the diff tab.
vim.cmd("set wrap")
vim.cmd.edit(after)
vim.cmd("setlocal nowrap")
check("CodeDiff file " .. before .. " " .. after, "inline")
check("normal t", "side-by-side")
check("normal t", "inline")
vim.cmd.tabprevious()
assert(not vim.wo.wrap and vim.go.wrap, "diff changed the original window")
vim.cmd.tabnext()
assert(vim.wo.wrap, "returning to the inline diff disabled wrap")
vim.cmd.tabclose()
assert(not vim.wo.wrap and vim.go.wrap, "closing the diff changed the original window")
print("CodeDiff wrapping checks passed")
