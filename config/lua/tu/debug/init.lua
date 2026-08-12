-- The upstream debug category currently enables nvim-dap while keeping
-- debugmaster disabled. Adapters are project-specific; gdb, lldb, and debugpy
-- are available in the wrapped PATH for local configurations.
return {
  { 'nvim-dap', on_require = { 'dap' } },
}
