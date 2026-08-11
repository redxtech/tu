local function sort_mapping(modifier, mode)
  local prefix = modifier == '' and '' or 'vi' .. modifier .. '<Esc>'
  return { 'go' .. modifier, prefix .. '<cmd>Sort<cr>', desc = 'Sort', silent = true, mode = mode or 'n' }
end

-- moveline.nvim has no lockfile and both NNP and nixpkgs expose only its
-- unbuilt Rust source. These mappings preserve its four operations without a
-- runtime Cargo build or an unpinned vendored dependency graph.
vim.keymap.set('n', '<A-k>', '<cmd>move .-2<cr>==', { desc = 'Move line up' })
vim.keymap.set('n', '<A-j>', '<cmd>move .+1<cr>==', { desc = 'Move line down' })
vim.keymap.set('v', '<A-k>', ":move '<-2<cr>gv=gv", { desc = 'Move block up' })
vim.keymap.set('v', '<A-j>', ":move '>+1<cr>gv=gv", { desc = 'Move block down' })

return {
  { 'nvim-numbertoggle', event = 'UIEnter' },
  { 'tabs-vs-spaces.nvim', event = 'BufReadPost' },
  {
    'oil.nvim',
    keys = { { '-', '<cmd>Oil<cr>', desc = 'Open parent directory' } },
    after = function()
      require('oil').setup({ columns = { 'icon', 'size' }, delete_to_trash = true })
    end,
  },
  { 'scrollofffraction.nvim', event = 'BufEnter' },
  {
    'numb.nvim',
    event = 'CmdlineEnter',
    after = function()
      require('numb').setup({})
    end,
  },
  {
    'nix-reaver.nvim',
    keys = { { '<leader>ur', '<cmd>NixReaver<cr>', desc = 'Update fetchFromGitHub revision and hash' } },
    after = function()
      require('nix-reaver').setup({ fetcherNames = { 'fetchFromGitHub' } })
    end,
  },
  {
    'nix-develop.nvim',
    cmd = { 'NixDevelop', 'NixShell', 'RiffShell' },
  },
  {
    'nvim-silicon',
    cmd = 'Silicon',
    keys = { { 'gss', '<cmd>Silicon<cr>', desc = 'Screenshot code', mode = 'v' } },
    after = function()
      local colors = require('dracula').colors()
      require('nvim-silicon').setup({
        theme = 'Dracula',
        background = colors.menu,
        gobble = true,
        pad_horiz = 40,
        pad_vert = 40,
        tab_width = 2,
        shadow_blur_radius = 15,
        shadow_color = colors.black,
        window_title = function()
          return vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ':~:.')
        end,
      })
    end,
  },
  {
    'url-open',
    cmd = 'URLOpenUnderCursor',
    keys = { { 'gx', '<cmd>URLOpenUnderCursor<cr>', desc = 'Open URL under cursor' } },
    after = function()
      require('url-open').setup({})
    end,
  },
  {
    'sort.nvim',
    keys = {
      sort_mapping('', 'v'),
      sort_mapping('"'),
      sort_mapping("'"),
      sort_mapping('('),
      sort_mapping('['),
      sort_mapping('{'),
      sort_mapping('p'),
    },
    after = function()
      require('sort').setup({})
    end,
  },
  {
    'better-escape.nvim',
    event = 'InsertEnter',
    after = function()
      require('better_escape').setup({})
    end,
  },
  {
    'screenkey.nvim',
    cmd = 'Screenkey',
    keys = { { '<leader>sK', '<cmd>Screenkey<cr>', desc = 'Toggle Screenkey' } },
  },
}
