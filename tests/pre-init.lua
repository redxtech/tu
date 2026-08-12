-- Install before init.lua so scheduled plugin-hook failures cannot disappear
-- behind Neovim's successful process exit status.
_G.TU_SMOKE_ERRORS = {}
_G.TU_ORIGINAL_NOTIFY = vim.notify

vim.notify = function(message, level, opts)
  if type(level) == 'number' and level >= vim.log.levels.ERROR then
    table.insert(_G.TU_SMOKE_ERRORS, tostring(message))
  end
  return _G.TU_ORIGINAL_NOTIFY(message, level, opts)
end
