Config.later(function()
  vim.pack.add({ Config.gh('stevearc/conform.nvim') })

  require('conform').setup({
    formatters_by_ft = {
      lua = { 'stylua' },
    },
    default_format_opts = {
      timeout_ms = 3000,
      async = false,
      quiet = false,
      lsp_format = 'fallback',
    },
    format_on_save = function(bufnr)
      if vim.b[bufnr].disable_autoformat then
        return
      end
      return {
        timeout_ms = 500,
        lsp_fallback = true,
      }
    end,
  })
end)
