-- Neovide (and other GUIs) already externalize cmdline/messages/popupmenu via
-- ext_* UI capabilities. Noice can't replace those and its :checkhealth warns
-- about it, so disable noice entirely when running under such a GUI. In a plain
-- terminal Neovide's g:neovide is unset and noice stays enabled.
return {
  {
    "folke/noice.nvim",
    enabled = not vim.g.neovide,
  },
}
