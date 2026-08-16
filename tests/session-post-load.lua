local target = assert(vim.env.TU_SESSION_POST_LOAD_FILE, 'TU_SESSION_POST_LOAD_FILE is not set')
local bufnr = vim.fn.bufnr(target)
assert(bufnr >= 0 and vim.api.nvim_buf_is_loaded(bufnr), target .. ' was not loaded')

local filetype_events = 0
local group = vim.api.nvim_create_augroup('TuSessionPostLoadTest', { clear = true })
vim.api.nvim_create_autocmd('FileType', {
  buffer = bufnr,
  group = group,
  callback = function()
    filetype_events = filetype_events + 1
  end,
})

vim.api.nvim_exec_autocmds('User', { pattern = 'SessionLoadPost' })
vim.api.nvim_exec_autocmds('User', { pattern = 'SessionLoadPost' })

vim.defer_fn(function()
  local ok, err = pcall(function()
    assert(filetype_events == 1, ('post-load work ran %d times instead of once'):format(filetype_events))
  end)

  if ok then
    vim.cmd('qall!')
  else
    vim.api.nvim_err_writeln('session post-load check failed: ' .. tostring(err))
    vim.cmd('cquit 1')
  end
end, 100)
