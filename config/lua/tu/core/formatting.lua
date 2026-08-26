local function efm_tool(kind, name)
  return require(('efmls-configs.%ss.%s'):format(kind, name))
end

local function prettier_with_editor_indent()
  -- project config wins; otherwise EFM forwards guess-indent's buffer-local indentation settings.
  local prettier = vim.deepcopy(efm_tool('formatter', 'prettier_d'))
  prettier.formatCommand = prettier.formatCommand .. ' ${--tab-width=tabSize} ${--use-tabs:!insertSpaces}'
  return prettier
end

local function configured_markdownlint()
  local markdownlint = vim.deepcopy(efm_tool('linter', 'markdownlint'))
  -- prompt files intentionally allow formatting that normal markdown files reject.
  markdownlint.lintCommand = table.concat({
    -- MD013: line length, MD047: single-line-per-file
    'rules="MD013 MD047"',
    -- MD041: first-line-heading, MD032: blanks-around-fences, MD009: trailing-spaces
    '[ "$(basename "${INPUT}")" = prompt.md ] && rules="$rules MD041 MD032 MD009"',
    markdownlint.lintCommand .. ' --disable $rules',
  }, '; ')
  return markdownlint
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
      languages.markdown = {
        configured_markdownlint(),
        efm_tool('linter', 'proselint'),
      }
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
        if formatter == 'prettier_d' then
          languages[filetype] = languages[filetype] or {}
          table.insert(languages[filetype], prettier_with_editor_indent())
        else
          set_tools(filetype, 'formatter', { formatter })
        end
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
        markdown = { order = { 'dprint', 'marksman', 'efm' } },
        sh = { exclude = { 'efm' } },
        vue = { order = { 'vtsls', 'tailwindcss', 'eslint', 'efm' }, exclude = { 'vue_ls' } },
      })
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('TuLspFormat', { clear = true }),
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client then
            -- todo: re-enable emmylua after lsp-format stops forwarding internal options to LSP formatting requests.
            if client.name == 'emmylua_ls' then
              return
            end

            local lsp_format = require('lsp-format')
            local filetypes = vim.split(vim.bo[args.buf].filetype, '.', { plain = true, trimempty = true })
            -- lsp-format defaults to BufWritePost; use BufWritePre so the first save includes formatting.
            for _, filetype in ipairs(filetypes) do
              local options = lsp_format.format_options[filetype] or {}
              options.sync = true
              lsp_format.format_options[filetype] = options
            end
            lsp_format.on_attach(client, args.buf)
          end
        end,
      })
    end,
  },
}
