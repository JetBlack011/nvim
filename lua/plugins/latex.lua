return {
  { "lervag/vimtex",
    lazy = false,
    init = function()
        vim.g.vimtex_quickfix_open_on_warning = 0
        vim.g.vimtex_quickfix_ignore_filters = {
            [[Underfull \\hbox]],
            [[Overfull \\hbox]],
            [[Token not allowed in a PDF string]],
        }
      end,
  },
    { "KeitaNakamura/tex-conceal.vim" },
}
