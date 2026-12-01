require('mason').setup()
require('mason-tool-installer').setup({
  ensure_installed = {
    'tree-sitter-cli',
    'lua-language-server',
    'prettier',
    'prettierd',
    'selene',
    'shellcheck',
    'shfmt',
    'stylua',
    'eslint-lsp',
    'oxlint',
    'oxfmt',
    'tailwindcss-language-server',
    'vtsls',
    'copilot-language-server',
    'rust-analyzer',
    'clang-format',
  },
  auto_update = false,
  run_on_start = true,
})

local capabilities = {
  workspace = {
    fileOperations = {
      didRename = true,
      willRename = true,
    },
  },
}
vim.lsp.config('*', {
  capabilities = require('blink.cmp').get_lsp_capabilities(capabilities),
})

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserLspInlayHints', { clear = true }),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client.name ~= 'vtsls' and client.name ~= 'clangd' and client:supports_method('textDocument/inlayHint') then
      vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
    end
  end,
})

vim.lsp.enable({
  'lua_ls',
  'nixd',
  'vtsls',
  'oxlint',
  'cssls',
  'tailwindcss',
  'marksman',
  'svelte',
  'emmet',
  'rust_analyzer',
  'clangd',
})
