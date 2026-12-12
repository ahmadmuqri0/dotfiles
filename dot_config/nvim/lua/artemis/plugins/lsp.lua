local opts = {
  servers = {
    vtsls = {},
    cssls = {},
    lua_ls = {},
    svelte = {},
    oxlint = {},
    gopls = {},
    clangd = { mason = false },
    marksman = {},
    tailwindcss = {},
    rust_analyzer = {},
    nixd = { mason = false },
    emmet = { mason = false },
    gdscript = { mason = false },
    roslyn_ls = { mason = false },
  },

  tools = {
    'tree-sitter-cli',
    'prettier',
    'prettierd',
    'selene',
    'shellcheck',
    'shfmt',
    'stylua',
    'eslint-lsp',
    'oxfmt',
    'copilot-language-server',
    'clang-format',
    'gdscript-formatter',
    'gofumpt',
    'goimports',
  },

  features = {
    inlay_hints = {
      enabled = true,
      exclude = { 'vtsls', 'clangd', 'rust_analyzer' },
    },

    document_highlight = {
      enabled = true,
      exclude = {},
    },

    codelens = {
      enabled = false,
      exclude = {},
    },

    folding = {
      enabled = false,
      exclude = {},
    },

    semantic_tokens = {
      enabled = true,
      exclude = {},
    },
  },
}

require('mason').setup()

require('mason-tool-installer').setup({
  ensure_installed = opts.tools,
  auto_update = false,
  run_on_start = true,
})

vim.lsp.config('*', {
  require('blink.cmp').get_lsp_capabilities({
    workspace = {
      fileOperations = {
        didRename = true,
        willRename = true,
      },
    },
  }),
})

local function is_enabled(feature, client, method, bufnr)
  local config = opts.features[feature]

  return config.enabled and not vim.tbl_contains(config.exclude or {}, client.name) and (not method or client:supports_method(method, bufnr))
end

local function create_group(name)
  return vim.api.nvim_create_augroup('UserLsp' .. name, {
    clear = true,
  })
end

local groups = {
  attach = create_group('Attach'),
  detach = create_group('Detach'),
  highlight = create_group('Highlight'),
}

local function setup_document_highlight(bufnr)
  vim.api.nvim_clear_autocmds({
    group = groups.highlight,
    buffer = bufnr,
  })

  vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
    group = groups.highlight,
    buffer = bufnr,
    callback = vim.lsp.buf.document_highlight,
  })

  vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
    group = groups.highlight,
    buffer = bufnr,
    callback = vim.lsp.buf.clear_references,
  })
end

vim.api.nvim_create_autocmd('LspAttach', {
  group = groups.attach,

  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    local bufnr = args.buf

    if not client then
      return
    end

    local filter = {
      bufnr = bufnr,
      client_id = client.id,
    }

    -- Inlay hints
    if is_enabled('inlay_hints', client, 'textDocument/inlayHint', bufnr) then
      vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
    end

    -- Document highlighting
    if is_enabled('document_highlight', client, 'textDocument/documentHighlight', bufnr) then
      setup_document_highlight(bufnr)
    end

    -- Code lens
    if is_enabled('codelens', client, 'textDocument/codeLens', bufnr) then
      vim.lsp.codelens.enable(true, filter)
    end

    -- Folding
    if is_enabled('folding', client, 'textDocument/foldingRange', bufnr) then
      for _, win in ipairs(vim.fn.win_findbuf(bufnr)) do
        vim.wo[win].foldmethod = 'expr'
        vim.wo[win].foldexpr = 'v:lua.vim.lsp.foldexpr()'
      end
    end

    -- Semantic tokens
    if not is_enabled('semantic_tokens', client) then
      vim.lsp.semantic_tokens.enable(false, filter)
    end
  end,
})

vim.api.nvim_create_autocmd('LspDetach', {
  group = groups.detach,

  callback = function(args)
    local bufnr = args.buf
    local detached_id = args.data.client_id

    local function has_client(feature, method)
      for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
        if client.id ~= detached_id and is_enabled(feature, client, method, bufnr) then
          return true
        end
      end

      return false
    end

    -- Document highlighting
    if not has_client('document_highlight', 'textDocument/documentHighlight') then
      vim.api.nvim_clear_autocmds({
        group = groups.highlight,
        buffer = bufnr,
      })

      vim.api.nvim_buf_call(bufnr, vim.lsp.buf.clear_references)
    end

    -- Code lens
    if not has_client('codelens', 'textDocument/codeLens') then
      vim.api.nvim_clear_autocmds({
        group = groups.codelens,
        buffer = bufnr,
      })
    end

    -- Inlay hints
    if not has_client('inlay_hints', 'textDocument/inlayHint') then
      vim.lsp.inlay_hint.enable(false, { bufnr = bufnr })
    end
  end,
})

local mason_servers = {}
local external_servers = {}

for name, server in pairs(opts.servers) do
  if server.mason == false then
    external_servers[#external_servers + 1] = name
  else
    mason_servers[#mason_servers + 1] = name
  end
end

require('mason-lspconfig').setup({
  ensure_installed = mason_servers,
  automatic_enable = mason_servers,
})

vim.lsp.enable(external_servers)
