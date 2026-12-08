vim.pack.add({
    "gh:folke/lazydev.nvim",
    "gh:mason-org/mason.nvim",
    "gh:neovim/nvim-lspconfig",
    "gh:edr3x/vim-illuminate",
})

require("lazydev").setup({
    library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
    },
})

require("mason").setup()

require("illuminate").configure({
    delay = 200,
    large_file_cutoff = 2000,
    large_file_overrides = {
        providers = { "lsp" },
    },
})

-- Install tools via mason, then enable every installed LSP
local registry = require("mason-registry")

local ensure_installed = {
    "buf",
    "gopls",
    "stylua",
    "clangd",
    "yamllint",
    "prettierd",
    "rust-analyzer",
    "lua-language-server",
    "typescript-language-server",
    "dockerfile-language-server",
    "tailwindcss-language-server",
}

registry.refresh(function()
    for _, name in ipairs(ensure_installed) do
        local ok, pkg = pcall(registry.get_package, name)
        if ok and not pkg:is_installed() then
            pkg:install()
        end
    end

    local servers = vim.iter(registry.get_installed_packages())
        :map(function(pkg)
            return vim.tbl_get(pkg.spec, "neovim", "lspconfig")
        end)
        :totable()

    vim.lsp.enable(servers)
end)

local icons = require("utils.icons")

---@param client vim.lsp.Client
---@param kind string
local apply_code_action = function(buf, client, kind)
    local res = client:request_sync("textDocument/codeAction", {
        textDocument = vim.lsp.util.make_text_document_params(buf),
        range = {
            start = { line = 0, character = 0 },
            ["end"] = { line = vim.api.nvim_buf_line_count(buf), character = 0 },
        },
        context = { only = { kind }, diagnostics = {} },
    }, 1000, buf)

    for _, action in ipairs(res and res.result or {}) do
        if not action.edit and not action.command and client:supports_method("codeAction/resolve") then
            local resolved = client:request_sync("codeAction/resolve", action, 1000, buf)
            action = resolved and resolved.result or action
        end
        if action.edit then
            vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
        end
        if action.command then
            client:exec_cmd(action.command, { bufnr = buf })
        end
    end
end

vim.diagnostic.config({
    virtual_text = true,
    update_in_insert = true,
    underline = true,
    severity_sort = true,
    float = {
        focusable = true,
        style = "minimal",
        border = "rounded",
        source = true,
        header = "",
        prefix = "",
    },
    signs = {
        text = {
            [vim.diagnostic.severity.HINT] = icons.diagnostics.Hint,
            [vim.diagnostic.severity.INFO] = icons.diagnostics.Information,
            [vim.diagnostic.severity.WARN] = icons.diagnostics.Warning,
            [vim.diagnostic.severity.ERROR] = icons.diagnostics.Error,
        },
    },
})

-- Servers whose formatting is handled by none-ls (stylua / prettierd) instead
local no_format = { ts_ls = true, lua_ls = true }

vim.api.nvim_create_autocmd("LspAttach", {
    desc = "LSP actions",
    callback = function(args)
        local buf = args.buf
        local client = assert(vim.lsp.get_client_by_id(args.data.client_id))

        if no_format[client.name] then
            client.server_capabilities.documentFormattingProvider = false
        end

        -- On save: fix all, organize imports, then format
        vim.api.nvim_create_autocmd("BufWritePre", {
            group = vim.api.nvim_create_augroup(("lsp_on_save_%d_%s"):format(buf, client.name), { clear = true }),
            buffer = buf,
            callback = function()
                if client:is_stopped() then
                    return true -- delete this autocmd
                end

                if client:supports_method("textDocument/codeAction") then
                    apply_code_action(buf, client, "source.fixAll")
                    apply_code_action(buf, client, "source.organizeImports")
                end

                if client:supports_method("textDocument/formatting") then
                    vim.lsp.buf.format({ bufnr = buf, id = client.id })
                end
            end,
        })

        if client:supports_method("textDocument/codeLens") then
            vim.lsp.codelens.enable(true, { bufnr = buf })
        end

        -- Keymaps (K = hover is a builtin default, see `:h lsp-defaults`)
        local map = function(mode, keys, func, desc)
            vim.keymap.set(mode, keys, func, { buffer = buf, desc = "LSP: " .. desc })
        end

        map("n", "<leader>r", vim.lsp.buf.rename, "Rename")
        map("n", "<leader>dr", vim.lsp.buf.references, "References")
        map("n", "<leader>ca", vim.lsp.buf.code_action, "Code action")
        map("n", "<leader>df", vim.lsp.buf.definition, "Goto definition")
        map("n", "<leader>di", vim.lsp.buf.implementation, "Goto implementation")
        map("n", "<leader>ds", "<cmd>vs | lua vim.lsp.buf.definition()<cr>", "Goto definition (v-split)")
        map("n", "<leader>dh", "<cmd>sp | lua vim.lsp.buf.definition()<cr>", "Goto definition (h-split)")
        map("n", "<leader>cl", vim.lsp.codelens.run, "Run codelens")
        map("i", "<M-t>", vim.lsp.buf.signature_help, "Signature help")
        map("n", "<leader>lh", function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
        end, "Toggle inlay hints")

        map("n", "dn", function()
            vim.diagnostic.jump({ count = 1, float = true })
        end, "Next diagnostic")
        map("n", "dN", function()
            vim.diagnostic.jump({ count = -1, float = true })
        end, "Prev diagnostic")
        map("n", "<leader>q", vim.diagnostic.setloclist, "Diagnostics list")
        map("n", "<leader>e", vim.diagnostic.open_float, "Diagnostic float")

        vim.api.nvim_buf_create_user_command(buf, "Fmt", function()
            vim.lsp.buf.format()
        end, { desc = "Format current buffer with LSP" })
    end,
})
