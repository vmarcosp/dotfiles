local platform = require("config.platform")
local revision = vim.fn.readfile(vim.fn.stdpath("config") .. "/yugen-revision")[1]
local dir = vim.fn.expand("~/.local/share/dotfiles/yugen-") .. revision

-- The installer shares one revision with the terminal and desktop ports.
local spec = {
	"bettervim/yugen.nvim",
	name = "yugen.nvim",
	commit = revision,
	dir = vim.fn.isdirectory(dir) == 1 and dir or nil,
	lazy = true,
	priority = 1000,
}

if not platform.is_omarchy() then
	spec.lazy = platform.macos_theme() == "everforest-light"
	spec.config = function()
		vim.cmd.colorscheme(platform.macos_theme())
	end
end

return spec
