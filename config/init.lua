vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'
vim.g.tu_config_loaded = true

vim.loader.enable()

require('tu.core.options')
require('tu.core.autocmds')
require('tu.core.keymaps')

---@type lzextras | lze
local lze = setmetatable(require('lze'), getmetatable(require('lzextras')))
lze.register_handlers(lze.lsp)
lze.h.lsp.set_ft_fallback(function(name)
  error('tu: no filetypes configured for LSP ' .. name)
end)

lze.load({
  { import = 'tu.core' },
  { import = 'tu.bufferline' },
  { import = 'tu.statusline' },
  { import = 'tu.git' },
  { import = 'tu.langs' },
  { import = 'tu.utils' },
  { import = 'tu.debug' },
  { import = 'tu.ai' },
})
