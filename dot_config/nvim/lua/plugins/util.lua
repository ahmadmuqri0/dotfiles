vim.pack.add({ Config.gh('nvim-mini/mini.nvim') })

local misc = require('mini.misc')
Config.now = function(f) misc.safely('now', f) end
Config.later = function(f) misc.safely('later', f) end
Config.now_if_args = vim.fn.argc(-1) > 0 and Config.now or Config.later
Config.on_event = function(ev, f) misc.safely('event:' .. ev, f) end
Config.on_filetype = function(ft, f) misc.safely('filetype:' .. ft, f) end

Config.later(function() require('mini.extra').setup() end)

Config.now(function()
  vim.pack.add({
    Config.gh('mason-org/mason.nvim'),
    Config.gh('WhoIsSethDaniel/mason-tool-installer.nvim'),
  })

  require('mason').setup()
  require('mason-tool-installer').setup({
    ensure_installed = { 'tree-sitter-cli', 'stylua' },
    auto_update = false,
    run_on_start = true,
  })
end)
