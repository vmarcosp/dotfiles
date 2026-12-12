vim.g.mapleader = "\\"
vim.g.maplocalleader = "\\"
-- remove the ~ from empty lines
vim.opt.fillchars = { eob = " " }
vim.opt.number = true
vim.o.relativenumber = true

-- sync clipboard between nvim and OS
vim.schedule(function()
	vim.opt.clipboard = "unnamedplus"
end)

vim.g.nvim_tree_git_hl = 1
vim.o.compatible = false
vim.cmd("set t_Co=256")
vim.o.termguicolors = true
if not require("config.platform").is_omarchy() then
	vim.o.background = "dark"
end
vim.o.cursorline = true
vim.o.syntax = "on"
vim.o.wrap = true
vim.o.expandtab = true
vim.o.tabstop = 2
vim.o.softtabstop = 2
vim.o.shiftwidth = 2
vim.o.ignorecase = true
vim.o.encoding = "utf-8"
vim.o.mouse = "a"
vim.o.wildignore = "*/node_modules/*"
vim.o.backup = false
vim.o.writebackup = false
vim.o.updatetime = 300
vim.o.signcolumn = "yes"
vim.o.splitbelow = true
vim.o.splitright = true

vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
	callback = function()
		vim.highlight.on_yank()
	end,
})

vim.opt.foldlevel = 99
vim.o.laststatus = 3
vim.o.showmode = false

local modes = {
	n = "normal",
	i = "insert",
	v = "visual",
	V = "visual",
	["\22"] = "visual",
	s = "select",
	S = "select",
	["\19"] = "select",
	c = "command",
	R = "replace",
	t = "terminal",
}

function _G.lean_mode()
	return modes[vim.fn.mode()] or ""
end

vim.o.statusline = " %{v:lua.lean_mode()}%=%<%{expand('%:t')} "
