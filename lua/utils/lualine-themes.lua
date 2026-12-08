local M = {}

M.transparent = function()
    vim.api.nvim_create_autocmd({ "UIEnter", "ColorScheme" }, {
        callback = function()
            vim.api.nvim_set_hl(0, "StatusLine", { bg = "NONE" })
        end,
    })

    local fg, dim, orange, highlight = "#B0BEC5", "#3e445e", "#e78a4e", "#89DDFF"

    local active = {
        a = { fg = highlight, bg = "NONE", gui = "bold" },
        b = { fg = orange, bg = "NONE" },
        c = { fg = fg, bg = "NONE" },
    }

    return {
        normal = active,
        insert = active,
        visual = active,
        replace = active,
        command = active,
        inactive = {
            a = { fg = dim, bg = "NONE", gui = "bold" },
            b = { fg = dim, bg = "NONE" },
            c = { fg = dim, bg = "NONE" },
        },
    }
end

return M
