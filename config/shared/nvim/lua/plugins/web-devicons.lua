return {
	"nvim-tree/nvim-web-devicons",
	lazy = true,
	config = function()
		require("nvim-web-devicons").setup({
			override = {
				css = {
					icon = "",
					color = "#FFBE89",
					name = "Css",
				},
			},
		})
	end,
}
