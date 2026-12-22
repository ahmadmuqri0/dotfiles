-- ┌──────┐
-- │ Init │
-- └──────┘

-- Define config table to be able to pass data between scripts
_G.Config = {}

-- Define custom function for keymaps
Config.map = function(keymaps)
  for _, keymap_entry in ipairs(keymaps) do
    local lhs = keymap_entry[1]
    local rhs = keymap_entry[2]
    local mode = keymap_entry.mode or 'n'
    local opts = {
      desc = keymap_entry.desc,
      silent = keymap_entry.silent ~= false,
      noremap = keymap_entry.noremap ~= false,
      expr = keymap_entry.expr,
      nowait = keymap_entry.nowait,
      buffer = keymap_entry.buffer,
    }
    vim.keymap.set(mode, lhs, rhs, opts)
  end
end

-- Define custom function for plugin installation
Config.gh = function(x) return 'https://github.com/' .. x end

-- Define custom autocommand group and helper to create an autocommand.
local gr = vim.api.nvim_create_augroup('custom-config', {})
Config.new_autocmd = function(event, opts) return vim.api.nvim_create_autocmd(event, vim.tbl_extend('keep', opts, { group = gr })) end

-- Define custom `vim.pack.add()` hook helper. Plugin data is passed as
Config.on_packchanged = function(plugin_name, kinds, callback, desc)
  local f = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if not (name == plugin_name and vim.tbl_contains(kinds, kind)) then
      return
    end
    if not ev.data.active then
      vim.cmd.packadd(plugin_name)
    end
    callback(ev.data)
  end
  Config.new_autocmd('PackChanged', { pattern = '*', callback = f, desc = desc })
end

require('config.options')
require('config.keymaps')
require('config.autocmds')
require('plugins')
