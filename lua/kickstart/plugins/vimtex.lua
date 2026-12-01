vim.g.vimtex_imaps_enabled = 0
vim.g.vimtex_compiler_latexmk = {
  options = {
    '-shell-escape',
    '-verbose',
    '-file-line-error',
    '-interaction=nonstopmode',
    '-synctex=1',
  },
}

vim.pack.add { "https://github.com/lervag/vimtex" }

