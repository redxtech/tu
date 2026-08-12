local function chartoggle(char)
  return {
    char,
    function()
      require('blink.chartoggle').toggle_char_eol(char)
    end,
    mode = { 'n', 'v' },
    desc = 'Toggle ' .. char .. ' at end of line',
  }
end

return {
  {
    'blink.cmp',
    event = 'DeferredUIEnter',
    dep_of = { 'nvim-lspconfig' },
    after = function()
      require('blink.cmp').setup({
        keymap = { preset = 'super-tab' },
        appearance = { nerd_font_variant = 'mono' },
        signature = {
          enabled = true,
          window = { show_documentation = true },
        },
        completion = {
          documentation = { auto_show = true },
          menu = {
            draw = { treesitter = { 'lsp' } },
          },
        },
        sources = {
          default = { 'lsp', 'path', 'snippets', 'buffer' },
          providers = {
            path = { score_offset = 50 },
            lsp = { score_offset = 40 },
          },
        },
      })
    end,
  },
  {
    'blink.pairs',
    event = 'DeferredUIEnter',
    after = function()
      require('blink.pairs').setup({
        mappings = { enabled = true },
        highlights = {
          enabled = true,
          groups = {
            'RainbowCyan',
            'RainbowGreen',
            'RainbowPink',
            'RainbowOrange',
          },
        },
      })
    end,
  },
  {
    'blink.indent',
    event = 'DeferredUIEnter',
    after = function()
      require('blink.indent').setup({})
    end,
  },
  {
    'nvim-snippets',
    dep_of = { 'blink.nvim' },
    after = function()
      require('snippets').setup({ create_cmp_source = false, friendly_snippets = true })
    end,
  },
  {
    'blink.nvim',
    lazy = false,
    dep_of = { 'neovim-project' },
    keys = {
      chartoggle(';'),
      chartoggle(','),
      { '<C-e>', '<cmd>BlinkTree reveal<cr>', desc = 'Reveal current file in tree' },
      { '<leader>E', '<cmd>BlinkTree toggle<cr>', desc = 'Toggle file tree' },
      { '<leader>e', '<cmd>BlinkTree toggle-focus<cr>', desc = 'Toggle file tree focus' },
    },
    after = function()
      require('blink').setup({
        chartoggle = { enabled = true },
        cmp = { enabled = false },
        tree = {
          enabled = true,
          hidden_by_default = true,
          hide_dotfiles = false,
          hide = { '.github' },
          never_show = {
            '.git',
            '.cache',
            '.direnv',
            '.devenv',
            '.pytest_cache',
            '.ruff_cache',
            '.venv',
            '__pycache__',
            'node_modules',
          },
        },
      })
    end,
  },
}
