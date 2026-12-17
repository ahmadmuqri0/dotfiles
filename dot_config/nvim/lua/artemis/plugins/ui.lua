local lazygit = require('artemis.plugins.lazygit')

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

require('mini.icons').setup()
require('mini.icons').mock_nvim_web_devicons()
require('fidget').setup()

local excludes = {
  '*.uid',
  '*.import',
  'server.pipe',
  '.godot',
  '.mono',
  '*.translation',
  'target',
}

require('snacks').setup({
  indent = { enabled = true },
  scroll = { enabled = false },
  picker = {
    enabled = true,
    sources = {
      files = {
        hidden = true,
        ignored = true,
        exclude = excludes,
      },
      grep = {
        hidden = true,
        ignored = true,
        exclude = excludes,
      },
      explorer = {
        hidden = true,
        ignored = true,
        exclude = excludes,
      },
    },
  },
  notifier = { enabled = true },
  statuscolumn = { enabled = true },
  terminal = {
    win = {
      keys = {
        hide_slash = { '<C-/>', 'hide', desc = 'Hide Terminal', mode = 't' },
        hide_underscore = { '<c-_>', 'hide', desc = 'which_key_ignore', mode = 't' },
      },
    },
  },
  words = { enabled = true },
  explorer = {
    enabled = true,
  },
  image = { enabled = true },
  lazygit = {
    enabled = true,
    configure = true, -- auto-sets nvim-remote preset & syncs theme
    config = {
      -- Open files selected in lazygit in the pane it was launched from,
      -- instead of the nvim-remote preset's new tab.
      os = {
        edit = lazygit.edit_command(),
        editAtLine = lazygit.edit_command({ at_line = true }),
      },
    },
    theme = {
      activeBorderColor = { fg = 'WarningMsg', bold = true },
    },
  },
})

require('bufferline').setup({
  options = {
    mode = 'buffers',
    close_command = function(bufnr) Snacks.bufdelete(bufnr) end,
    diagnostics = 'nvim_lsp',
    always_show_bufferline = false,
    show_buffer_close_icons = true,
    show_close_icon = true,
  },
})

require('tiny-cmdline').setup({
  position = {
    y = '20%',
  },
})

require('render-markdown').setup({})

vim.diagnostic.config({
  underline = true,
  update_in_insert = false,
  virtual_text = {
    spacing = 4,
    source = 'if_many',
    prefix = '●',
    format = function(diagnostic) return string.format('%s (%s: %s)', diagnostic.message, diagnostic.source, diagnostic.code) end,
  },
  severity_sort = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = ' ',
      [vim.diagnostic.severity.WARN] = ' ',
      [vim.diagnostic.severity.HINT] = ' ',
      [vim.diagnostic.severity.INFO] = ' ',
    },
  },
})
