local silent = { noremap = true, silent = true }
local keymap = vim.keymap.set

-- navigate between buffers
keymap("n", "<C-h>", "<C-w><C-h>")
keymap("n", "<C-l>", "<C-w><C-l>")
keymap("n", "<C-j>", "<C-w><C-j>")
keymap("n", "<C-k>", "<C-w><C-k>")

-- jump from 5 to 5 lines
keymap("n", "<s-k>", "5kzz")
keymap("n", "<s-j>", "5jzz")
keymap("n", "<s-j>", "5jzz")

keymap("v", "<s-j>", ":m '>+1<CR>gv=gv")
keymap("v", "<s-k>", ":m '<-2<CR>gv=gv")

-- save with ctrl s
keymap("n", "<C-s>", ":w<CR>", silent)
keymap("i", "<C-s>", "<Esc>:w<CR>", silent)
keymap("v", "<C-s>", "<Esc>:w<CR>", silent)

keymap("n", "<leader>cl", "<cmd>nohl<cr>")

-- comment using ctrl /
vim.cmd([[ nmap <C-/> gcc ]])
vim.cmd([[ nmap <C-_> gcc ]])
vim.cmd([[ vmap <C-/> gc ]])
vim.cmd([[ vmap <C-_> gc ]])

local term_win

local function float_term(cmd)
	if term_win and vim.api.nvim_win_is_valid(term_win) then
		vim.api.nvim_win_close(term_win, true)
		term_win = nil
		return
	end

	local buf = vim.api.nvim_create_buf(false, true)
	local width = math.floor(vim.o.columns * 0.9)
	local height = math.floor(vim.o.lines * 0.7)
	term_win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		row = math.floor((vim.o.lines - height) / 2),
		col = math.floor((vim.o.columns - width) / 2),
		style = "minimal",
		border = "rounded",
	})
	vim.fn.jobstart(cmd or vim.o.shell, { term = true })
	vim.cmd.startinsert()
	vim.keymap.set("n", "q", function()
		if term_win and vim.api.nvim_win_is_valid(term_win) then
			vim.api.nvim_win_close(term_win, true)
		end
		term_win = nil
	end, { buffer = buf, silent = true })
	vim.api.nvim_create_autocmd("TermClose", {
		buffer = buf,
		callback = function()
			term_win = nil
			if vim.api.nvim_buf_is_valid(buf) then
				vim.api.nvim_buf_delete(buf, { force = true })
			end
		end,
	})
end

keymap("n", "<leader>gt", function()
	float_term("lazygit")
end, silent)

keymap("n", "<leader>t", function()
	float_term()
end, silent)
