local add, map, gh, now_if_args, new_autocmd = vim.pack.add, Config.map, Config.gh, Config.now_if_args, Config.new_autocmd
local Snacks = require('snacks')

Config.later(function()
  add({ gh('j-hui/fidget.nvim') })
  require('fidget').setup()
end)

Config.later(function()
  vim.diagnostic.config({
    signs = {
      priority = 9999,
      severity = { min = 'WARN', max = 'ERROR' },
      text = {
        [vim.diagnostic.severity.ERROR] = ' ',
        [vim.diagnostic.severity.WARN] = ' ',
        [vim.diagnostic.severity.HINT] = ' ',
        [vim.diagnostic.severity.INFO] = ' ',
      },
    },
    underline = { severity = { min = 'HINT', max = 'ERROR' } },
    virtual_lines = false,
    virtual_text = {
      current_line = true,
      severity = { min = 'ERROR', max = 'ERROR' },
    },
    jump = {
      on_jump = function(diagnostic, bufnr)
        if diagnostic then
          vim.diagnostic.open_float({ bufnr = bufnr, scope = 'cursor', focus = false })
        end
      end,
    },
    update_in_insert = false,
  })
end)

now_if_args(function()
  add({
    gh('neovim/nvim-lspconfig'),
    gh('mason-org/mason-lspconfig.nvim'),
  })

  local opts = {
    servers = {
      lua_ls = {},
      emmet_ls = {},
      cssls = {},
      vtsls = {},
      rust_analyzer = {},
      clangd = { mason = false },
    },

    features = {
      inlay_hints = {
        enabled = true,
        exclude = { 'lua_ls', 'vtsls', 'clangd', 'rust_analyzer' },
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

  vim.lsp.config('*', {
    capabilities = require('blink.cmp').get_lsp_capabilities({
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
    return vim.api.nvim_create_augroup('user-lsp' .. name, {
      clear = true,
    })
  end

  local groups = {
    attach = create_group('Attach'),
    detach = create_group('Detach'),
  }

  new_autocmd('LspAttach', {
    group = groups.attach,
    desc = 'Configure LSP features on attach',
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

  new_autocmd('LspDetach', {
    group = groups.detach,
    desc = 'Disable inlay hints when the last supporting client detaches',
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
end)

local function jump_reference(direction, motion)
  if Snacks.words.is_enabled() then
    Snacks.words.jump(direction * vim.v.count1)
  else
    vim.cmd.normal({ vim.v.count1 .. motion, bang = true })
  end
end

map({
  {
    'gI',
    function()
      local clients = vim.lsp.get_clients({ bufnr = 0, name = 'vtsls' })
      if #clients > 0 then
        local params = vim.lsp.util.make_position_params(0, 'utf-16')
        clients[1]:request('workspace/executeCommand', {
          command = 'typescript.goToSourceDefinition',
          arguments = { params.textDocument.uri, params.position },
        }, function(err, result)
          if err then
            vim.notify('goToSourceDefinition: ' .. err.message, vim.log.levels.ERROR)
            return
          end
          if result and #result > 0 then
            vim.lsp.util.show_document(result[1], 'utf-16', { focus = true })
          else
            vim.notify('No source definition found', vim.log.levels.INFO)
          end
        end, 0)
      else
        vim.lsp.buf.implementation()
      end
    end,
    desc = 'Goto Source Definition / Implementation',
  },
  {
    'gd',
    function() Snacks.picker.lsp_definitions({ jump = { reuse_win = false } }) end,
    desc = 'LSP Goto Definition',
  },
  { 'gD', function() Snacks.picker.lsp_declarations() end, desc = 'LSP Goto Declaration' },
  { 'gy', function() Snacks.picker.lsp_type_definitions() end, desc = 'LSP Goto T[y]pe Definition' },
  { 'grr', function() Snacks.picker.lsp_references() end, desc = 'LSP References' },
  { 'K', function() vim.lsp.buf.hover() end, desc = 'Hover' },
  { 'gK', function() vim.lsp.buf.signature_help() end, desc = 'Signature Help' },
  {
    '<c-k>',
    function() vim.lsp.buf.signature_help() end,
    desc = 'Signature Help',
    mode = 'i',
  },
  {
    '<leader>ca',
    function() vim.lsp.buf.code_action() end,
    desc = 'Code Action',
    mode = { 'n', 'x' },
  },
  { '<leader>cr', function() vim.lsp.buf.rename() end, desc = 'Rename' },
  { '<leader>cl', function() Snacks.picker.lsp_config() end, desc = 'Lsp Info' },
  { '<leader>cR', function() Snacks.rename.rename_file() end, desc = 'Rename File' },
  { '<leader>ss', function() Snacks.picker.lsp_symbols() end, desc = 'LSP Symbols' },

  { ']]', function() jump_reference(1, ']]') end, desc = 'Next Reference or Section' },
  { '[[', function() jump_reference(-1, '[[') end, desc = 'Previous Reference or Section' },
})
