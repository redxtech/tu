local tab_options = { expandtab = false }
local space_options = {
  expandtab = true,
  tabstop = 'detected',
  softtabstop = 'detected',
  shiftwidth = 'detected',
}

local function apply_indentation(bufnr, indentation)
  local options = indentation == 'tabs' and tab_options or space_options
  for name, value in pairs(options) do
    vim.bo[bufnr][name] = value == 'detected' and indentation or value
  end
end

local function greatest_common_divisor(left, right)
  while right ~= 0 do
    left, right = right, left % right
  end
  return left
end

local function simple_indentation(lines)
  local tab_lines = 0
  local space_lines = 0
  local space_width

  for _, line in ipairs(lines) do
    if line:match('^\t') then
      tab_lines = tab_lines + 1
    else
      local spaces = line:match('^( +)')
      if spaces then
        space_lines = space_lines + 1
        space_width = space_width and greatest_common_divisor(space_width, #spaces) or #spaces
      end
    end
  end

  if space_lines > tab_lines then
    return space_width
  end
  if tab_lines > 0 then
    return 'tabs'
  end
end

local function project_root(path)
  local directory = vim.fs.dirname(path)
  local git = vim.fs.find('.git', { path = directory, upward = true })[1]
  if git then
    return vim.fs.dirname(git)
  end

  local cwd = vim.fn.getcwd()
  if vim.fs.relpath(cwd, path) then
    return cwd
  end

  return directory
end

local function neighboring_lines(path)
  local extension = vim.fn.fnamemodify(path, ':e')
  if extension == '' then
    return {}
  end

  local lines = {}
  local directory = vim.fs.dirname(path)
  local root = project_root(path)
  local files_checked = 0

  while directory and files_checked < 8 do
    for name, kind in vim.fs.dir(directory) do
      local candidate = vim.fs.joinpath(directory, name)
      if
        kind == 'file'
        and candidate ~= path
        and vim.fn.filereadable(candidate) == 1
        and vim.fn.fnamemodify(name, ':e') == extension
      then
        vim.list_extend(lines, vim.fn.readfile(candidate, '', 1028 - #lines))
        files_checked = files_checked + 1
        if files_checked >= 8 or #lines >= 1028 then
          return lines
        end
      end
    end

    if directory == root then
      break
    end
    directory = vim.fs.dirname(directory)
  end

  return lines
end

local function infer_project_indentation(bufnr)
  if not vim.api.nvim_buf_is_valid(bufnr) or vim.bo[bufnr].buftype ~= '' then
    return
  end

  local editorconfig = vim.b[bufnr].editorconfig
  if editorconfig and (editorconfig.indent_style or editorconfig.indent_size or editorconfig.tab_width) then
    return
  end

  local guess_indent = require('guess-indent')
  local current_lines = vim.api.nvim_buf_get_lines(bufnr, 0, 1028, false)
  local current_indentation = guess_indent.guess_from_buffer(bufnr) or simple_indentation(current_lines)
  if current_indentation then
    apply_indentation(bufnr, current_indentation)
    return
  end

  local path = vim.api.nvim_buf_get_name(bufnr)
  local lines = path ~= '' and neighboring_lines(path) or {}
  local indentation
  if #lines > 0 then
    local neighbor = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(neighbor, 0, -1, false, lines)
    indentation = vim.api.nvim_buf_call(bufnr, function()
      return guess_indent.guess_from_buffer(neighbor)
    end) or simple_indentation(lines)
    vim.api.nvim_buf_delete(neighbor, { force = true })
  end

  apply_indentation(bufnr, indentation or 'tabs')
end

return {
  {
    'guess-indent.nvim',
    lazy = false,
    after = function()
      require('guess-indent').setup({
        on_tab_options = tab_options,
        on_space_options = space_options,
      })

      vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufNewFile' }, {
        group = vim.api.nvim_create_augroup('TuProjectIndentation', { clear = true }),
        callback = function(event)
          infer_project_indentation(event.buf)
        end,
      })
    end,
  },
  {
    'tabs-vs-spaces.nvim',
    lazy = false,
    after = function()
      require('tabs-vs-spaces').setup({
        indentation = 'auto',
        ignore = { filetypes = { 'dashboard' } },
        standartize_on_save = false,
      })
    end,
  },
}
