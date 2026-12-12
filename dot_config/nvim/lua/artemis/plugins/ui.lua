local icons = Artemis.icons
local lazygit_utils = require('artemis.utils.lazygit')
local lualine_utils = require('artemis.utils.lualine')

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
      -- instead of the nvim-remote preset's new tab. See utils/lazygit.lua.
      os = {
        edit = lazygit_utils.edit_command(),
        editAtLine = lazygit_utils.edit_command({ at_line = true }),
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

require('lualine').setup({
  options = {
    theme = 'ayu_mirage',
    globalstatus = true,
    disabled_filetypes = { statusline = { 'dashboard', 'alpha', 'ministarter', 'snacks_dashboard' } },
    refresh = {
      events = {
        'WinEnter',
        'BufEnter',
        'BufWritePost',
        'SessionLoadPost',
        'FileChangedShellPost',
        'VimResized',
        'Filetype',
        'CursorMoved',
        'CursorMovedI',
        'ModeChanged',
        -- Macro
        'RecordingEnter',
        'RecordingLeave',
      },
    },
  },
  sections = {
    lualine_a = { 'mode' },
    lualine_b = { 'branch' },

    lualine_c = {
      lualine_utils.root_dir(),
      { 'filetype', icon_only = true, separator = '', padding = { left = 1, right = 0 } },
      {
        lualine_utils.pretty_path({
          length = 3,
          relative = 'cwd',
          modified_hl = 'MatchParen',
          directory_hl = '',
          filename_hl = 'Bold',
          modified_sign = '',
          readonly_icon = ' 󰌾 ',
        }),
      },
    },
    lualine_x = {
      lualine_utils.macro_recording(),
      {
        'diagnostics',
        symbols = {
          error = icons.diagnostics.Error,
          warn = icons.diagnostics.Warn,
          info = icons.diagnostics.Info,
          hint = icons.diagnostics.Hint,
        },
      },
      {
        'diff',
        symbols = {
          added = icons.git.added,
          modified = icons.git.modified,
          removed = icons.git.removed,
        },
        source = function()
          local gitsigns = vim.b.gitsigns_status_dict
          if gitsigns then
            return {
              added = gitsigns.added,
              modified = gitsigns.changed,
              removed = gitsigns.removed,
            }
          end
        end,
      },
    },
    lualine_y = {
      { 'progress', separator = ' ', padding = { left = 1, right = 1 } },
    },
    lualine_z = {
      { 'location', padding = { left = 1, right = 1 } },
    },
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
      [vim.diagnostic.severity.ERROR] = icons.diagnostics.Error,
      [vim.diagnostic.severity.WARN] = icons.diagnostics.Warn,
      [vim.diagnostic.severity.HINT] = icons.diagnostics.Hint,
      [vim.diagnostic.severity.INFO] = icons.diagnostics.Info,
    },
  },
})
