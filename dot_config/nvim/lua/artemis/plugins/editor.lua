-- Completion
---@module 'blink.cmp'
---@type blink.cmp.Config
require('blink.cmp').setup({
  snippets = {
    preset = 'default',
  },
  completion = {
    accept = {
      -- experimental auto-brackets support
      auto_brackets = {
        enabled = true,
      },
    },
    menu = {
      border = 'none',
      draw = {
        treesitter = { 'lsp' },
      },
    },
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 200,
    },
  },

  -- sources = {
  --   -- adding any nvim-cmp sources here will enable them
  --   -- with blink.compat
  --   compat = {},
  --   default = { "lsp", "path", "snippets", "buffer" },
  -- },

  cmdline = {
    enabled = true,
    keymap = {
      preset = 'cmdline',
      ['<Right>'] = false,
      ['<Left>'] = false,
    },
    completion = {
      list = { selection = { preselect = false } },
      menu = {
        auto_show = function(ctx) return vim.fn.getcmdtype() == ':' end,
      },
      ghost_text = { enabled = true },
    },
  },

  keymap = {
    preset = 'enter',
    ['c-y'] = { 'select_and_accept' },
  },

  appearance = {
    -- stylua: ignore
    kind_icons = {
      Array         = ' ',
      Boolean       = '󰨙 ',
      Class         = ' ',
      Color         = ' ',
      Control       = ' ',
      Collapsed     = ' ',
      Constant      = '󰏿 ',
      Constructor   = ' ',
      Enum          = ' ',
      EnumMember    = ' ',
      Event         = ' ',
      Field         = ' ',
      File          = ' ',
      Folder        = ' ',
      Function      = '󰊕 ',
      Interface     = ' ',
      Key           = ' ',
      Keyword       = ' ',
      Method        = '󰊕 ',
      Module        = ' ',
      Namespace     = '󰦮 ',
      Null          = ' ',
      Number        = '󰎠 ',
      Object        = ' ',
      Operator      = ' ',
      Package       = ' ',
      Property      = ' ',
      Reference     = ' ',
      Snippet       = '󱄽 ',
      String        = ' ',
      Struct        = '󰆼 ',
      Text          = ' ',
      TypeParameter = ' ',
      Unit          = ' ',
      Value         = ' ',
      Variable      = '󰀫 ',
    },
  },
})

require('mini.pairs').setup({
  modes = { insert = true, command = true, terminal = false },
})

require('which-key').setup({
  preset = 'helix',
  spec = {
    {
      mode = { 'n', 'x' },
      { '<leader>b', group = 'buffer', expand = function() return require('which-key.extras').expand.buf() end },
      { '<leader>c', group = 'code' },
      { '<leader>g', group = 'git' },
      { '<leader>y', group = 'yank' },
      { ';', group = 'pickers' },
      { 's', group = 'split/window' },
      { '[', group = 'prev' },
      { ']', group = 'next' },
      { 'g', group = 'goto' },
    },
  },
})

-- Multiple cursors
local mc = require('multicursor-nvim')
mc.setup()
-- While cursors exist, <Esc> re-enables them if disabled, otherwise clears them
mc.addKeymapLayer(function(layerSet)
  layerSet('n', '<esc>', function()
    if not mc.cursorsEnabled() then
      mc.enableCursors()
    else
      mc.clearCursors()
    end
  end)
end)

-- Comments
require('todo-comments').setup()

-- Git integration
require('gitsigns').setup()
require('gitlinker').setup()
