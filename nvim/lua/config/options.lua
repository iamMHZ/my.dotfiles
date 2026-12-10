-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options herei
--
--


local undo_dir = vim.fn.stdpath("cache") .. "/undo"
if vim.fn.isdirectory(undo_dir) == 0 then
  vim.fn.mkdir(undo_dir, "p")
end

vim.opt.undodir = undo_dir
vim.opt.undofile = true


-- Preserve buffer and window options when restoring sessions.
vim.opt.sessionoptions:append("localoptions")

-- Python language server: "ty" or "pylsp".
-- "pylsp" restores the saved Rope completion and auto-import settings.
-- Restart Neovim after changing this; Ruff and Darker work with either server.
vim.g.python_lsp = "ty"
