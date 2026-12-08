vim.pack.add({
    "gh:nvim-lualine/lualine.nvim",
    "gh:nvim-tree/nvim-web-devicons",
})

local icon = require("utils.icons")

local lspStatus = {
    function()
        local names = vim.tbl_map(function(c)
            return c.name
        end, vim.lsp.get_clients({ bufnr = 0 }))
        return #names > 0 and table.concat(names, ", ") or "No LSP"
    end,
    icon = icon.ui.Gear,
    color = { fg = "#d3d3d3" },
}

local buffer = {
    "buffers",
    mode = 0,
    show_filename_only = true,
    show_modified_status = true,
    hide_filename_extension = false,
    symbols = { alternate_file = "" },
    buffers_color = {
        active = { fg = "#d3d3d3" },
        inactive = { fg = "#414141" },
    },
}

local diagnostic = {
    "diagnostics",
    symbols = {
        error = icon.diagnostics.Error,
        warn = icon.diagnostics.Warning,
        info = icon.diagnostics.Information,
        hint = icon.diagnostics.Hint,
    },
    icon = "|",
}

local diff = {
    "diff",
    symbols = {
        added = icon.git.Add,
        modified = icon.git.Modified,
        removed = icon.git.Remove,
    },
}

require("lualine").setup({
    options = {
        icons_enabled = true,
        theme = require("utils.lualine-themes").transparent(),
        component_separators = { left = "", right = "" },
        section_separators = { left = "", right = "" },
        disabled_filetypes = { "snacks_dashboard", "mason" },
        always_divide_middle = true,
        globalstatus = true,
    },
    sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch" },
        lualine_c = { buffer },
        lualine_x = { diff, diagnostic },
        lualine_y = { lspStatus, "filetype", "location" },
        lualine_z = { "progress" },
    },
})
