if vim.b.did_indent then
  return
end
vim.b.did_indent = true

vim.bo.indentexpr = "v:lua.require'bgl_indent'.get(v:lnum)"
vim.bo.indentkeys = "o,O,!^F,0=else"
vim.b.undo_indent = "setlocal indentexpr< indentkeys<"
