-- Install before init.lua so scheduled plugin-hook failures cannot disappear
-- behind Neovim's successful process exit status.
_G.TWU_SMOKE_ERRORS = {}
_G.TWU_ORIGINAL_NOTIFY = vim.notify

vim.notify = function(message, level, opts)
  if type(level) == 'number' and level >= vim.log.levels.ERROR then
    table.insert(_G.TWU_SMOKE_ERRORS, tostring(message))
  end
  return _G.TWU_ORIGINAL_NOTIFY(message, level, opts)
end
