local function delete_buffer(force)
  local remove = require('mini.bufremove').delete
  if force or not vim.bo.modified then
    remove(0, force)
    return
  end

  local choice = vim.fn.confirm(('Save changes to %q?'):format(vim.fn.bufname()), '&Yes\n&No\n&Cancel')
  if choice == 1 then
    vim.cmd.write()
    remove(0)
  elseif choice == 2 then
    remove(0, true)
  end
end

return {
  {
    'treesj',
    keys = {
      { 'gm', '<cmd>TSJToggle<cr>', desc = 'Toggle block' },
      { 'gj', '<cmd>TSJJoin<cr>', desc = 'Join block' },
      { 'gp', '<cmd>TSJSplit<cr>', desc = 'Split block' },
    },
    after = function()
      require('treesj').setup({ use_default_keymaps = false, max_join_length = 1000 })
    end,
  },
  {
    'nvim-spectre',
    keys = {
      {
        '<leader>H',
        function()
          require('spectre').toggle()
        end,
        desc = 'Find and replace workspace',
      },
    },
    after = function()
      require('spectre').setup({
        is_insert_mode = true,
        live_update = true,
        lnum_for_results = false,
        highlight = { ui = 'Primary', filename = 'Primary', search = 'DiffDelete', replace = 'DiffAdd' },
      })
    end,
  },
  {
    'mini.nvim',
    lazy = false,
    dep_of = { 'bufferline.nvim' },
    keys = {
      { 'gsa', desc = 'Add surrounding', mode = { 'n', 'v' } },
      { 'gsd', desc = 'Delete surrounding' },
      { 'gsf', desc = 'Find right surrounding' },
      { 'gsF', desc = 'Find left surrounding' },
      { 'gsh', desc = 'Highlight surrounding' },
      { 'gsr', desc = 'Replace surrounding' },
      {
        '<leader>bd',
        function()
          delete_buffer(false)
        end,
        desc = 'Delete buffer',
      },
      {
        '<leader>bD',
        function()
          delete_buffer(true)
        end,
        desc = 'Delete buffer force',
      },
    },
    after = function()
      require('mini.ai').setup({ n_lines = 500 })
      require('mini.cursorword').setup({})
      require('mini.surround').setup({
        n_lines = 50,
        mappings = {
          add = 'gsa',
          delete = 'gsd',
          find = 'gsf',
          find_left = 'gsF',
          highlight = 'gsh',
          replace = 'gsr',
        },
      })
    end,
  },
}
