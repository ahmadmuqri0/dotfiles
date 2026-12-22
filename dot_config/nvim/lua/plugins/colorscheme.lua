vim.pack.add({ Config.gh('Shatur/neovim-ayu') })

require('ayu').setup({
  mirage = true,
  overrides = {
    Normal = { bg = 'None' },
    NormalFloat = { bg = 'none' },
    ColorColumn = { bg = 'None' },
    SignColumn = { bg = 'None' },
    Folded = { bg = 'None' },
    FoldColumn = { bg = 'None' },
    CursorLine = { bg = '#1F2430' },
    CursorColumn = { bg = 'None' },
    VertSplit = { bg = 'None' },
  },
})

vim.cmd.colorscheme('ayu')
