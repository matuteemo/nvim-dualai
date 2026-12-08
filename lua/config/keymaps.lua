-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Jump between the editor and the AI panel, also from terminal mode (Ctrl-h/l does not always reach the terminal).
for key, dir in pairs({ ["<A-h>"] = "h", ["<A-l>"] = "l" }) do
  vim.keymap.set({ "n", "t" }, key, function()
    vim.cmd.wincmd(dir)
  end, { desc = "Window " .. dir })
end

-- LazyVim's terminal keys, but as a small box at the bottom that leaves the AI panel alone.
-- Size is computed on each open, so a panel toggled while the box is visible is not followed.
local term_win = {
  position = "float",
  border = "rounded",
  height = 12,
  col = 0,
  row = function()
    return -(vim.o.cmdheight + (vim.o.laststatus > 0 and 1 or 0)) -- sit above statusline and cmdline
  end,
  width = function()
    local width = vim.o.columns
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
