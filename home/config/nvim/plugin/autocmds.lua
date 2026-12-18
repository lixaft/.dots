local group = vim.api.nvim_create_augroup("lixaft", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function()
    vim.hl.hl_op({ higroup = "Visual" })
  end,
})
