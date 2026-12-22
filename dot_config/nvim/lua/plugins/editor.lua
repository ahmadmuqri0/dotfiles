local now, later, gh, map = Config.now, Config.later, Config.gh, Config.map

later(function() require('mini.move').setup() end)

now(function()
  require('mini.basics').setup({
    options = { basic = false },
    mappings = {
      windows = true,
      move_with_alt = true,
      search = true,
    },
  })
end)

later(function()
  local hipatterns = require('mini.hipatterns')
  local hi_words = MiniExtra.gen_highlighter.words
  hipatterns.setup({
    highlighters = {
      fixme = hi_words({ 'FIXME', 'Fixme', 'fixme' }, 'MiniHipatternsFixme'),
      hack = hi_words({ 'HACK', 'Hack', 'hack' }, 'MiniHipatternsHack'),
      todo = hi_words({ 'TODO', 'Todo', 'todo' }, 'MiniHipatternsTodo'),
      note = hi_words({ 'NOTE', 'Note', 'note' }, 'MiniHipatternsNote'),
      hex_color = hipatterns.gen_highlighter.hex_color(),
    },
  })
end)

later(function()
  vim.pack.add({
    gh('kevinhwang91/nvim-ufo'),
    gh('kevinhwang91/promise-async'),
  })
  require('ufo').setup()
  map({
    { 'zR', function() require('ufo').openAllFolds() end, desc = 'Open All Folds' },
    { 'zM', function() require('ufo').closeAllFolds() end, desc = 'Close All Folds' },
  })
end)

later(function()
  vim.pack.add({ gh('lewis6991/gitsigns.nvim') })
  require('gitsigns').setup()

  map({
    {
      '<leader>gb',
      function() require('gitsigns').blame_line() end,
      desc = 'Blame current line',
    },
    {
      '<leader>gB',
      function() require('gitsigns').blame() end,
      desc = 'Blame buffer',
    },
    {
      '<leader>go',
      function()
        local async = require('gitsigns.async')
        local cache = require('gitsigns.cache').cache

        async.run(function()
          local bufnr = vim.api.nvim_get_current_buf()
          local lnum = vim.api.nvim_win_get_cursor(0)[1]
          local bcache = cache[bufnr]
          if not bcache then
            return
          end

          bcache:get_blame(lnum)
          local blame = bcache.blame
          if not blame or not blame.entries or not blame.entries[lnum] then
            return
          end

          local info = blame.entries[lnum]
          local sha = info.commit.sha

          -- Check if uncommitted (sha is all zeros)
          if tonumber('0x' .. sha:sub(1, 8)) == 0 then
            vim.notify('Line not committed yet', vim.log.levels.WARN)
            return
          end

          vim.cmd.tabnew()
          require('gitsigns.actions.diffthis').show(bufnr, sha, info.filename)
          async.schedule()
          pcall(vim.api.nvim_win_set_cursor, 0, { info.orig_lnum or lnum, 0 })
        end)
      end,
      desc = 'Open file from blamed commit',
    },
    {
      '<leader>gs',
      function()
        local gs = require('gitsigns')
        if #(gs.get_hunks() or {}) > 0 then
          gs.stage_buffer()
        else
          gs.reset_buffer_index()
        end
      end,
      desc = 'Toggle stage buffer',
    },
    {
      '<leader>gh',
      function() require('gitsigns').stage_hunk() end,
      desc = 'Toggle stage hunk',
    },
  })
end)

vim.pack.add({ gh('folke/snacks.nvim') })
local Snacks = require('snacks')

Snacks.setup({
  indent = { enabled = true },
  scroll = { enabled = true },
  image = { enabled = true },
  statuscolumn = { enabled = true },
  explorer = { enabled = true, replace_netrw = true },
  words = { enabled = true },
  picker = {
    enabled = true,
    sources = {
      explorer = { hidden = true },
    },
  },
  terminal = {
    win = {
      keys = {
        hide_slash = { '<C-/>', 'hide', desc = 'Hide Terminal', mode = 't' },
        hide_underscore = { '<c-_>', 'hide', desc = 'which_key_ignore', mode = 't' },
      },
    },
  },
})

