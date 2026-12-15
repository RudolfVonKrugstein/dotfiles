-- gleam-lookup.nvim: search functions/types on Gloogle and Gleam packages.
vim.pack.add({ "https://github.com/RudolfVonKrugstein/gleam-lookup.nvim" })

-- Uses the word under the cursor, or the selection in visual mode.
-- Not on <leader>gl as the README suggests, since that is the git log.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "gleam",
  callback = function(args)
    vim.keymap.set(
      { "n", "x" },
      "<leader>cg",
      ":GleamLookup<CR>",
      { buffer = args.buf, desc = "Gleam: look up on Gloogle" }
    )
    vim.keymap.set(
      { "n", "x" },
      "<leader>cp",
      ":GleamPackages<CR>",
      { buffer = args.buf, desc = "Gleam: search packages" }
    )
  end,
})
