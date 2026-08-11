vim.api.nvim_create_autocmd({ 'BufNewFile', 'BufRead' }, {
  group = vim.api.nvim_create_augroup('TwuHelmFiles', { clear = true }),
  pattern = { '*/templates/*.yaml', '*/templates/*.tpl', '*.gotmpl', 'helmfile*.yaml' },
  callback = function(event)
    vim.bo[event.buf].filetype = 'helm'
  end,
})

return {
  { 'vim-helm', ft = 'helm' },
}
