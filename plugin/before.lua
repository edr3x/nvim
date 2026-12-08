vim.pack.add({ "gh:bloznelis/before.nvim" })

local before = require("before")
before.setup({ history_size = 30 })

vim.keymap.set("n", "gh", before.jump_to_last_edit, { desc = "Jump to last edit" })
vim.keymap.set("n", "gl", before.jump_to_next_edit, { desc = "Jump to next edit" })
