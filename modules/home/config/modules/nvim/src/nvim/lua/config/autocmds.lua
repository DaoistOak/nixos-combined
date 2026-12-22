-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed by
-- `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Treesitter highlighting is enabled in lua/plugins/treesitter.lua, so nothing
-- stops it here. Classic syntax highlighting is left off for treesitter-managed
-- filetypes.

-- .pl is ambiguous (Perl vs Prolog). Neovim has no built-in mapping, so detect
-- Prolog by content: :- directives are Prolog-specific and Perl doesn't use
-- them. Sets filetype to prolog so runner.lua's Prolog branch fires on
-- <leader>rr; without a :- the file falls through to cook's Perl handler.
vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
  group = vim.api.nvim_create_augroup("prolog_filetype", { clear = true }),
  pattern = "*.pl",
  callback = function(args)
    local buf = args.buf
    if not vim.api.nvim_buf_is_valid(buf) then
      return
    end
    local ok, lines = pcall(vim.api.nvim_buf_get_lines, buf, 0, 50, false)
    if not ok then
      return
    end
    for _, line in ipairs(lines) do
      if line:match("^%s*:-") then
        vim.bo[buf].filetype = "prolog"
        return
      end
    end
  end,
})
