vim.api.nvim_create_user_command('PackList', function()
  local packs = vim.pack.get()
  if #packs == 0 then
    vim.notify('No plugins found in vim.pack', vim.log.levels.INFO)
    return
  end

  table.sort(packs, function(a, b) return (a.spec.name or '') < (b.spec.name or '') end)

  local qf_items = {}
  for _, pack in ipairs(packs) do
    local name = pack.spec.name or '<unnamed>'
    local version = pack.spec.version and tostring(pack.spec.version) or 'unversioned'
    local rev_short = pack.rev and pack.rev:sub(1, 7) or 'no-rev'

    table.insert(qf_items, {
      text = string.format('%s [%s] (%s)', name, version, rev_short),
    })
  end

  vim.fn.setqflist({}, 'r', {
    title = 'vim.pack Plugins',
    items = qf_items,
  })
  vim.cmd.copen()
end, {
  desc = 'List vim.pack plugins with name and version in the quickfix list',
})
