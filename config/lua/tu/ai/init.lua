return {
  {
    'pi.nvim',
    cmd = {
      'Pi',
      'PiAbort',
      'PiAttachImage',
      'PiAttention',
      'PiCompact',
      'PiContinue',
      'PiCycleModel',
      'PiCycleThinking',
      'PiNewSession',
      'PiPasteImage',
      'PiResume',
      'PiSelectModel',
      'PiSelectModelAll',
      'PiSelectThinking',
      'PiSendMention',
      'PiSessionName',
      'PiStop',
      'PiToggleChat',
      'PiToggleDebug',
      'PiToggleLayout',
      'PiToggleStartupDetails',
      'PiToggleThinking',
    },
    on_require = 'pi',
    keys = {
      { '<leader>pp', '<cmd>Pi layout=side<cr>', desc = 'Open Pi (right)' },
      { '<leader>pf', '<cmd>Pi layout=float<cr>', desc = 'Open Pi (float)' },
      { '<leader>pl', '<cmd>PiToggleLayout<cr>', desc = 'Pi: toggle between side & float' },
      { '<leader>pc', '<cmd>PiContinue<cr>', desc = 'Pi: continue last session' },
      { '<leader>pr', '<cmd>PiResume<cr>', desc = 'Pi: resume session from picker' },
      { '<leader>pm', '<cmd>PiSendMention<cr>', desc = 'Pi: mention file/selecton' },
      { '<leader>pa', '<cmd>PiAttention<cr>', desc = 'Pi: open next attention request' },
    },
    after = function()
      local pi = require('pi')
      pi.setup({
        spinner = 'classic',
        show_thinking = true,
        show_startup_details = false,
      })

      -- Buffer-local mappings inside π windows.
      -- Filetypes: "pi-chat-history", "pi-chat-prompt", "pi-chat-attachments".
      local group = vim.api.nvim_create_augroup('pi-keymaps', { clear = true })

      local function map(buf, key, action, modes)
        vim.keymap.set(modes or { 'n', 'i', 'v' }, key, action, { buffer = buf })
      end

      -- Shared across all π windows.
      vim.api.nvim_create_autocmd('FileType', {
        group = group,
        pattern = { 'pi-chat-history', 'pi-chat-prompt', 'pi-chat-attachments' },
        callback = function(event)
          map(event.buf, '<C-q>', '<Cmd>PiToggleChat<CR>')
          map(event.buf, '<M-c>', '<Cmd>PiAbort<CR>')
          map(event.buf, '<C-o>', pi.toggle_history_blocks)
        end,
      })

      -- History window: jump to prompt.
      vim.api.nvim_create_autocmd('FileType', {
        group = group,
        pattern = 'pi-chat-history',
        callback = function(event)
          map(event.buf, '<S-Down>', pi.focus_chat_prompt)
        end,
      })

      -- Prompt window: navigation, scrolling, model & thinking, sessions, attachments.
      vim.api.nvim_create_autocmd('FileType', {
        group = group,
        pattern = 'pi-chat-prompt',
        callback = function(event)
          -- close
          map(event.buf, '<C-d>', '<Cmd>PiToggleChat<CR>')
          -- focus
          map(event.buf, '<S-Up>', pi.focus_chat_history)
          map(event.buf, '<S-Down>', pi.focus_chat_attachments)
          -- scroll history from the prompt
          map(event.buf, '<C-Up>', function()
            pi.scroll_chat_history('up', 2)
          end)
          map(event.buf, '<C-Down>', function()
            pi.scroll_chat_history('down', 2)
          end)
          -- model & thinking
          map(event.buf, '<M-m>', pi.cycle_model)
          map(event.buf, '<M-M>', pi.select_model)
          map(event.buf, '<M-t>', pi.cycle_thinking_level)
          map(event.buf, '<M-T>', pi.select_thinking_level)
          -- sessions & context
          map(event.buf, '<M-n>', pi.new_session)
          map(event.buf, '<M-x>', pi.compact)
          -- attachments
          map(event.buf, '<C-v>', pi.paste_image)
        end,
      })

      -- Attachments window: jump back to prompt, paste image.
      vim.api.nvim_create_autocmd('FileType', {
        group = group,
        pattern = 'pi-chat-attachments',
        callback = function(event)
          map(event.buf, '<S-Up>', pi.focus_chat_prompt)
          map(event.buf, '<C-v>', pi.paste_image)
        end,
      })
    end,
  },
  {
    'supermaven-nvim',
    event = 'InsertEnter',
    after = function()
      require('supermaven-nvim').setup({
        keymaps = {
          accept_suggestion = '<M-i>',
          clear_suggestion = '<M-x>',
          accept_word = '<M-w>',
        },
        ignore_filetypes = { NeogitCommitMessage = true },
        color = { suggestion_color = '#585b70' },
        log_level = 'off',
      })
    end,
  },
}
