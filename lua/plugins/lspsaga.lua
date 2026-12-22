-- ============================================================
-- Lspsaga Configuration
-- ============================================================

return {
    "nvimdev/lspsaga.nvim",
    event = "LspAttach",
    dependencies = {
        "nvim-treesitter/nvim-treesitter",
        "nvim-tree/nvim-web-devicons",
    },
    config = function()
        require("lspsaga").setup({
            ui = {
                border = "rounded",
                code_action = "💡",
            },
            hover = {
                max_width = 0.6,
                max_height = 0.6,
            },
            lightbulb = {
                enable = false,
            },
            symbol_in_winbar = {
                enable = false,
            },
            rename = {
                auto_save = true,
            },
        })
    end,
}
