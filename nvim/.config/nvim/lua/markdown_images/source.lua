-- Only local raster files. Never download a URL or interpret the document as a shell command.
local M = {}
local formats = { png = "png", jpg = "jpeg", jpeg = "jpeg", webp = "webp" }

local function format_of(src)
	return formats[src:lower():match("%.(%w+)$")]
end

local function filename(src, wiki)
	if wiki then
		src = src:match("^[^|]+") or ""
	else
		src = (src:match("^<(.*)>$") or src):gsub("\\([%p])", "%1")
	end
	src = vim.uri.decode(src)
	if src:match("^%a[%w+.-]*:") or src:match("^//") or src:find("%c") then
		return
	end
	if format_of(src) then
		return src
	end
end

-- Only direct markdown_inline injections are prose. A fenced Markdown example
-- can have its own nested markdown_inline trees, which must not be rendered.
function M.links(buf)
	local query = vim.treesitter.query.parse(
		"markdown_inline",
		[[
		(image (link_destination) @url)
		(image (image_description (shortcut_link (link_text) @wiki)))
	]]
	)
	local parser = assert(vim.treesitter.get_parser(buf, "markdown"))
	parser:parse(true)
	local links = {}
	local inline = parser:children().markdown_inline
	for _, tree in pairs(inline and inline:trees() or {}) do
		for id, node in query:iter_captures(tree:root(), buf) do
			local row = node:range()
			local src = vim.treesitter.get_node_text(node, buf)
			links[row] = links[row] or filename(src, query.captures[id] == "wiki")
		end
	end
	return links
end

local function resolve(buf, src)
	if vim.startswith(src, "/") then
		return src
	end
	local name = vim.api.nvim_buf_get_name(buf)
	local path = vim.fs.joinpath(name == "" and vim.fn.getcwd() or vim.fs.dirname(name), src)
	if vim.uv.fs_stat(path) then
		return path
	end

	-- Obsidian also writes vault-relative links and bare attachment names.
	local vault = vim.fs.root(buf, ".obsidian")
	if vault then
		path = vim.fs.joinpath(vault, src)
		if vim.uv.fs_stat(path) then
			return path
		end
		if not src:find("/", 1, true) then
			-- Try the default attachment directory before searching the vault.
			path = vim.fs.joinpath(vault, "attachments", src)
			if vim.uv.fs_stat(path) then
				return path
			end
			return vim.fs.find(src, { path = vault, type = "file" })[1]
		end
	end
end

-- vim.ui.img accepts PNG bytes. Have ImageMagick return the thumbnail size
-- followed by the PNG in one process, without temporary files or a shell.
function M.thumbnail(buf, src, done)
	local path = resolve(buf, src)
	local stat = path and vim.uv.fs_stat(path)
	if not stat or stat.type ~= "file" or stat.size > 25 * 1024 * 1024 then
		return
	end
	local format = format_of(src)
	return vim.system(
		{
			"magick",
			"-limit",
			"thread",
			"1",
			"-limit",
			"area",
			"64MP",
			"-limit",
			"disk",
			"0",
			format .. ":" .. path .. "[0]",
			"-auto-orient",
			"-thumbnail",
			"720x300>",
			"-strip",
			"-format",
			"%w %h\\n",
			"-write",
			"info:-",
			"PNG32:-",
		},
		{ timeout = 5000 },
		vim.schedule_wrap(function(result)
			local data = result.code == 0 and result.stdout or ""
			local width, height, start = data:match("^(%d+) (%d+)\n()")
			if start then
				done({ width = tonumber(width), height = tonumber(height), png = data:sub(start) })
			else
				done(nil)
			end
		end)
	)
end

return M
