-- Run with the installed profile from the root of the checkout.
local function smoke()
	assert(vim.v.errmsg == "", vim.v.errmsg)
	for _, name in ipairs({ "telescope", "nvim-tree", "gitsigns", "nvim-treesitter" }) do
		assert(not package.loaded[name], name .. " loaded at startup")
	end
	local function keys(input)
		vim.api.nvim_feedkeys(vim.keycode(input), "mx", false)
	end
	keys("<C-n>")
	assert(vim.bo.filetype == "NvimTree", "file tree")
	vim.cmd.NvimTreeClose()
	vim.cmd.edit("config/shared/nvim/init.lua")
	assert(vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()], "Lua highlighting")
	assert(vim.wait(2000, function() return vim.b.gitsigns_head ~= nil end), "Git signs")
	assert(vim.fn.maparg("ys", "n") ~= "", "surround")
	for _, key in ipairs({ "<C-p>", "<C-f>", "<C-o>" }) do
		keys(key)
		assert(vim.bo.filetype == "TelescopePrompt", key)
		require("telescope.actions").close(vim.api.nvim_get_current_buf())
	end
	assert(vim.v.errmsg == "", vim.v.errmsg)
end

local ok, err = pcall(smoke)
if not ok then
	print(err)
	vim.cmd.cquit()
end
print("Neovim OK")
