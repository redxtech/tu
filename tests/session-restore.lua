local first = vim.fn.fnamemodify(assert(vim.env.TU_FIRST_BUFFER, 'TU_FIRST_BUFFER is not set'), ':p')
local second = vim.fn.fnamemodify(assert(vim.env.TU_SECOND_BUFFER, 'TU_SECOND_BUFFER is not set'), ':p')

vim.defer_fn(function()
  local ok, err = pcall(function()
    assert(vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ':p') == first, 'first session buffer was not restored')

    for _, filename in ipairs({ first, second }) do
      local bufnr = vim.fn.bufnr(filename)
      assert(bufnr > 0 and vim.api.nvim_buf_is_loaded(bufnr), filename .. ' was not restored')
      assert(vim.bo[bufnr].filetype == 'markdown', filename .. ' did not recover its filetype')
      assert(vim.treesitter.highlighter.active[bufnr], filename .. ' did not start Treesitter highlighting')
    end
  end)

  if ok then
    vim.cmd('qall!')
  else
    vim.api.nvim_err_writeln('session restore check failed: ' .. tostring(err))
    vim.cmd('cquit 1')
  end
end, 700)
