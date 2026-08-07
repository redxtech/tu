local function map(mode, lhs, rhs, opts)
  opts = opts or {}
  opts.silent = opts.silent ~= false
  vim.keymap.set(mode, lhs, rhs, opts)
end

map({ 'n', 'v' }, '<leader>fs', '<cmd>write<cr>', { desc = 'Save file' })
map({ 'i', 'n', 'v', 's' }, '<C-s>', '<cmd>write<cr><esc>', { desc = 'Save file' })
map('n', '<leader>-', '<cmd>split<cr>', { desc = 'Split below' })
map('n', '<leader>|', '<cmd>vsplit<cr>', { desc = 'Split right' })
map('n', '<leader>h', '<cmd>nohlsearch<cr>', { desc = 'Clear search highlight' })

map({ 'n', 'x' }, 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, desc = 'Down' })
map({ 'n', 'x' }, 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, desc = 'Up' })
map('n', '<C-h>', '<C-w>h', { desc = 'Window left' })
map('n', '<C-j>', '<C-w>j', { desc = 'Window down' })
map('n', '<C-k>', '<C-w>k', { desc = 'Window up' })
map('n', '<C-l>', '<C-w>l', { desc = 'Window right' })

map('n', '<S-h>', '<cmd>bprevious<cr>', { desc = 'Previous buffer' })
map('n', '<S-l>', '<cmd>bnext<cr>', { desc = 'Next buffer' })
map('n', '[b', '<cmd>bprevious<cr>', { desc = 'Previous buffer' })
map('n', ']b', '<cmd>bnext<cr>', { desc = 'Next buffer' })
map('n', '<leader>bb', '<cmd>buffer #<cr>', { desc = 'Other buffer' })
map('n', '<leader>bd', '<cmd>bdelete<cr>', { desc = 'Delete buffer' })

map('n', 'n', "'Nn'[v:searchforward].'zv'", { expr = true, desc = 'Next result' })
map('n', 'N', "'nN'[v:searchforward].'zv'", { expr = true, desc = 'Previous result' })
map('n', '<leader>qq', '<cmd>qall<cr>', { desc = 'Quit all' })
map('n', '<leader>qQ', '<cmd>qall!<cr>', { desc = 'Force quit all' })
map('n', '<leader>uw', '<cmd>set wrap!<cr>', { desc = 'Toggle wrapping' })
map('n', '<leader>nr', '<cmd>set relativenumber!<cr>', { desc = 'Toggle relative numbers' })

map('n', '<leader>cd', vim.diagnostic.open_float, { desc = 'Line diagnostics' })
map('n', ']d', function()
  vim.diagnostic.jump({ count = 1, float = true })
end, { desc = 'Next diagnostic' })
map('n', '[d', function()
  vim.diagnostic.jump({ count = -1, float = true })
end, { desc = 'Previous diagnostic' })

map({ 'n', 'v' }, '<leader>p', '"+p', { desc = 'Paste from clipboard' })
map({ 'n', 'v' }, '<leader>P', '"+P', { desc = 'Paste before from clipboard' })
map('v', '<leader>y', '"+y', { desc = 'Yank to clipboard' })

map('v', '<leader>Y', function()
  local curl = require('plenary.curl')
  local strings = require('plenary.strings')
  local extensions = {
    bash = 'sh',
    c = 'c',
    cpp = 'cpp',
    css = 'css',
    go = 'go',
    html = 'html',
    javascript = 'js',
    javascriptreact = 'jsx',
    json = 'json',
    lua = 'lua',
    markdown = 'md',
    nix = 'nix',
    python = 'py',
    rust = 'rs',
    sh = 'sh',
    toml = 'toml',
    typescript = 'ts',
    typescriptreact = 'tsx',
    yaml = 'yaml',
  }

  vim.cmd.normal({ '"zy', bang = true })
  local selected = strings.dedent(vim.fn.getreg('z'))
  local extension = extensions[vim.bo.filetype] or 'txt'

  curl.post('https://paste.super.fish/', {
    body = selected,
    raw = { '--max-time', '5' },
    callback = function(response)
      vim.schedule(function()
        if response.status >= 200 and response.status < 400 and response.body then
          local url = 'https://paste.super.fish' .. vim.trim(response.body) .. '.' .. extension
          vim.fn.setreg('+', url)
          vim.notify('Paste URL copied to the clipboard')
        else
          vim.notify('Failed to upload selection to paste.super.fish', vim.log.levels.ERROR)
        end
      end)
    end,
    on_error = function(error)
      local message = type(error) == 'table' and error.message or tostring(error)
      vim.schedule(function()
        vim.notify('Failed to upload selection to paste.super.fish: ' .. message, vim.log.levels.ERROR)
      end)
    end,
  })
end, { desc = 'Upload selection to paste.super.fish' })
