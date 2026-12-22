-- ============================================================
-- Headless bootstrap for Mason tools and Treesitter parsers
-- Run from scripts/bootstrap.sh or directly:
--   nvim --headless -c "luafile scripts/bootstrap.lua" -c "qa!"
-- ============================================================

local failed = false

local mason_packages = {
    "lua-language-server",
    "stylua",
    "yamlfmt",
    "gopls",
    "pyright",
    "ruff",
    "goimports",
    "gofumpt",
}

local ok_registry, registry = pcall(require, "mason-registry")
if not ok_registry then
    print("[bootstrap] Mason registry unavailable")
    vim.cmd("cq 1")
end

for _, name in ipairs(mason_packages) do
    local ok_pkg, pkg = pcall(registry.get_package, name)
    if not ok_pkg then
        print("[bootstrap] unknown Mason package: " .. name)
        failed = true
    elseif pkg:is_installed() then
        print("[bootstrap] Mason package already installed: " .. name)
    else
        print("[bootstrap] Installing Mason package: " .. name)
        local done, success, err = false, nil, nil
        pkg:install({}, function(ok_install, install_err)
            done, success, err = true, ok_install, install_err
        end)
        if not vim.wait(600000, function()
            return done
        end, 100) then
            print("[bootstrap] Timeout installing Mason package: " .. name)
            failed = true
        elseif not success then
            print("[bootstrap] Failed to install " .. name .. ": " .. vim.inspect(err))
            failed = true
        end
    end
end

local treesitter_languages = {
    "bash",
    "c",
    "diff",
    "go",
    "gomod",
    "gotmpl",
    "html",
    "lua",
    "luadoc",
    "markdown",
    "markdown_inline",
    "python",
    "query",
    "vim",
    "vimdoc",
}

local ok_ts, treesitter = pcall(require, "nvim-treesitter")
if not ok_ts then
    print("[bootstrap] nvim-treesitter unavailable")
    failed = true
else
    local installed = treesitter.get_installed()
    local missing = {}
    for _, lang in ipairs(treesitter_languages) do
        if not vim.tbl_contains(installed, lang) then
            table.insert(missing, lang)
        end
    end

    if #missing == 0 then
        print("[bootstrap] Treesitter parsers already installed")
    else
        print("[bootstrap] Installing Treesitter parsers: " .. table.concat(missing, ", "))
        local ok_install, err = treesitter.install(missing):wait(600000)
        if not ok_install then
            print("[bootstrap] Treesitter install failed: " .. vim.inspect(err))
            failed = true
        end
    end
end

if failed then
    vim.cmd("cq 1")
end
