local main_terminal

local function toggle_terminal()
  if not main_terminal then
    return
  end
  if not main_terminal:is_open() then
    main_terminal:open()
  elseif not main_terminal:is_focused() then
    main_terminal:focus()
    vim.cmd.startinsert()
  else
    vim.cmd.wincmd('p')
  end
end

return {
  {
    'flatten.nvim',
    lazy = false,
    priority = 1001,
    after = function()
      require('flatten').setup({
        hooks = {
          should_block = function(argv)
            return vim.startswith(argv[#argv], '/tmp') or require('flatten').default_should_block(argv)
          end,
        },
        window = { open = 'smart' },
      })
    end,
  },
  {
    'toggleterm.nvim',
    keys = {
      { '<C-\\>', toggle_terminal, desc = 'Focus terminal' },
      { '<leader>t', toggle_terminal, desc = 'Focus terminal' },
    },
    after = function()
      require('toggleterm').setup({
        autochdir = true,
        auto_scroll = false,
        shade_terminals = false,
        start_in_insert = true,
        insert_mappings = true,
        terminal_mappings = true,
        open_mapping = [[<C-\>]],
        on_open = function(term)
          vim.defer_fn(function()
            if term.window and vim.api.nvim_win_is_valid(term.window) then
              vim.wo[term.window].winbar = ''
            end
          end, 0)
        end,
      })
      main_terminal = require('toggleterm.terminal').Terminal:new()
      local opts = { silent = true }
      vim.keymap.set('t', 'jk', [[<C-\><C-n>]], opts)
      vim.keymap.set('t', '<C-h>', [[<Cmd>wincmd h<CR>]], opts)
      vim.keymap.set('t', '<C-j>', [[<Cmd>wincmd j<CR>]], opts)
      vim.keymap.set('t', '<C-k>', [[<Cmd>wincmd k<CR>]], opts)
      vim.keymap.set('t', '<C-l>', [[<Cmd>wincmd l<CR>]], opts)
      vim.keymap.set('t', '<Esc>', [[<C-\><C-n>]], opts)
    end,
  },
}
