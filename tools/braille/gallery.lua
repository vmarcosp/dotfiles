local api = vim.api
local works = {
	{ "maos", "A criação de Adão · As mãos", "Michelangelo" },
	{ "venus", "O nascimento de Vênus", "Botticelli" },
	{ "estudo", "La Scapigliata", "Leonardo da Vinci" },
	{ "lebre", "A lebre", "Albrecht Dürer" },
	{ "adao", "A criação de Adão · Retrato", "Michelangelo" },
	{ "vitruvio", "Homem vitruviano", "Leonardo da Vinci" },
	{ "mona", "Mona Lisa", "Leonardo da Vinci" },
}
local inks = { "Special", "Normal", "Title", "Comment" }
local sizes = { "P", "M", "G" }
local styles = { "Sombra", "Traço" }
local index, size, style, ink = 1, 2, 1, 1
local clean, selected = false, {}
local buf = api.nvim_get_current_buf()
vim.bo[buf].buftype = "nofile"
vim.bo[buf].bufhidden = "wipe"
vim.bo[buf].swapfile = false
vim.bo[buf].undolevels = -1
vim.o.laststatus = 0
vim.o.showmode = false
vim.o.ruler = false
vim.o.showcmd = false
vim.o.wrap = false
vim.o.fillchars = "eob: "
vim.o.guicursor = "a:hor1"
vim.o.shortmess = vim.o.shortmess .. "I"
local ns = api.nvim_create_namespace("braille-preview")

for _, work in ipairs(works) do
	local file = vim.env.BRAILLE_GALLERY .. "/" .. work[1] .. ".txt"
	work.frames = vim.split(table.concat(vim.fn.readfile(file), "\n"), "\n\n", { plain = true })
	assert(#work.frames == 6, file)
end

local function draw()
	local width, height = api.nvim_win_get_width(0), api.nvim_win_get_height(0)
	local work, lines, actual = works[index], {}, size
	local space = clean and 0 or 6
	repeat
		lines = vim.split(work.frames[(actual - 1) * 2 + style], "\n", { plain = true })
		if actual == 1 or (#lines + space <= height and vim.fn.strdisplaywidth(lines[1]) <= width) then
			break
		end
		actual = actual - 1
	until false
	selected = lines
	local page = {}
	for i = 1, height do page[i] = "" end
	local highlights = {}
	local function center(row, text, color)
		if row < 1 or row > height then return end
		local left = math.floor((width - vim.fn.strdisplaywidth(text)) / 2)
		page[row] = string.rep(" ", math.max(0, left)) .. text
		highlights[row] = color
	end
	if height < #lines + space or width < vim.fn.strdisplaywidth(lines[1]) then
		center(math.ceil(height / 2), "Amplie a janela · q sair", "Title")
	else
		local top = math.floor((height - #lines) / 2)
		for row, line in ipairs(lines) do center(top + row, line, inks[ink]) end
		if not clean then
			center(1, ("%02d / %02d   ·   %s"):format(index, #works, work[2]), "Title")
			center(2, work[3], "Comment")
			local label = sizes[actual] .. (actual < size and " (auto)" or "")
			center(height - 2, ("%s   ·   %s   ·   %d × %d"):format(styles[style], label,
				vim.fn.strdisplaywidth(lines[1]), #lines), "Special")
			center(height - 1, "← → obra   +/- tamanho   s estilo", "Normal")
			center(height, "c cor   espaço limpar   y copiar   q sair", "Comment")
		end
	end
	vim.bo[buf].modifiable = true
	api.nvim_buf_clear_namespace(buf, ns, 0, -1)
	api.nvim_buf_set_lines(buf, 0, -1, false, page)
	for row, color in pairs(highlights) do
		api.nvim_buf_set_extmark(buf, ns, row - 1, 0, { end_col = #page[row], hl_group = color })
	end
	vim.bo[buf].modifiable = false
	api.nvim_win_set_cursor(0, { 1, 0 })
end

local function bind(keys, action)
	for _, key in ipairs(keys) do
		vim.keymap.set("n", key, function()
			action()
			draw()
		end, { buffer = buf, silent = true, nowait = true })
	end
end
bind({ "<Right>", "l", "j" }, function() index = index % #works + 1 end)
bind({ "<Left>", "h", "k" }, function() index = (index - 2) % #works + 1 end)
bind({ "+", "=" }, function() size = math.min(3, size + 1) end)
bind({ "-" }, function() size = math.max(1, size - 1) end)
bind({ "s" }, function() style = 3 - style end)
bind({ "c" }, function() ink = ink % #inks + 1 end)
bind({ "<Space>" }, function() clean = not clean end)
for i = 1, #works do bind({ tostring(i) }, function() index = i end) end
vim.keymap.set("n", "y", function()
	if vim.fn.has("clipboard") == 1 then
		vim.fn.setreg("+", selected, "V")
		print("Arte copiada")
	else
		print("Área de transferência indisponível")
	end
end, { buffer = buf })
vim.keymap.set("n", "q", "<Cmd>qa!<CR>", { buffer = buf })
api.nvim_create_autocmd("VimResized", { callback = draw })
draw()
