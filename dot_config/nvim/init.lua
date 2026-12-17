if vim.loader then
  vim.loader.enable()
end

require('artemis.config.options')
require('artemis.config.keymaps')
require('artemis.config.autocmds')
require('artemis.config.commands')
require('artemis.plugins')
