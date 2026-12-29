return {
	"xeluxee/competitest.nvim",
	dependencies = "MunifTanjim/nui.nvim",
	config = function()
		require("competitest").setup()
		vim.keymap.set("n", "<leader>mm", "<cmd>CompetiTest run<CR>", { desc = "Competitest: Run" })
	end,
}
