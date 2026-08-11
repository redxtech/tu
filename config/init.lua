vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'
vim.g.twu_config_loaded = true

vim.loader.enable()

require('twu.core.options')
require('twu.core.autocmds')
require('twu.core.keymaps')

---@type lzextras | lze
local lze = setmetatable(require('lze'), getmetatable(require('lzextras')))
lze.register_handlers(lze.lsp)
lze.h.lsp.set_ft_fallback(function(name)
  error('twu: no filetypes configured for LSP ' .. name)
end)

lze.load({
  { import = 'twu.core' },
  { import = 'twu.bufferline' },
  { import = 'twu.statusline' },
  { import = 'twu.git' },
  { import = 'twu.langs' },
  { import = 'twu.utils' },
  { import = 'twu.debug' },
  { import = 'twu.ai' },
})
