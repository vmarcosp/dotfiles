local langs = {
	"bash",
	"diff",
	"html",
	"lua",
	"luadoc",
	"markdown",
	"markdown_inline",
	"query",
	"vim",
	"vimdoc",
	"javascript",
	"typescript",
}

return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = vim.env.DOTFILES_NVIM_SETUP ~= "1",
	event = { "BufReadPre", "BufNewFile" },
	config = function()
		if vim.env.DOTFILES_NVIM_SETUP == "1" then
			vim.g.dotfiles_parsers_ready = require("nvim-treesitter").install(langs):wait(300000)
		end

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
			callback = function(args)
				local filetype = vim.bo[args.buf].filetype
				local size = vim.api.nvim_buf_get_offset(args.buf, vim.api.nvim_buf_line_count(args.buf))
				if filetype == "" or vim.bo[args.buf].buftype ~= "" or size > 1024 * 1024 then
					return
				end
				local lang = vim.treesitter.language.get_lang(filetype) or filetype
				if not pcall(vim.treesitter.language.add, lang) then
					return
				end
				vim.treesitter.start(args.buf, lang)
				vim.wo.foldmethod = "expr"
				vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
				vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end,
		})
	end,
}
