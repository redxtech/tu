local ok, err = xpcall(function()
  assert(vim.fn.executable('pi') == 1, 'pi is not available on the wrapped PATH')

  vim.cmd('Pi')
  vim.wait(500, function()
    return false
  end, 20)

  local session = require('pi.sessions.manager').get()
  assert(session ~= nil, ':Pi did not create a session')
  assert(session.rpc:is_running(), ':Pi did not keep the RPC process running')

  local clipboard = require('img-clip.clipboard')
  clipboard.clip_cmd = 'wl-paste'
  assert(
    clipboard.get_base64_encoded_image() == 'ZmFrZS1wbmctYnl0ZXM=',
    'img-clip could not encode clipboard image data'
  )

  vim.cmd('PiStop')
end, debug.traceback)

if ok then
  vim.cmd('qall!')
else
  io.stderr:write('pi runtime smoke test failed: ' .. err .. '\n')
  vim.cmd('cquit 1')
end
