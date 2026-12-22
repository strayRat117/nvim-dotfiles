-- ============================================================
-- Treesitter Configuration
-- ============================================================

return {
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        main = "nvim-treesitter.config",
        opts = {
            ensure_installed = {
                "bash", "c", "diff", "go", "gomod", "gotmpl", "html",
                "lua", "luadoc", "markdown", "markdown_inline", "python",
                "query", "vim", "vimdoc",
            },
            auto_install = true,
            highlight = {
                enable = true,
                additional_vim_regex_highlighting = { "ruby" },
            },
            indent = { enable = true, disable = { "ruby" } },
        },
    },
}
