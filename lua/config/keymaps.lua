-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Jump between the editor and the AI panel, also from terminal mode (Ctrl-h/l does not always reach the terminal).
for key, dir in pairs({ ["<A-h>"] = "h", ["<A-l>"] = "l" }) do
  vim.keymap.set({ "n", "t" }, key, function()
    vim.cmd.wincmd(dir)
  end, { desc = "Window " .. dir })
end

-- New File asks for a name: an unnamed :enew buffer has no filetype, so no highlighting, LSP or completion.
vim.keymap.set("n", "<leader>fn", function()
  vim.ui.input({ prompt = "New file: ", completion = "file" }, function(name)
    if name and name ~= "" then
      local dir = vim.fn.fnamemodify(name, ":p:h")
      if dir ~= "" and vim.fn.isdirectory(dir) == 0 then
        vim.fn.mkdir(dir, "p")
      end
      vim.cmd.edit(vim.fn.fnameescape(name))
    end
  end)
end, { desc = "New File" })

-- LazyVim's terminal keys, but as a small box at the bottom that leaves the file explorer and AI panel alone.
-- Size is computed on each open, so a sidebar toggled while the box is visible is not followed.
local function left_sidebar_width()
  local width = 0
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_config(w).relative == "" then
      local buf = vim.api.nvim_win_get_buf(w)
      if vim.bo[buf].filetype == "neo-tree" and vim.api.nvim_win_get_position(w)[2] == 0 then
        width = width + vim.api.nvim_win_get_width(w) + 1 -- sidebar + its separator
      end
    end
  end
  return width
end

local term_win = {
  position = "float",
  border = "rounded",
  height = 12,
  col = left_sidebar_width,
  row = function()
    return -(vim.o.cmdheight + (vim.o.laststatus > 0 and 1 or 0)) -- sit above statusline and cmdline
  end,
  width = function()
    local width = vim.o.columns - left_sidebar_width()
    for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if vim.w[w].sidekick_cli and vim.api.nvim_win_get_config(w).relative == "" then
        width = width - vim.api.nvim_win_get_width(w) - 1 -- panel + its separator
      end
    end
    return math.max(width - 2, 20) -- minus the box's own border
  end,
}

local function root_term()
  Snacks.terminal.focus(nil, { cwd = LazyVim.root(), win = term_win })
end
vim.keymap.set({ "n", "t" }, "<c-/>", root_term, { desc = "Terminal (Root Dir)" })
vim.keymap.set({ "n", "t" }, "<c-_>", root_term, { desc = "which_key_ignore" })
vim.keymap.set("n", "<leader>ft", function()
  Snacks.terminal(nil, { cwd = LazyVim.root(), win = term_win })
end, { desc = "Terminal (Root Dir)" })
vim.keymap.set("n", "<leader>fT", function()
  Snacks.terminal(nil, { win = term_win })
end, { desc = "Terminal (cwd)" })

-- Keep LazyVim's Lazygit keys always bound so missing binaries report a clear error instead of silent no-ops.
local function open_lazygit(opts)
  if vim.fn.executable("lazygit") ~= 1 then
    vim.notify("lazygit is not installed or not on PATH", vim.log.levels.ERROR, { title = "Git" })
    return
  end
  Snacks.lazygit(opts)
end

vim.keymap.set("n", "<leader>gg", function()
  open_lazygit({ cwd = LazyVim.root.git() })
end, { desc = "Lazygit (Root Dir)" })
vim.keymap.set("n", "<leader>gG", function()
  open_lazygit()
end, { desc = "Lazygit (cwd)" })
