-- boardgame-lang (.bgl files): tree-sitter grammar and language server.
-- The language server is part of `bgl`, which is installed by hand.

local name = "boardgame-simulator"

-- The installed parser is a copy, so it has to be built again after an update.
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(event)
    if event.data.spec.name == name and event.data.kind == "update" then
      require("nvim-treesitter").install({ "bgl" }, { force = true })
    end
  end,
})

-- The repository is private, so nvim-treesitter can't download the grammar itself.
-- It is not a plugin, so there is nothing to load.
vim.pack.add({
  { src = "git@gitlab.com:narwik-games/boardgame-simulator.git", name = name, version = "main" },
}, { load = function() end })
-- Looked up here and not in the callback, because nvim-treesitter must not be interrupted there
local path = vim.pack.get({ name }, { info = false })[1].path

vim.api.nvim_create_autocmd("User", {
  pattern = "TSUpdate",
  callback = function()
    require("nvim-treesitter.parsers").bgl = {
      install_info = {
        path = path .. "/tree-sitter-bgl",
        queries = "queries",
      },
    }
  end,
})
require("nvim-treesitter").install({ "bgl" })

vim.api.nvim_create_autocmd("FileType", {
  pattern = "bgl",
  callback = function()
    vim.treesitter.start()
    vim.wo[0][0].foldmethod = "expr"
    vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
    vim.wo[0][0].foldlevel = 99
  end,
})

vim.lsp.enable("bgl")
