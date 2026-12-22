local new_autocmd = Config.new_autocmd

new_autocmd('FileType', {
  callback = function() vim.cmd('setlocal formatoptions-=c formatoptions-=o') end,
  desc = "Proper 'formatoptions'",
})

new_autocmd('InsertLeave', {
  command = 'set nopaste',
  desc = 'Disable paste mode when leaving Insert mode',
})

new_autocmd({ 'VimEnter', 'WinEnter', 'BufWinEnter' }, {
  command = 'setlocal cursorline',
  desc = 'Show the cursorline in the active window',
})

new_autocmd('WinLeave', {
  command = 'setlocal nocursorline',
  desc = 'Hide the cursorline in the inactive window',
})

new_autocmd('TermClose', {
  callback = function()
    vim.schedule(function() vim.wo.cursorline = true end)
  end,
  desc = 'Restore the cursorline after closing a terminal',
})

new_autocmd('TextYankPost', {
  callback = function() vim.hl.hl_op() end,
  desc = 'Highlight yanked text',
})

new_autocmd('FileType', {
  pattern = {
    'PlenaryTestPopup',
    'checkhealth',
    'dap-float',
    'dbout',
    'gitsigns-blame',
    'grug-far',
    'help',
    'lspinfo',
    'neotest-output',
    'neotest-output-panel',
    'neotest-summary',
    'notify',
    'qf',
    'spectre_panel',
    'startuptime',
    'tsplayground',
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.schedule(function()
      vim.keymap.set('n', 'q', function()
        vim.cmd('close')
        pcall(vim.api.nvim_buf_delete, event.buf, { force = true })
      end, {
        buffer = event.buf,
        silent = true,
        desc = 'Quit buffer',
      })
    end)
  end,
  desc = 'Close some filetypes with <q>',
})

vim.filetype.add({
  extension = {
    mjml = 'html',
  },
})
