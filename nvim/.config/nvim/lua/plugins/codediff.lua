local api = vim.api

-- CodeDiff sets nowrap on render and on entry. Only side-by-side panes need
-- that for alignment. Let the inline pane inherit the window's wrap default.
local function inline_wrap(event)
	local tab = event.data.tabpage
	local group = api.nvim_create_augroup("InlineDiffWrap" .. tab, { clear = true })
	if event.data.layout ~= "inline" then
		api.nvim_del_augroup_by_id(group)
		return
	end

	local codediff = require("codediff")
	local win = codediff.get_session(tab).modified.winid
	local function use_default()
		vim.cmd("setlocal wrap<")
	end
	api.nvim_win_call(win, use_default)

	-- Register after CodeDiff's own hooks. A layout toggle can reuse the
	-- same buffer and window before the next render.
	api.nvim_create_autocmd({ "WinEnter", "BufEnter", "BufWinEnter", "FileType" }, {
		group = group,
		buffer = api.nvim_win_get_buf(win),
		callback = function()
			if api.nvim_get_current_win() == win and codediff.get_session(tab).layout == "inline" then
				use_default()
			end
		end,
	})
end

return {
	"esmuellert/codediff.nvim",
	cmd = "CodeDiff",
	opts = {
		diff = { layout = "inline" },
		explorer = { view_mode = "tree" },
	},
	config = function(_, opts)
		require("codediff").setup(opts)
		api.nvim_create_autocmd("User", {
			pattern = { "CodeDiffRender", "CodeDiffClose" },
			callback = inline_wrap,
		})
	end,
}
