vim.pack.add({
    "gh:nvim-lua/plenary.nvim",
    "gh:nvim-flutter/flutter-tools.nvim",
})

require("flutter-tools").setup({
    fvm = true,
})
