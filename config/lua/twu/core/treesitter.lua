-- Parsers and queries are bundled by Nix; no runtime installation is allowed.
local disabled = { nix = true, python = true, go = true, lua = true }

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('TwuTreesitter', { clear = true }),
  callback = function(event)
    if disabled[vim.bo[event.buf].filetype] then
      return
    end
    pcall(vim.treesitter.start, event.buf)
  end,
})

return {}
