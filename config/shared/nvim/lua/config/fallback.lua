-- Native navigation when the plugin manager is unavailable.
local map = vim.keymap.set
vim.opt.path:append("**")
map("n", "<C-n>", "<Cmd>Explore<CR>")
map("n", "<C-p>", ":find ")
map("n", "<C-o>", ":ls<CR>:buffer ")
-- Pass the search term as a single argument, outside the shell.
map("n", "<C-f>", function()
  local query = vim.fn.input("Search: ")
  if query == "" then return end
  if vim.fn.executable("rg") == 0 then
    vim.notify("Install ripgrep to search this project", vim.log.levels.WARN)
    return
  end
  vim.system({ "rg", "--vimgrep", "--smart-case", "--fixed-strings", "--", query, "." },
    { text = true }, vim.schedule_wrap(function(result)
      if result.code ~= 0 then
        vim.notify(result.code == 1 and "No matches" or result.stderr)
        return
      end
      vim.fn.setqflist({}, " ", {
        title = query, lines = vim.split(result.stdout, "\n", { trimempty = true }),
        efm = "%f:%l:%c:%m",
      })
      vim.cmd.copen()
    end))
end)
