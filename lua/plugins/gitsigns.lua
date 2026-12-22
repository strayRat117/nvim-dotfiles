-- ============================================================
-- Gitsigns Configuration
-- ============================================================

return {
    {
        "lewis6991/gitsigns.nvim",
        opts = {
            signs = {
                add = { text = "+" },
                change = { text = "~" },
                delete = { text = "_" },
                topdelete = { text = "‾" },
                changedelete = { text = "~" },
            },
            on_attach = function(bufnr)
                require("keymaps").gitsigns(bufnr)
            end,
        },
    },
}
