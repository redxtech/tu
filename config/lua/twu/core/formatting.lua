local function efm_tool(kind, name)
  return require(('efmls-configs.%ss.%s'):format(kind, name))
end

return {
  {
    'efmls-configs-nvim',
    lazy = false,
    keys = {
      {
        '<leader>cf',
        function()
          vim.lsp.buf.format({
            filter = function(client)
              return client.name == 'efm'
            end,
          })
        end,
        desc = 'Format',
        mode = { 'n', 'v' },
      },
    },
    after = function()
      local languages = {}
      local function set_tools(filetype, kind, names)
        languages[filetype] = languages[filetype] or {}
        for _, name in ipairs(names) do
          table.insert(languages[filetype], efm_tool(kind, name))
        end
      end

      set_tools('bash', 'linter', { 'shellcheck' })
      set_tools('fish', 'linter', { 'fish' })
      set_tools('json', 'linter', { 'jq' })
      set_tools('proto', 'linter', { 'buf' })
      set_tools('python', 'linter', { 'ruff' })
      set_tools('markdown', 'linter', { 'markdownlint', 'proselint' })
      set_tools('sh', 'linter', { 'shellcheck' })

      set_tools('bash', 'formatter', { 'shfmt' })
      set_tools('elixir', 'formatter', { 'mix' })
      set_tools('fish', 'formatter', { 'fish_indent' })
      set_tools('go', 'formatter', { 'gofmt' })
      set_tools('json', 'formatter', { 'jq' })
      set_tools('lua', 'formatter', { 'stylua' })
      set_tools('markdown', 'formatter', { 'dprint' })
      set_tools('python', 'formatter', { 'ruff', 'ruff_sort' })
      set_tools('rust', 'formatter', { 'rustfmt' })
      set_tools('sh', 'formatter', { 'shellharden', 'shfmt' })
      set_tools('terraform', 'formatter', { 'terraform_fmt' })
      set_tools('terraform-vars', 'formatter', { 'terraform_fmt' })
      set_tools('tf', 'formatter', { 'terraform_fmt' })
      set_tools('toml', 'formatter', { 'taplo' })

      local web = {
        'javascript',
        'javascriptreact',
        'typescript',
        'typescriptreact',
        'css',
        'scss',
        'less',
        'html',
        'json',
        'jsonc',
        'yaml',
        'graphql',
        'svelte',
        'vue',
      }
      local formatter = vim.fn.filereadable(vim.fn.getcwd() .. '/biome.json') == 1 and 'biome' or 'prettier_d'
      for _, filetype in ipairs(web) do
        set_tools(filetype, 'formatter', { formatter })
      end

      vim.lsp.config('efm', {
        cmd = { 'efm-langserver' },
        filetypes = vim.tbl_keys(languages),
        root_markers = { '.git' },
        init_options = { documentFormatting = true, documentRangeFormatting = true },
        settings = { languages = languages },
      })
      vim.lsp.enable('efm')
    end,
  },
  {
    'lsp-format.nvim',
    lazy = false,
    keys = {
      {
        '<leader>uf',
        function()
          require('lsp-format').toggle({ args = '' })
          local state = require('lsp-format').disabled and 'disabled' or 'enabled'
          vim.notify('format on save ' .. state)
        end,
        desc = 'Toggle format on save',
      },
    },
    after = function()
      require('lsp-format').setup({
        html = { exclude = { 'html' } },
        lua = { order = { 'emmylua_ls', 'efm' } },
        markdown = { order = { 'dprint', 'marksman', 'efm' } },
        sh = { exclude = { 'efm' } },
        vue = { order = { 'vtsls', 'tailwindcss', 'eslint', 'efm' }, exclude = { 'vue_ls' } },
      })
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('TwuLspFormat', { clear = true }),
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client then
            require('lsp-format').on_attach(client, args.buf)
          end
        end,
      })
    end,
  },
}
