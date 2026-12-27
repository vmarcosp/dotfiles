return {
	"lewis6991/gitsigns.nvim",
	event = { "BufReadPre", "BufNewFile" },
	config = true,
	opts = {
		current_line_blame = false,
		on_attach = function(buf)
			vim.keymap.set("n", "<leader>gb", "<Cmd>Gitsigns toggle_current_line_blame<CR>", { buffer = buf, desc = "Toggle Git blame" })
		end,
	},
}
