vim.pack.add({
    "gh:nvimtools/none-ls.nvim",
    "gh:nvim-lua/plenary.nvim",
})

local nls = require("null-ls")
nls.setup({
    debug = false,
    sources = {
        nls.builtins.formatting.stylua,
        nls.builtins.diagnostics.yamllint.with({
            args = {
                "-d",
                [[
                                {
                                    extends: relaxed,
                                    rules: {
                                        line-length: disable,
                                        comments-indentation: disable,
                                        indentation: {
                                            spaces: 2
                                        }
                                    }
                                }
                            ]],
                "--format",
                "parsable",
                "-",
            },
        }),
        nls.builtins.formatting.prettierd.with({
            disabled_filetypes = { "markdown", "yaml", "html", "json" },
        }),
        -- json specific config fallback
        nls.builtins.formatting.prettierd.with({
            filetypes = { "json" },
            args = { "--tab-width=4", "--config-precedence=prefer-file", "$FILENAME" },
        }),
        --     command = { "sleek" },
        -- nls.builtins.formatting.sql_formatter.with({
        -- }),
    },
})
