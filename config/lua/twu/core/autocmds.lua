local autocmd = vim.api.nvim_create_autocmd

local general = vim.api.nvim_create_augroup('TwuGeneral', { clear = true })

autocmd({ 'FocusGained', 'TermClose', 'TermLeave' }, {
  group = general,
  command = 'checktime',
})

autocmd('TextYankPost', {
  group = general,
  callback = function()
    vim.highlight.on_yank()
  end,
})

autocmd('BufReadPost', {
  group = general,
  callback = function(event)
    if vim.bo[event.buf].filetype == 'gitcommit' then
      return
    end

    local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
    local line_count = vim.api.nvim_buf_line_count(event.buf)
    if mark[1] > 0 and mark[1] <= line_count then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

autocmd('FileType', {
  group = general,
  pattern = {
    'AvanteAsk',
    'AvanteInput',
    'blink-tree',
    'checkhealth',
    'git',
    'gitsigns-blame',
    'help',
    'lspinfo',
    'man',
    'NeogitStatus',
    'notify',
    'PlenaryTestPopup',
    'qf',
    'query',
    'spectre_panel',
    'startuptime',
    'toggleterm',
    'Trouble',
    'tsplayground',
  },
  callback = function(event)
    vim.keymap.set('n', 'q', '<cmd>close<cr>', {
      buffer = event.buf,
      silent = true,
      nowait = true,
      desc = 'Close window',
    })
  end,
})

autocmd('FileType', {
  group = general,
  callback = function()
    vim.opt_local.formatoptions:remove({ 'c', 'r', 'o' })
  end,
})