map({
  -- explorer
  {
    '<leader>e',
    function() Snacks.explorer.open({ cwd = vim.fn.getcwd() }) end,
    desc = 'Toggle file explorer',
  },

  -- picker
  { '<leader>,', function() Snacks.picker.buffers() end, desc = 'Buffers' },
  { '<leader>/', function() Snacks.picker.grep() end, desc = 'Grep' },
  { '<leader>:', function() Snacks.picker.command_history() end, desc = 'Command History' },
  { '<leader>n', function() Snacks.picker.notifications() end, desc = 'Notification History' },

  -- finds
  { '<leader>fb', function() Snacks.picker.buffers() end, desc = 'Buffers' },
  {
    '<leader>fc',
    function() Snacks.picker.files({ cwd = vim.fn.stdpath('config') }) end,
    desc = 'Find File',
  },
  { '<leader>ff', function() Snacks.picker.files() end, desc = 'Find Files' },
  { '<leader>fg', function() Snacks.picker.git_files() end, desc = 'Find Git Files' },
  { '<leader>fp', function() Snacks.picker.projects() end, desc = 'Projects' },
  { '<leader>fr', function() Snacks.picker.recent() end, desc = 'Recent' },

  -- git
  { '<leader>gb', function() Snacks.picker.git_branches() end, desc = 'Git Branches' },
  { '<leader>gl', function() Snacks.picker.git_log() end, desc = 'Git Log' },
  { '<leader>gL', function() Snacks.picker.git_log_line() end, desc = 'Git Log Line' },
  { '<leader>gs', function() Snacks.picker.git_status() end, desc = 'Git Status' },
  { '<leader>gS', function() Snacks.picker.git_stash() end, desc = 'Git Stash' },
  { '<leader>gd', function() Snacks.picker.git_diff() end, desc = 'Git Diff (Hunks)' },
  { '<leader>gf', function() Snacks.picker.git_log_file() end, desc = 'Git Log File' },

  -- grep
  { '<leader>sb', function() Snacks.picker.lines() end, desc = 'Buffer Lines' },
  { '<leader>sB', function() Snacks.picker.grep_buffers() end, desc = 'Grep Open Buffers' },
  { '<leader>sw', function() Snacks.picker.grep_word() end, desc = 'Visual selection or word', mode = { 'n', 'x' } },

  -- search
  { '<leader>s"', function() Snacks.picker.registers() end, desc = 'Registers' },
  { '<leader>s/', function() Snacks.picker.search_history() end, desc = 'Search History' },
  { '<leader>sa', function() Snacks.picker.autocmds() end, desc = 'Autocmds' },
  { '<leader>sb', function() Snacks.picker.lines() end, desc = 'Buffer Lines' },
  { '<leader>sC', function() Snacks.picker.commands() end, desc = 'Commands' },
  { '<leader>sd', function() Snacks.picker.diagnostics() end, desc = 'Diagnostics' },
  { '<leader>sD', function() Snacks.picker.diagnostics_buffer() end, desc = 'Buffer Diagnostics' },
  { '<leader>sh', function() Snacks.picker.help() end, desc = 'Help Pages' },
  { '<leader>sH', function() Snacks.picker.highlights() end, desc = 'Highlights' },
  { '<leader>si', function() Snacks.picker.icons() end, desc = 'Icons' },
  { '<leader>sj', function() Snacks.picker.jumps() end, desc = 'Jumps' },
  { '<leader>sk', function() Snacks.picker.keymaps() end, desc = 'Keymaps' },
  { '<leader>sl', function() Snacks.picker.loclist() end, desc = 'Location List' },
  { '<leader>sm', function() Snacks.picker.marks() end, desc = 'Marks' },
  { '<leader>sM', function() Snacks.picker.man() end, desc = 'Man Pages' },
  { '<leader>sp', function() Snacks.picker.lazy() end, desc = 'Search for Plugin Spec' },
  { '<leader>sq', function() Snacks.picker.qflist() end, desc = 'Quickfix List' },
  { '<leader>sR', function() Snacks.picker.resume() end, desc = 'Resume' },
  { '<leader>su', function() Snacks.picker.undo() end, desc = 'Undo History' },
  { '<leader>uC', function() Snacks.picker.colorschemes() end, desc = 'Colorschemes' },

  -- terminal
  {
    '<c-/>',
    function() Snacks.terminal.focus(nil, { cwd = vim.fn.getcwd() }) end,
    desc = 'Terminal (Root Dir)',
    mode = { 'n', 't' },
  },
  {
    '<c-_>',
    function() Snacks.terminal.focus(nil, { cwd = vim.fn.getcwd() }) end,
    desc = 'which_key_ignore',
    mode = { 'n', 't' },
  },
})
