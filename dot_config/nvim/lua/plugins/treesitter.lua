Config.now_if_args(function()
  local ts_update = function() vim.cmd('TSUpdate') end
  Config.on_packchanged('nvim-treesitter', { 'update' }, ts_update, ':TSUpdate')

  vim.pack.add({
    Config.gh('nvim-treesitter/nvim-treesitter'),
    Config.gh('nvim-treesitter/nvim-treesitter-textobjects'),
  })

  local languages = {
    'diff',
    'lua',
    'markdown',
    'vimdoc',
  }
  local languages_by_ft = {}
  for _, lang in ipairs(languages) do
    for _, ft in ipairs(vim.treesitter.language.get_filetypes(lang)) do
      languages_by_ft[ft] = lang
    end
  end

  local function start(bufnr)
    local lang = languages_by_ft[vim.bo[bufnr].filetype]
    if lang and vim.treesitter.language.add(lang) then
      vim.treesitter.start(bufnr, lang)
    end
  end

  local function start_loaded_buffers()
    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_loaded(bufnr) then
        start(bufnr)
      end
    end
  end

  Config.new_autocmd('FileType', {
    pattern = vim.tbl_keys(languages_by_ft),
    callback = function(ev) start(ev.buf) end,
    desc = 'Start tree-sitter',
  })
  start_loaded_buffers()

  local isnt_installed = function(lang) return #vim.api.nvim_get_runtime_file('parser/' .. lang .. '.*', false) == 0 end
  local to_install = vim.tbl_filter(isnt_installed, languages)
  if #to_install > 0 then
    require('nvim-treesitter').install(to_install):await(vim.schedule_wrap(function(err)
      if err then
        vim.notify('Tree-sitter parser installation failed: ' .. tostring(err), vim.log.levels.ERROR)
      end
      start_loaded_buffers()
    end))
  end
end)
