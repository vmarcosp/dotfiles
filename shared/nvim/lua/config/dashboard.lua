local api = vim.api
local group = api.nvim_create_augroup("hello-dashboard", { clear = true })
local namespace = api.nvim_create_namespace("hello-dashboard")
local greeting = "hey there!"
local saturn = {
	"                    ⢀⣀⣀⣀⣀⡀       ⠠     ⡀",
	"  ⢀⣰⣀   ⠈        ⡠⣶⣟⠻⢏⣻⣙⣺⡈⣏⠶⢄⣤⣄⣀⣀⣀⣐⣒⣂⣀⡒⡷⢆⣀",
	"   ⠘      ⢀    ⣠⣞⢭⣽⡿⣿⣞⡗⣊⡹⣉⡹⠌⠄⢑⣦⠬⠉⢉⣓⡒⠲⢦⣌⠙⢶⡌⢱⡄ ⠂",
	"            ⢀⠠⣰⡿⣷⣇⣯⣾⢗⡰⢋⠯⠌⠉ ⠂  ⠈⡏⠉⠒⣦⠹⣧ ⣿⠇⣸⢇⡸⠁",
	"        ⡀⢄⡢⣕⠮⢓⣷⢿⢿⠿ ⢣⣯⢷⢐⠞⠢⠛⡀⠜   ⢸ ⡠⢏⢜⣁⢼⣋⢔⠡⠊",
	"     ⡀⢴⠬⣊⠵⢊⠕⡪⠒⣷⢵⡾⢿⡈⠠⠕⣠⡉⡈⢀⠠   ⢀⠠⡘⡍⣊⢷⡪⢕⠮⠊⠁",
	" ⠐ ⣠⢊⡴⢁⣾⠃⣰⠃⣾  ⢫⠕⢂⠠⢁⠂⠭⠄⠈⢀⡠⢤⡀⠦⣹⠶⣕⡪⡙⠎⠑⠈       ⠠⡦",
	"  ⢰⡗⢸⣇⠙⢿⣄⡘⠳⠬⠍⠒⣚⡒⠛⠛⠷⠶⣀⣙⠳⢬⡑⠺⣍⠳⠈⠃⡼⠁",
	"   ⠑⠦⣝⣟⠪⠬⠯⠭⠽⡾⠶⡦⢼⣭⢉⡙⠶ ⠙⠋⠉⠁  ⢀⡠⠊      ⡀    ⠄",
	"⠐   ⠈⠋   ⠈⠉⠁⠂     ⠉⠒⠢⠤⠤⠤⠤⠔⠒⠉       ⠒⡗⠂",
	"                 ⠐         ⠠          ⠠",
}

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
		local art_width = 0
		for _, line in ipairs(saturn) do
			art_width = math.max(art_width, vim.fn.strdisplaywidth(line))
		end

		local mark
		local function draw()
			local width = api.nvim_win_get_width(win)
			local height = api.nvim_win_get_height(win)
			local show_art = width >= art_width + 2 and height >= #saturn + 4
			local block_height = show_art and #saturn + 2 or 1
			local top = math.max(0, math.floor((height - block_height) / 2) - 1)
			local lines = {}
			for _ = 1, top do
				lines[#lines + 1] = { { "" } }
			end
			if show_art then
				local indent = string.rep(" ", math.floor((width - art_width) / 2))
				for _, line in ipairs(saturn) do
					lines[#lines + 1] = { { indent .. line, "Special" } }
				end
				lines[#lines + 1] = { { "" } }
			end
			local col = math.max(0, math.floor((width - #greeting) / 2))
			lines[#lines + 1] = { { string.rep(" ", col) .. greeting, "Title" } }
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
