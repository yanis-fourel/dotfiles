-- Extmarks reserve space in the document; vim.ui.img uses absolute screen cells.
local api = vim.api
local ns = api.nvim_create_namespace("markdown-images")
-- Neovim reports the screen size in cells, not pixels.
local cell_width, cell_height = 8, 18
local M = {}

function M.clear(state)
	for _, id in ipairs(state.ids) do
		vim.ui.img.del(id)
	end
	state.ids, state.placements = {}, {}
end

function M.detach(state)
	M.clear(state)
	if api.nvim_buf_is_loaded(state.buf) then
		api.nvim_buf_clear_namespace(state.buf, ns, 0, -1)
	end
end

function M.windows(buf, links)
	local views, floats, wanted = {}, {}, {}
	for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
		local config = api.nvim_win_get_config(win)
		if config.relative ~= "" and not config.hide then
			local float = vim.fn.getwininfo(win)[1]
			float.margin = config.border and config.border ~= "none" and 2 or 0
			table.insert(floats, float)
		elseif config.relative == "" and api.nvim_win_get_buf(win) == buf then
			local view = vim.fn.getwininfo(win)[1]
			view.links = {}
			api.nvim_win_call(win, function()
				for row, src in pairs(links) do
					if row >= view.topline - 1 and row < view.botline and vim.fn.foldclosed(row + 1) == -1 then
						view.links[row] = src
						wanted[src] = true
					end
				end
			end)
			table.insert(views, view)
		end
	end
	return views, floats, wanted
end

local function layout(state, views)
	-- All views of a buffer share its virtual lines. Fit the narrowest split.
	local width, height = 70, 14
	for _, view in ipairs(views) do
		width = math.min(width, view.width - view.textoff)
		height = math.min(height, math.floor(view.height / 2))
	end
	local sizes = {}
	for row, src in pairs(state.links) do
		local file = state.files[src]
		if file and width > 0 and height > 0 then
			local cols, rows = file.width / cell_width, file.height / cell_height
			local scale = math.min(1, width / cols, height / rows)
			sizes[row] = {
				width = math.max(1, math.floor(cols * scale + 0.5)),
				height = math.max(1, math.floor(rows * scale + 0.5)),
			}
		end
	end
	return sizes
end

local function reserve_rows(state, sizes)
	local heights = {}
	for row, size in pairs(sizes) do
		heights[row] = size.height
	end
	-- Edits can move extmarks even when the links are unchanged (for
	-- example, replacing an entire line). Compare with the actual anchors.
	local marks = api.nvim_buf_get_extmarks(state.buf, ns, 0, -1, { details = true })
	local current = {}
	for _, mark in ipairs(marks) do
		current[mark[2]] = #mark[4].virt_lines
	end
	if #marks ~= vim.tbl_count(heights) or not vim.deep_equal(current, heights) then
		M.clear(state)
		api.nvim_buf_clear_namespace(state.buf, ns, 0, -1)
		for row, count in pairs(heights) do
			local lines = {}
			for _ = 1, count do
				table.insert(lines, { { " " } })
			end
			api.nvim_buf_set_extmark(state.buf, ns, row, 0, { virt_lines = lines })
		end
		-- Flush the new rows before drawing; a later redraw can erase images in Zellij.
		vim.cmd.redraw()
	end
end

local function placement(view, row, size, floats)
	local win = view.winid
	local pos = vim.fn.screenpos(win, row + 1, 1)
	if not pos.row or pos.row == 0 then
		return
	end
	local line = api.nvim_win_text_height(win, { start_row = row, end_row = row })
	local top = pos.row + line.all - line.fill
	local left = view.wincol + view.textoff
	local bottom, right = top + size.height, left + size.width
	-- vim.ui.img doesn't clip to window boundaries or floats.
	if bottom > view.winrow + view.winbar + view.height or right > view.wincol + view.width then
		return
	end
	for _, float in ipairs(floats) do
		if
			top < float.winrow + float.height + float.margin
			and bottom > float.winrow
			and left < float.wincol + float.width + float.margin
			and right > float.wincol
		then
			return
		end
	end
	return { row = top, col = left, width = size.width, height = size.height }
end

function M.draw(state, views, floats)
	if #views == 0 then
		return M.clear(state)
	end
	local sizes = layout(state, views)
	reserve_rows(state, sizes)
	local placements = {}
	for _, view in ipairs(views) do
		for row, src in pairs(view.links) do
			local file = state.files[src]
			if file and file.png and sizes[row] then
				local pos = placement(view, row, sizes[row], floats)
				if pos then
					placements[view.winid .. ":" .. row] = { pos = pos, png = file.png }
				end
			end
		end
	end
	if vim.deep_equal(placements, state.placements) then
		return
	end
	-- Moving a placement in place can leave a copy behind in Zellij.
	M.clear(state)
	for _, item in pairs(placements) do
		table.insert(state.ids, vim.ui.img.set(item.png, item.pos))
	end
	state.placements = placements
end

return M
