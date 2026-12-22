local new_autocmd = Config.new_autocmd
local f = function() vim.cmd('setlocal formatoptions-=c formatoptions-=o') end

new_autocmd('FileType', { callback = f, desc = "Proper 'formatoptions'" })
