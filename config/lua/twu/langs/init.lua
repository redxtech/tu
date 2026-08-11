vim.filetype.add({ extension = { tf = 'terraform' } })

local function server(name, filetypes, config)
  config = config or {}
  config.filetypes = filetypes
  return { name, lsp = config }
end

return {
  server('emmylua_ls', { 'lua' }),
  server('nil_ls', { 'nix' }, {
    settings = {
      ['nil'] = {
        formatting = { command = { 'nixfmt' } },
        nix = { flake = { autoEvalInputs = true } },
      },
    },
  }),
  server('bashls', { 'bash', 'sh' }),
  server('gopls', { 'go', 'gomod', 'gowork', 'gotmpl' }),
  server('expert', { 'elixir', 'eelixir', 'heex' }, { cmd = { 'expert' } }),
  server('marksman', { 'markdown', 'markdown.mdx' }),
  server('dprint', { 'markdown', 'toml' }),
  server('basedpyright', { 'python' }),
  server('ruff', { 'python' }),
  server('biome', { 'javascript', 'javascriptreact', 'json', 'jsonc', 'typescript', 'typescriptreact' }),
  server('cssls', { 'css', 'scss', 'less' }),
  server('eslint', { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'vue', 'svelte' }),
  server('graphql', { 'graphql', 'typescriptreact', 'javascriptreact' }),
  server('html', { 'html', 'templ' }),
  server('jsonls', { 'json', 'jsonc' }),
  server('svelte', { 'svelte' }),
  server('tailwindcss', { 'html', 'css', 'scss', 'javascriptreact', 'typescriptreact', 'svelte', 'vue' }),
  server('terraformls', { 'terraform', 'terraform-vars' }),
  server('tflint', { 'terraform' }),
  server('yamlls', { 'yaml', 'yaml.docker-compose', 'yaml.gitlab' }),
  server('helm_ls', { 'helm' }),
  { import = 'twu.langs.lua' },
  { import = 'twu.langs.python' },
  { import = 'twu.langs.rust' },
  { import = 'twu.langs.web' },
  { import = 'twu.langs.kubernetes' },
}
