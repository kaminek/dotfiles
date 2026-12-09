-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Neovide: :q / :wq on the last file quits Neovide instead of landing on the
-- dashboard (closing a buffer with :bd still shows the dashboard). Neovide opens files in a tab (-p) next
-- to the dashboard, so a plain :q would otherwise leave the dashboard open.
if vim.g.neovide then
  local seen_file = false
  local function is_file(b)
    return vim.bo[b].buftype == "" and vim.api.nvim_buf_get_name(b) ~= ""
  end
  -- this file loads after startup (VeryLazy), so catch files already open
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    seen_file = seen_file or (vim.bo[b].buflisted and is_file(b))
  end
  vim.api.nvim_create_autocmd("BufWinEnter", {
    callback = function(ev) seen_file = seen_file or is_file(ev.buf) end,
  })
  vim.api.nvim_create_autocmd("QuitPre", {
    callback = function()
      vim.schedule(function()
        if not seen_file then return end
        for _, w in ipairs(vim.api.nvim_list_wins()) do
          if is_file(vim.api.nvim_win_get_buf(w)) then return end
        end
        vim.cmd("qa")
      end)
    end,
  })
end
