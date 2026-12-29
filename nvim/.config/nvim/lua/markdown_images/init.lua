-- Markdown images are opt-in per buffer. No renderer plugin is required.
local api = vim.api
local display = require("markdown_images.display")
local source = require("markdown_images.source")
local sessions = {}
local M = {}

local function stop(state)
	sessions[state.buf] = nil
	api.nvim_del_augroup_by_id(state.group)
	if state.job and not state.job:is_closing() then
		state.job:kill(15)
	end
	display.detach(state)
end

local function load_images(state, wanted)
	-- Keep dimensions for scrolling but only retain pixels for the viewport.
	-- Convert one image at a time. A false entry is a missing or invalid file.
	for src, file in pairs(state.files) do
		if file and not wanted[src] then
			file.png = nil
		end
	end
	for src in pairs(wanted) do
		if state.job then
			break
		end
		local file = state.files[src]
		if file ~= false and not (file and file.png) then
			state.job = source.thumbnail(state.buf, src, function(result)
				if sessions[state.buf] == state then
					state.job = nil
					state.files[src] = result or false
					state.refresh()
				end
			end)
			if not state.job then
				state.files[src] = false
			end
		end
	end
end

local function refresh(state)
	local tick = api.nvim_buf_get_changedtick(state.buf)
	if tick ~= state.tick then
		state.links = source.links(state.buf)
		state.tick = tick
		local files = {}
		for _, src in pairs(state.links) do
			files[src] = state.files[src]
		end
		state.files = files
	end

	local views, floats, wanted = display.windows(state.buf, state.links)
	load_images(state, wanted)
	display.draw(state, views, floats)
end

local function start(state)
	function state.refresh()
		if state.pending then
			return
		end
		state.pending = true
		vim.defer_fn(function()
			state.pending = false
			if sessions[state.buf] ~= state then
				return
			end
			local ok, err = pcall(refresh, state)
			if not ok then
				stop(state)
				vim.notify("Markdown images: " .. tostring(err), vim.log.levels.WARN)
			end
		end, 80)
	end
	-- CursorHold also catches folding/unfolding without a scroll or edit.
	api.nvim_create_autocmd({ "BufWinEnter", "TextChanged", "TextChangedI", "InsertLeave", "CursorHold" }, {
		group = state.group,
		buffer = state.buf,
		callback = state.refresh,
	})
	api.nvim_create_autocmd({ "WinScrolled", "WinNew", "WinClosed", "TabEnter", "VimResized", "BufEnter" }, {
		group = state.group,
		callback = state.refresh,
	})
	local function hide()
		display.clear(state)
	end
	api.nvim_create_autocmd("BufWinLeave", { group = state.group, buffer = state.buf, callback = hide })
	api.nvim_create_autocmd("TabLeave", { group = state.group, callback = hide })
	state.refresh()
end

function M.enable()
	local buf = api.nvim_get_current_buf()
	if sessions[buf] then
		return
	end
	local image = vim.ui.img
	if
		not image
		or type(image.set) ~= "function"
		or type(image.del) ~= "function"
		or vim.fn.executable("magick") == 0
	then
		return vim.notify("Markdown images need Neovim 0.13+ and ImageMagick (magick).", vim.log.levels.WARN)
	end
	local state = {
		buf = buf,
		group = api.nvim_create_augroup("MarkdownImages" .. buf, {}),
		files = {},
		placements = {},
		ids = {},
	}
	sessions[buf] = state
	api.nvim_create_autocmd({ "BufUnload", "BufWipeout" }, {
		group = state.group,
		buffer = buf,
		callback = function()
			stop(state)
		end,
	})

	-- Standard Kitty graphics capability query (no image displayed). Check the
	-- actual terminal path, including any multiplexer, rather than guessing from TERM.
	local id = vim.fn.getpid()
	api.nvim_create_autocmd("TermResponse", {
		group = state.group,
		callback = function(ev)
			if vim.startswith(ev.data.sequence, ("\27_Gi=%d;OK"):format(id)) then
				start(state)
				return true
			end
		end,
	})
	api.nvim_ui_send(("\27_Ga=q,i=%d,s=1,v=1,f=24;AAAA\27\\"):format(id))
	vim.defer_fn(function()
		if sessions[buf] == state and not state.refresh then
			stop(state)
			vim.notify("Markdown images: terminal did not confirm Kitty graphics support.", vim.log.levels.WARN)
		end
	end, 1000)
end

function M.disable()
	local state = sessions[api.nvim_get_current_buf()]
	if state then
		stop(state)
		vim.cmd.redraw({ bang = true })
	end
end

function M.toggle()
	if sessions[api.nvim_get_current_buf()] then
		M.disable()
	else
		M.enable()
	end
end

return M
