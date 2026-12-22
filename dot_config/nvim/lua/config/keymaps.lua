-- ┌─────────────────┐
-- │ Custom mappings │
-- └─────────────────┘

local nmap = function(lhs, rhs, desc) vim.keymap.set('n', lhs, rhs, { desc = desc }) end

nmap('[p', '<Cmd>exe "iput! " . v:register<CR>', 'Paste Above')
nmap(']p', '<Cmd>exe "iput "  . v:register<CR>', 'Paste Below')

-- stylua: ignore start
-- local nmap_leader = function(suffix, rhs, desc)
--   vim.keymap.set('n', '<Leader>' .. suffix, rhs, { desc = desc })
-- end
-- local xmap_leader = function(suffix, rhs, desc)
--   vim.keymap.set('x', '<Leader>' .. suffix, rhs, { desc = desc })
-- end
-- stylua: ignore end
