-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.opt.autoread = true
vim.opt.winblend = 0
vim.opt.pumblend = 0

-- Visual polish
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.fillchars:append({
  eob = " ", -- hide '~' on empty lines
  diff = "╱", -- diagonal hatching in diffs
  fold = " ",
})

-- LazyVim disables wrap globally; keep long lines visible in every buffer.
vim.opt.wrap = true
