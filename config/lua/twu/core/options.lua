local opt = vim.opt
local g = vim.g

opt.breakindent = true
opt.cindent = true
opt.clipboard = 'unnamed'
opt.cmdheight = 0
opt.completeopt = { 'menu', 'menuone', 'preview' }
opt.conceallevel = 0
opt.confirm = true
opt.cursorline = true
opt.expandtab = false
opt.foldcolumn = '0'
opt.foldenable = true
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.ignorecase = true
opt.inccommand = 'split'
opt.laststatus = 3
opt.list = true
opt.listchars = { tab = '» ', space = '⋅', trail = '⋅', nbsp = '␣' }
opt.mouse = 'a'
opt.mousemoveevent = true
opt.number = true
opt.pumblend = 0
opt.pumheight = 10
opt.relativenumber = true
opt.scrolloff = 8
opt.shiftwidth = 2
opt.shortmess:append('I')
opt.showmode = false
opt.signcolumn = 'yes'
opt.smartcase = true
opt.smartindent = false
opt.spelllang = { 'en' }
opt.splitbelow = true
opt.splitkeep = 'screen'
opt.splitright = true
opt.tabstop = 2
opt.termguicolors = true
opt.timeoutlen = 300
opt.undofile = true
opt.undolevels = 10000
opt.updatetime = 200
opt.virtualedit = 'block'
opt.wrap = true

opt.fillchars = {
  fold = ' ',
  foldopen = '',
  foldclose = '',
  foldsep = ' ',
  diff = '╱',
  eob = ' ',
  vert = '│',
  horiz = '─',
  horizup = '┴',
  horizdown = '┬',
}

g.lsp_semantic_enabled = 1

if g.neovide then
  opt.clipboard = 'unnamedplus'
  opt.linespace = 0
  g.neovide_opacity = 0.9
  g.neovide_scale_factor = 1.0
  g.neovide_refresh_rate = 288
  g.neovide_cursor_trail_size = 0.1
  g.neovide_cursor_animation_length = 0.05
  g.neovide_scroll_animation_length = 0.1
  g.neovide_font_hinting = 'none'
  g.neovide_font_edging = 'subpixelantialias'
end

-- Parsing the same query repeatedly is surprisingly expensive in large files.
local parse = vim.treesitter.query.parse
local query_cache = {}
vim.treesitter.query.parse = function(lang, query)
  local key = lang .. '-' .. vim.fn.sha256(query)
  if query_cache[key] == nil then
    query_cache[key] = parse(lang, query)
  end
  return query_cache[key]
end
