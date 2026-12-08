vim.api.nvim_create_autocmd("TextYankPost", {
    callback = function()
        vim.hl.on_yank({ higroup = "IncSearch", timeout = 200 })
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    desc = "Don't continue comments on new lines",
    callback = function()
        vim.opt_local.formatoptions:remove({ "r", "o" })
    end,
})
