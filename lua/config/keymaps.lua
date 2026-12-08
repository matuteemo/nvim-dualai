-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Jump between the editor and the AI panel, also from terminal mode (Ctrl-h/l does not always reach the terminal).
for key, dir in pairs({ ["<A-h>"] = "h", ["<A-l>"] = "l" }) do
  vim.keymap.set({ "n", "t" }, key, function()
    vim.cmd.wincmd(dir)
  end, { desc = "Window " .. dir })
end
