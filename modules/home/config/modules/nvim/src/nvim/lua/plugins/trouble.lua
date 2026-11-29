-- Load trouble.nvim eagerly so its sources (diagnostics, lsp, ...) are registered
-- and on the runtime path before LazyVim's lualine config calls
-- `trouble.statusline(...)`. Otherwise lazy.nvim skips loading it while lualine
-- itself is being configured (Plugin.loading is true), `require("trouble")` falls
-- back to a bare `loadfile`, and `Sources.load()` never sees trouble's own
-- sources, causing `attempt to index local 'source' (a nil value)`.
return {
  {
    "folke/trouble.nvim",
    lazy = false,
  },
}
