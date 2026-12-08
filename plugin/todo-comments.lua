vim.pack.add({ "gh:folke/todo-comments.nvim" })

local todo = require("todo-comments")
todo.setup()

vim.keymap.set("n", "tn", todo.jump_next, { desc = "Next todo comment" })
vim.keymap.set("n", "tN", todo.jump_prev, { desc = "Prev todo comment" })
vim.keymap.set("n", "<leader>ft", function()
    Snacks.picker.todo_comments()
end, { desc = "Search todo comments" })
