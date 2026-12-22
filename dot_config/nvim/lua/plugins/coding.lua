local later = Config.later

later(function()
  local ai = require('mini.ai')
  ai.setup({
    custom_textobjects = {
      B = MiniExtra.gen_ai_spec.buffer(),
      F = ai.gen_spec.treesitter({ a = '@function.outer', i = '@function.inner' }),
    },
    search_method = 'cover',
  })
end)

later(function()
  require('mini.keymap').setup()
  MiniKeymap.map_multistep('i', '<Tab>', { 'pmenu_next' })
  MiniKeymap.map_multistep('i', '<S-Tab>', { 'pmenu_prev' })
  MiniKeymap.map_multistep('i', '<CR>', { 'pmenu_accept', 'minipairs_cr' })
  MiniKeymap.map_multistep('i', '<BS>', { 'minipairs_bs' })
end)

later(function() require('mini.pairs').setup({ modes = { command = true } }) end)
later(function() require('mini.surround').setup() end)

Config.now_if_args(function()
  vim.pack.add({
    Config.gh('rafamadriz/friendly-snippets'),
    { src = Config.gh('saghen/blink.cmp'), version = vim.version.range('^1') },
  })
  require('blink.cmp').setup({
    snippets = {
      preset = 'default',
    },
    completion = {
      accept = {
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
      ['<Tab>'] = { 'snippet_forward', 'select_next', 'fallback' },
      ['<S-Tab>'] = { 'snippet_backward', 'select_prev', 'fallback' },
      ['<C-y>'] = { 'select_and_accept', 'fallback' },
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
end)
