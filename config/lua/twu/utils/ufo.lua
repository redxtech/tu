return {
  {
    'nvim-ufo',
    keys = {
      {
        'zR',
        function()
          require('ufo').openAllFolds()
        end,
        desc = 'Open all folds',
      },
      {
        'zM',
        function()
          require('ufo').closeAllFolds()
        end,
        desc = 'Close all folds',
      },
    },
    after = function()
      require('ufo').setup({
        close_fold_kinds_for_ft = { default = {} },
        provider_selector = function()
          return { 'treesitter', 'indent' }
        end,
        fold_virt_text_handler = function(virt_text, line, end_line, width, truncate)
          local result = {}
          local suffix = (' 󰁂 %d '):format(end_line - line)
          local target = width - vim.fn.strdisplaywidth(suffix)
          local current = 0
          for _, chunk in ipairs(virt_text) do
            local text, highlight = chunk[1], chunk[2]
            local chunk_width = vim.fn.strdisplaywidth(text)
            if current + chunk_width < target then
              table.insert(result, chunk)
              current = current + chunk_width
            else
              text = truncate(text, target - current)
              table.insert(result, { text, highlight })
              local actual = vim.fn.strdisplaywidth(text)
              if current + actual < target then
                suffix = suffix .. string.rep(' ', target - current - actual)
              end
              break
            end
          end
          table.insert(result, { suffix, 'MoreMsg' })
          return result
        end,
      })
    end,
  },
}
