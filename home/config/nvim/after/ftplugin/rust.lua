local flake = require("flake")

-- Treesitter.
vim.treesitter.start()

-- LSP.
flake.lsp.start("rust_analyzer")
flake.lsp.start("typos_lsp")
