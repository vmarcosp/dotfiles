local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
local setup = vim.env.DOTFILES_NVIM_SETUP == "1"
if not setup and vim.env.DOTFILES_NVIM_MINIMAL == "1" then
	return false
end
if vim.fn.filereadable(lazypath .. "/lua/lazy/init.lua") == 0 then
	if not setup then
		return false
	end
	local repo = "https://github.com/folke/lazy.nvim.git"
	local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", repo, lazypath })
	if vim.v.shell_error ~= 0 then
		error(out)
	end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	spec = {
		{ import = "plugins" },
	},
	install = { missing = setup },
	checker = { enabled = false },
	change_detection = {
		enabled = false,
	},
})
return true
