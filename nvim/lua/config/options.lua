-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.opt.wrap = true
vim.opt.textwidth = 80

-- Neovide: same font as Rex. Set here, not in neovide/config.toml: nvim's default
-- guifont overrides the font in that file.
if vim.g.neovide then
  vim.o.guifont = "JetBrainsMono Nerd Font Mono:h16"
end
