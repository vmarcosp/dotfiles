require("config.options")
require("config.transparency")
require("config.keymaps")

if not require("config.lazy") then
	require("config.fallback")
end

if vim.fn.argc() == 0 then
	require("config.dashboard")
end
