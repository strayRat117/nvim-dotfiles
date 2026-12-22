-- ============================================================
-- Neovim Keymaps Configuration
-- ============================================================
-- All user-defined keymaps live in this file. Plugin-specific
-- keymaps are created lazily so plugins are only loaded on use.

local keymap = vim.keymap.set
local M = {}

-- ----------------------------------------------------------------
-- General Keymaps
-- ----------------------------------------------------------------

-- Insert mode: exit with jk
keymap("i", "jk", "<ESC>", { desc = "Exit insert mode with jk" })

-- Number increment/decrement
keymap("n", "<leader>+", "<C-a>", { desc = "Increment number" })
keymap("n", "<leader>-", "<C-x>", { desc = "Decrement number" })

-- Window navigation
keymap("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
keymap("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
keymap("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
keymap("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })

-- Clear search highlights
keymap("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlights" })

-- File explorer & buffer list
keymap("n", "<leader>e", "<cmd>Neotree toggle<CR>", { desc = "Toggle NeoTree", silent = true })
keymap("n", "<leader>b", "<cmd>Bufferin<cr>", { desc = "Toggle Bufferin" })

-- Terminal mode: exit with Esc Esc
keymap("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- ----------------------------------------------------------------
-- Formatting Keymaps (conform.nvim)
-- ----------------------------------------------------------------
keymap("", "<leader>f", function()
    require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "[F]ormat buffer" })

-- ----------------------------------------------------------------
-- Telescope Keymaps
-- ----------------------------------------------------------------
local function telescope(name)
    return function()
        require("telescope.builtin")[name]()
    end
end

keymap("n", "<leader>sh", telescope("help_tags"), { desc = "[S]earch [H]elp" })
keymap("n", "<leader>sk", telescope("keymaps"), { desc = "[S]earch [K]eymaps" })
keymap("n", "<leader>sf", telescope("find_files"), { desc = "[S]earch [F]iles" })
keymap("n", "<leader>ss", telescope("builtin"), { desc = "[S]earch [S]elect Telescope" })
keymap("n", "<leader>sw", telescope("grep_string"), { desc = "[S]earch current [W]ord" })
keymap("n", "<leader>sg", telescope("live_grep"), { desc = "[S]earch by [G]rep" })
keymap("n", "<leader>sd", telescope("diagnostics"), { desc = "[S]earch [D]iagnostics" })
keymap("n", "<leader>sr", telescope("resume"), { desc = "[S]earch [R]esume" })
keymap("n", "<leader>s.", telescope("oldfiles"), { desc = "[S]earch Recent Files" })
keymap("n", "<leader><leader>", telescope("buffers"), { desc = "Find existing buffers" })

-- Current buffer fuzzy find
keymap("n", "<leader>/", function()
    require("telescope.builtin").current_buffer_fuzzy_find(require("telescope.themes").get_dropdown({
        winblend = 10,
        previewer = false,
    }))
end, { desc = "[/] Fuzzily search in current buffer" })

-- Live grep in open files
keymap("n", "<leader>s/", function()
    require("telescope.builtin").live_grep({
        grep_open_files = true,
        prompt_title = "Live Grep in Open Files",
    })
end, { desc = "[S]earch [/] in Open Files" })

-- Neovim config files
keymap("n", "<leader>sn", function()
    require("telescope.builtin").find_files({ cwd = vim.fn.stdpath("config") })
end, { desc = "[S]earch [N]eovim files" })

-- ----------------------------------------------------------------
-- LSP Keymaps (buffer-local, created on LspAttach)
-- ----------------------------------------------------------------
local function client_supports_method(client, method, bufnr)
    return client:supports_method(method, bufnr)
end

vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("user-lsp-keymaps", { clear = true }),
    callback = function(event)
        local function map(keys, func, desc, mode)
            mode = mode or "n"
            keymap(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
        end

        -- Native LSP & Telescope navigation
        map("grn", vim.lsp.buf.rename, "[R]e[n]ame")
        map("gra", vim.lsp.buf.code_action, "[G]oto Code [A]ction", { "n", "x" })
        map("grr", function() require("telescope.builtin").lsp_references() end, "[G]oto [R]eferences")
        map("gri", function() require("telescope.builtin").lsp_implementations() end, "[G]oto [I]mplementation")
        map("grd", function() require("telescope.builtin").lsp_definitions() end, "[G]oto [D]efinition")
        map("grD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
        map("gO", function() require("telescope.builtin").lsp_document_symbols() end, "Open Document Symbols")
        map("gW", function() require("telescope.builtin").lsp_dynamic_workspace_symbols() end, "Open Workspace Symbols")
        map("grt", function() require("telescope.builtin").lsp_type_definitions() end, "[G]oto [T]ype Definition")

        -- Lspsaga UI
        map("K", "<cmd>Lspsaga hover_doc<CR>", "Hover documentation")
        map("gd", "<cmd>Lspsaga goto_definition<CR>", "Goto definition")
        map("gr", "<cmd>Lspsaga finder<CR>", "Lspsaga finder")
        map("<leader>rn", "<cmd>Lspsaga rename<CR>", "Rename symbol")
        map("<leader>ca", "<cmd>Lspsaga code_action<CR>", "Code action", { "n", "v" })
        map("[d", "<cmd>Lspsaga diagnostic_jump_prev<CR>", "Previous diagnostic")
        map("]d", "<cmd>Lspsaga diagnostic_jump_next<CR>", "Next diagnostic")

        -- Inlay hints toggle
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
            map("<leader>th", function()
                vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
            end, "[T]oggle Inlay [H]ints")
        end
    end,
})

-- ----------------------------------------------------------------
-- Gitsigns Keymaps (buffer-local, called from gitsigns on_attach)
-- ----------------------------------------------------------------
function M.gitsigns(bufnr)
    local gitsigns = require("gitsigns")

    local function map(mode, l, r, opts)
        opts = opts or {}
        opts.buffer = bufnr
        keymap(mode, l, r, opts)
    end

    -- Navigation
    map("n", "]c", function()
        if vim.wo.diff then
            vim.cmd.normal({ "]c", bang = true })
        else
            gitsigns.nav_hunk("next")
        end
    end, { desc = "Jump to next git [c]hange" })

    map("n", "[c", function()
        if vim.wo.diff then
            vim.cmd.normal({ "[c", bang = true })
        else
            gitsigns.nav_hunk("prev")
        end
    end, { desc = "Jump to previous git [c]hange" })

    -- Actions - Visual mode
    map("v", "<leader>hs", function()
        gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, { desc = "git [s]tage hunk" })
    map("v", "<leader>hr", function()
        gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, { desc = "git [r]eset hunk" })

    -- Actions - Normal mode
    map("n", "<leader>hs", gitsigns.stage_hunk, { desc = "git [s]tage hunk" })
    map("n", "<leader>hr", gitsigns.reset_hunk, { desc = "git [r]eset hunk" })
    map("n", "<leader>hS", gitsigns.stage_buffer, { desc = "git [S]tage buffer" })
    map("n", "<leader>hu", gitsigns.stage_hunk, { desc = "git [u]ndo stage hunk" })
    map("n", "<leader>hR", gitsigns.reset_buffer, { desc = "git [R]eset buffer" })
    map("n", "<leader>hp", gitsigns.preview_hunk, { desc = "git [p]review hunk" })
    map("n", "<leader>hb", gitsigns.blame_line, { desc = "git [b]lame line" })
    map("n", "<leader>hd", gitsigns.diffthis, { desc = "git [d]iff against index" })
    map("n", "<leader>hD", function()
        gitsigns.diffthis("@")
    end, { desc = "git [D]iff against last commit" })

    -- Toggles
    map("n", "<leader>tb", gitsigns.toggle_current_line_blame, { desc = "[T]oggle git show [b]lame line" })
    map("n", "<leader>tD", gitsigns.preview_hunk_inline, { desc = "[T]oggle git show [D]eleted" })
end

-- ----------------------------------------------------------------
-- Autocommands
-- ----------------------------------------------------------------

-- Highlight when yanking (copying) text
vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight when yanking (copying) text",
    group = vim.api.nvim_create_augroup("user-highlight-yank", { clear = true }),
    callback = function()
        vim.hl.on_yank()
    end,
})

-- Restore cursor position when reopening files
vim.api.nvim_create_autocmd("BufReadPost", {
    desc = "Restore cursor position",
    group = vim.api.nvim_create_augroup("user-restore-cursor", { clear = true }),
    pattern = "*",
    callback = function()
        local mark = vim.api.nvim_buf_get_mark(0, '"')
        local lcount = vim.api.nvim_buf_line_count(0)
        if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

return M
