local now, later = Config.now, Config.later
local Snacks = require('snacks')

now(function()
  local ext3_blocklist = { scm = true, txt = true, yml = true }
  local ext4_blocklist = { json = true, yaml = true }
  require('mini.icons').setup({
    use_file_extension = function(ext, _) return not (ext3_blocklist[ext:sub(-3)] or ext4_blocklist[ext:sub(-4)]) end,
  })

  later(MiniIcons.mock_nvim_web_devicons)
  later(MiniIcons.tweak_lsp_kind)
end)

now(function() require('mini.statusline').setup() end)

later(function()
  vim.pack.add({ Config.gh('akinsho/bufferline.nvim') })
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

  Config.map({
    { '<leader>bd', function() Snacks.bufdelete() end, desc = 'Delete buffer' },
    { '<leader>bo', function() Snacks.bufdelete.other() end, desc = 'Delete other buffers' },
    { '<leader>ba', function() Snacks.bufdelete.invisible() end, desc = 'Delete hidden buffers' },
  })
end)

later(function()
  vim.pack.add({ Config.gh('folke/which-key.nvim') })
  require('which-key').setup({
    preset = 'helix',
    spec = {
      {
        mode = { 'n', 'x' },
        { '<leader>b', group = 'buffer', expand = function() return require('which-key.extras').expand.buf() end },
        { '<leader>c', group = 'code' },
        { '<leader>g', group = 'git' },
        { '<leader>f', group = 'pickers' },
        { '<leader>d', group = 'diagnostics' },
        { '<leader>s', group = 'search' },
        { '<leader>u', group = 'ui' },
        { '[', group = 'prev' },
        { ']', group = 'next' },
        { 'g', group = 'goto' },
      },
    },
  })
end)
