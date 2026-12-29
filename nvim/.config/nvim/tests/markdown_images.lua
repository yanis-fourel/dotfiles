-- From the repository root: nvim -u NONE -i NONE --headless -l nvim/.config/nvim/tests/markdown_images.lua
local api = vim.api
local config = vim.fn.fnamemodify(arg[0], ":p:h:h")
vim.opt.runtimepath = { config, vim.env.VIMRUNTIME, config .. "/after" }
vim.cmd("filetype plugin on")

local dir = vim.fn.tempname()
vim.fn.mkdir(dir .. "/.obsidian", "p")
vim.fn.mkdir(dir .. "/attachments")
for _, file in ipairs({ "a photo.png", "attachments/note.jpg", "diagram.webp" }) do
	local result = vim.system({ "magick", "-size", "64x36", "xc:blue", dir .. "/" .. file }):wait()
	assert(result.code == 0, result.stderr)
end
local doc = {
	"![photo](a%20photo.png)",
	"",
	"![[note.jpg|120]]",
	"",
	"![remote](https://example.invalid/remote.png)",
	"",
	"`![](diagram.webp)`",
	"",
	"```markdown",
	"![](diagram.webp)",
	"```",
}
vim.fn.writefile(doc, dir .. "/example.md")
vim.cmd.edit(dir .. "/example.md")
vim.cmd.redraw()
local ns = api.nvim_get_namespaces()["markdown-images"]
local function rows()
	local result = {}
	for _, mark in ipairs(api.nvim_buf_get_extmarks(0, ns, 0, -1, { details = true })) do
		assert(#mark[4].virt_lines > 0)
		table.insert(result, mark[2] + 1)
	end
	return result
end

local function expect(expected)
	local ok = vim.wait(2500, function()
		return vim.deep_equal(rows(), expected)
	end)
	assert(ok, "wanted " .. vim.inspect(expected) .. ", got " .. vim.inspect(rows()))
end

-- No terminal in headless mode. Supply only its capability response;
-- exercise the real mappings, parsers, conversion and virtual rows.
local function confirm_graphics()
	api.nvim_exec_autocmds("TermResponse", { data = { sequence = ("\27_Gi=%d;OK"):format(vim.fn.getpid()) } })
end

expect({})
vim.cmd("normal [oi")
confirm_graphics()
expect({ 1, 3 })
vim.cmd("normal [oi")
assert(vim.deep_equal(api.nvim_buf_get_lines(0, 0, -1, false), doc) and not vim.bo.modified)

local function replace(first, last, lines)
	api.nvim_buf_set_lines(0, first, last, false, lines)
	api.nvim_exec_autocmds("TextChanged", { buffer = 0 })
end
replace(0, 1, { "![replaced](<a photo.png>)" })
expect({ 1, 3 })
replace(0, 1, { "new paragraph", "", "![](diagram.webp)" })
expect({ 3, 5 })
replace(2, 3, { "![](missing.png)" })
expect({ 5 })

vim.cmd("normal ]oi")
vim.cmd("normal ]oi")
assert(#rows() == 0)
vim.cmd("normal yoi")
confirm_graphics()
expect({ 5 })
vim.cmd("MdImages")
assert(#rows() == 0)
vim.cmd("MdImages")
confirm_graphics()
vim.bo.filetype = "text"
assert(vim.fn.exists(":MdImages") == 0)
for _, key in ipairs({ "[oi", "]oi", "yoi" }) do
	assert(vim.tbl_isempty(vim.fn.maparg(key, "n", false, true)))
end
vim.wait(200)
assert(#rows() == 0)
print("Markdown image checks passed")
