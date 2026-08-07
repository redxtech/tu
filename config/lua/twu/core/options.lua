local opt = vim.opt

opt.breakindent = true
opt.clipboard = 'unnamed'
opt.completeopt = { 'menu', 'menuone', 'noselect' }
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
opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
opt.mouse = 'a'
opt.number = true
opt.pumheight = 10
opt.relativenumber = true
opt.scrolloff = 8
opt.shiftwidth = 2
opt.shortmess:append('I')
opt.showmode = false
opt.signcolumn = 'yes'
opt.smartcase = true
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
