-- boardgame-lang, see https://gitlab.com/narwik-games/boardgame-simulator
vim.bo.commentstring = "# %s"
vim.bo.comments = ":#"

-- the language requires exactly two spaces, tabs are errors
vim.bo.expandtab = true
vim.bo.tabstop = 2
vim.bo.shiftwidth = 2
vim.bo.softtabstop = 2

vim.b.undo_ftplugin = "setlocal commentstring< comments< expandtab< tabstop< shiftwidth< softtabstop<"
