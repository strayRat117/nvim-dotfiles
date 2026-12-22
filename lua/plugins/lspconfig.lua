-- ============================================================
-- LSP Configuration (native vim.lsp.config / vim.lsp.enable)
-- ============================================================

return {
    -- Lua development helper
    {
        "folke/lazydev.nvim",
        ft = "lua",
        opts = {
            library = {
                { path = "${3rd}/luv/library", words = { "vim%.uv" } },
            },
        },
    },

    -- Main LSP Configuration
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            { "mason-org/mason.nvim", opts = {} },
            "WhoIsSethDaniel/mason-tool-installer.nvim",
            { "j-hui/fidget.nvim", opts = {} },
            "saghen/blink.cmp",
        },
        config = function()
            -- Document highlighting on cursor hold
            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("user-lsp-attach", { clear = true }),
                callback = function(event)
                    local client = vim.lsp.get_client_by_id(event.data.client_id)
                    if
                        not client
                        or not client:supports_method(
                            vim.lsp.protocol.Methods.textDocument_documentHighlight,
                            event.buf
                        )
                    then
                        return
                    end

                    local highlight_augroup = vim.api.nvim_create_augroup("user-lsp-highlight", { clear = false })
                    vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
                        buffer = event.buf,
                        group = highlight_augroup,
                        callback = vim.lsp.buf.document_highlight,
                    })
                    vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
                        buffer = event.buf,
                        group = highlight_augroup,
                        callback = vim.lsp.buf.clear_references,
                    })
                    vim.api.nvim_create_autocmd("LspDetach", {
                        buffer = event.buf,
                        group = highlight_augroup,
                        callback = function()
                            vim.lsp.buf.clear_references()
                            vim.api.nvim_clear_autocmds({ group = highlight_augroup, buffer = event.buf })
                        end,
                    })
                end,
            })

            -- Diagnostic configuration
            vim.diagnostic.config({
                severity_sort = true,
                float = { border = "rounded", source = "if_many" },
                underline = { severity = vim.diagnostic.severity.ERROR },
                signs = vim.g.have_nerd_font and {
                    text = {
                        [vim.diagnostic.severity.ERROR] = "󰅚 ",
                        [vim.diagnostic.severity.WARN] = "󰀪 ",
                        [vim.diagnostic.severity.INFO] = "󰋽 ",
                        [vim.diagnostic.severity.HINT] = "󰌶 ",
                    },
                } or {},
                virtual_text = {
                    source = "if_many",
                    spacing = 2,
                    format = function(diagnostic)
                        return diagnostic.message
                    end,
                },
            })

            -- LSP capabilities
            local capabilities = require("blink.cmp").get_lsp_capabilities()

            -- LSP servers configuration
            local servers = {
                lua_ls = {
                    settings = {
                        Lua = {
                            completion = { callSnippet = "Replace" },
                        },
                    },
                },
                gopls = {},
                pyright = {},
                ruff = {},
            }

            -- Ensure tools are installed (Mason package names differ for some servers)
            local mason_names = {
                lua_ls = "lua-language-server",
            }
            local ensure_installed = {}
            for name in pairs(servers) do
                table.insert(ensure_installed, mason_names[name] or name)
            end
            vim.list_extend(ensure_installed, { "stylua", "yamlfmt", "goimports" })
            require("mason-tool-installer").setup({ ensure_installed = ensure_installed })

            -- Configure and enable servers using Neovim's native LSP API
            for name, server in pairs(servers) do
                server.capabilities = vim.tbl_deep_extend("force", {}, capabilities, server.capabilities or {})
                vim.lsp.config(name, server)
            end

            vim.lsp.enable(vim.tbl_keys(servers))
        end,
    },
}
