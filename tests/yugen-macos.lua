-- Run in a fresh Neovim process with an isolated XDG_STATE_HOME.
assert(vim.env.TEST_APPEARANCE == "Light" and vim.env.XDG_STATE_HOME, "Run tests/yugen-nvim.sh")
local platform = require("config.platform")
local file = platform.macos_theme_file()
local function expect(name, background)
	assert(vim.wait(2000, function()
		return vim.g.colors_name == name and vim.o.background == background
	end), ("expected %s, got %s (%s)"):format(name, vim.g.colors_name, vim.o.background))
	assert(vim.v.errmsg == "", vim.v.errmsg)
end

local function select_theme(name, expected, background)
	vim.fn.writefile({ name }, file .. ".new")
	assert(vim.fn.rename(file .. ".new", file) == 0)
	expect(expected, background)
end

local function test()
	expect("yugen-light", "light")
	vim.env.TEST_APPEARANCE = "Dark"
	vim.cmd("doautocmd FocusGained")
	expect("yugen-dark", "dark")
	select_theme("everforest-light", "everforest", "light")
	select_theme("yugen-light", "yugen-light", "light")
	select_theme("yugen", "yugen-dark", "dark")
	select_theme("yugen-dark", "yugen-dark", "dark")
	vim.env.TEST_APPEARANCE = "Light"
	vim.cmd("doautocmd FocusGained")
	expect("yugen-dark", "dark")
	select_theme("yugen", "yugen-light", "light")
end

local ok, err = pcall(test)
if not ok then
	print(err)
	vim.cmd.cquit()
end
print("Yugen macOS OK")
