vim.pack.add({ "gh:lewis6991/gitsigns.nvim" })

local gs = require("gitsigns")
local icon = require("utils.icons").git

gs.setup({
    preview_config = { border = "rounded" },
    signs = {
        add = { text = icon.Add },
        delete = { text = icon.Remove },
        change = { text = icon.Modified },
        untracked = { text = icon.Untrack },
        topdelete = { text = icon.RemoveAlt },
        changedelete = { text = icon.RemoveAlt },
    },
    on_attach = function(bufnr)
        local vmap = function(keys, func, desc)
            vim.keymap.set("v", keys, function()
                func({ vim.fn.line("."), vim.fn.line("v") })
            end, { buffer = bufnr, desc = "Git: " .. desc })
        end

        vmap("gs", gs.stage_hunk, "Stage/unstage selected") -- on staged lines this unstages
        vmap("gr", gs.reset_hunk, "Reset selected")
    end,
})

local map = function(keys, func, desc)
    vim.keymap.set("n", keys, func, { desc = "Git: " .. desc })
end

map("gn", function()
    gs.nav_hunk("next")
end, "Next hunk")
map("gN", function()
    gs.nav_hunk("prev")
end, "Prev hunk")
map("<leader>gb", gs.blame_line, "Blame line")
map("<leader>gd", gs.preview_hunk_inline, "Preview hunk inline")
map("<leader>gw", gs.toggle_word_diff, "Toggle word diff")
map("<leader>gl", gs.toggle_current_line_blame, "Toggle line blame")
map("<leader>go", "<cmd>Gitsigns<cr>", "Options")
