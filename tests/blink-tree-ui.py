import logging
import os
import time

import pynvim

logging.disable(logging.CRITICAL)

package = os.environ["TU_PACKAGE"]
project = os.environ["TU_BLINK_TREE_PROJECT"]
home = os.environ["HOME"]
os.chdir(home)

nvim = pynvim.attach("child", argv=[f"{package}/bin/tu", "--embed"])

try:
    nvim.ui_attach(80, 24, rgb=True)

    deadline = time.monotonic() + 10
    while time.monotonic() < deadline:
        if nvim.eval("exists(':NeovimProjectLoad')") == 2:
            break
        time.sleep(0.05)
    else:
        raise AssertionError("embedded tu did not finish startup")

    nvim.command(f"NeovimProjectLoad {nvim.funcs.fnameescape(project)}")

    deadline = time.monotonic() + 10
    while time.monotonic() < deadline:
        if nvim.exec_lua(
            """
            for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
              if vim.api.nvim_buf_is_loaded(bufnr) and vim.bo[bufnr].filetype == 'blink-tree' then
                return true
              end
            end
            return false
            """
        ):
            break
        time.sleep(0.05)
    else:
        raise AssertionError("BlinkTree did not open after restoring a session with an attached UI")
finally:
    try:
        nvim.ui_detach()
    except Exception:
        pass
    try:
        nvim.command("qall!")
    except Exception:
        pass
    nvim.close()
