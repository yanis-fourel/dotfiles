return {
	"rhysd/clever-f.vim",
	init = function()
		vim.g.clever_f_use_migemo = 1
		vim.g.clever_f_smart_case = 1
		vim.g.clever_f_chars_match_any_signs = ";"
		vim.g.clever_f_mark_char = 0
		vim.g.clever_f_mark_cursor = 0
		vim.g.clever_f_mark_direct = 1
		vim.g.clever_f_mark_direct_color = "CleverFHint"

		local function set_highlights()
			vim.api.nvim_set_hl(0, "CleverFHint", { fg = "#5fffff", underline = true })
		end
		set_highlights()
		vim.api.nvim_create_autocmd("ColorScheme", { callback = set_highlights })
	end,
}
