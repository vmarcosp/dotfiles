local api = vim.api
local group = api.nvim_create_augroup("hello-dashboard", { clear = true })
local namespace = api.nvim_create_namespace("hello-dashboard")
local shortcuts = "Ctrl-P  Files     Ctrl-F  Search     Ctrl-N  Explorer"
-- The gallery stores two styles per size, starting with the shaded version.
local function load_hands()
	local path = api.nvim_get_runtime_file("art/maos.txt", false)[1]
	if not path then
		return {}
	end
	local frames = vim.split(table.concat(vim.fn.readfile(path), "\n"), "\n\n", { plain = true })
	local sizes = {}
	for i = 5, 1, -2 do
		local lines = vim.split(frames[i], "\n", { plain = true })
		table.insert(sizes, { lines = lines, width = vim.fn.strdisplaywidth(lines[1]) })
	end
	return sizes
end

vim.opt.shortmess:append("I")

local read_stdin = false
api.nvim_create_autocmd("StdinReadPre", {
	group = group,
	once = true,
	callback = function()
		read_stdin = true
	end,
})

api.nvim_create_autocmd("VimEnter", {
	group = group,
	once = true,
	callback = function()
		local buf = api.nvim_get_current_buf()
		local win = api.nvim_get_current_win()
		if read_stdin or vim.fn.argc() > 0 or vim.v.this_session ~= "" or #api.nvim_list_wins() ~= 1 then
			return
		end
		if api.nvim_buf_get_name(buf) ~= ""
			or vim.bo.buftype ~= ""
			or vim.bo.filetype ~= ""
			or vim.bo.modified
			or api.nvim_buf_line_count(buf) ~= 1
			or api.nvim_get_current_line() ~= ""
		then
			return
		end

		local options = {
			number = false,
			relativenumber = false,
			cursorline = false,
			signcolumn = "no",
			statusline = "%#Normal#",
		}
		local saved = {}
		local window_options = vim.wo[win][0]
		for name, value in pairs(options) do
			saved[name] = window_options[name]
			window_options[name] = value
		end

		-- Decorate the real empty buffer so native editing and file commands still work.
		local sizes = load_hands()
		local mark
		local function draw()
			local width = api.nvim_win_get_width(win)
			local height = api.nvim_win_get_height(win)
			local art, art_width = {}, 0
			for _, size in ipairs(sizes) do
				if width >= size.width + 2 and height >= #size.lines + 5 then
					art, art_width = size.lines, size.width
					break
				end
			end
			local hint_width = vim.fn.strdisplaywidth(shortcuts)
			local show_hint = width >= hint_width and height >= #art + 4
			local block_height = #art + (show_hint and (#art > 0 and 2 or 1) or 0)
			local top = math.max(0, math.floor((height - block_height) / 2) - 1)
			local lines = {}
			for _ = 1, top do
				lines[#lines + 1] = { { "" } }
			end
			if #art > 0 then
				local indent = string.rep(" ", math.floor((width - art_width) / 2))
				for _, line in ipairs(art) do
					lines[#lines + 1] = { { indent .. line, "Special" } }
				end
			end
			if show_hint then
				if #art > 0 then
					lines[#lines + 1] = { { "" } }
				end
				local indent = string.rep(" ", math.floor((width - hint_width) / 2))
				lines[#lines + 1] = { { indent .. shortcuts, "Comment" } }
			end
			mark = api.nvim_buf_set_extmark(buf, namespace, 0, 0, {
				id = mark,
				virt_lines = lines,
			})
		end

		draw()
		api.nvim_create_autocmd("VimResized", { group = group, callback = draw })
		local function restore(target)
			for name, value in pairs(saved) do
				vim.wo[target][0][name] = value
			end
		end
		local function dismiss()
			api.nvim_clear_autocmds({ group = group })
			api.nvim_buf_del_extmark(buf, namespace, mark)
			restore(win)
		end
		api.nvim_create_autocmd({ "InsertEnter", "TextChanged", "BufLeave", "BufUnload" }, {
			group = group,
			buffer = buf,
			callback = dismiss,
		})
		api.nvim_create_autocmd("WinNew", {
			group = group,
			callback = function()
				if api.nvim_get_current_buf() == buf then
					restore(api.nvim_get_current_win())
				end
				dismiss()
			end,
		})
	end,
})
