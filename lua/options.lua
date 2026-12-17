vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.relativenumber = true

-- Absolute line numbers in insert mode, relative everywhere else
local numbertoggle = vim.api.nvim_create_augroup("NumberToggle", { clear = true })
vim.api.nvim_create_autocmd("InsertEnter", {
  group = numbertoggle,
  callback = function()
    if vim.wo.number then
      vim.wo.relativenumber = false
    end
  end,
})
vim.api.nvim_create_autocmd("InsertLeave", {
  group = numbertoggle,
  callback = function()
    if vim.wo.number then
      vim.wo.relativenumber = true
    end
  end,
})

vim.opt.cursorline = true
vim.opt.scrolloff = 10

vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.autoindent = true

vim.opt.ignorecase = true
vim.opt.hlsearch = true
vim.opt.showmatch = true

vim.opt.clipboard = "unnamedplus"
vim.opt.mouse = "a"
vim.opt.breakindent = true
vim.opt.spelllang = "en_us"

vim.cmd.syntax("on")
