# Neovim Configuration

一个模块化、易于扩展的 Neovim 配置，基于 [lazy.nvim](https://github.com/folke/lazy.nvim) 插件管理器，使用 Neovim 原生的 `vim.lsp.config` / `vim.lsp.enable` 管理 LSP。

## 目录

- [快速开始](#快速开始)
  - [要求](#要求)
  - [安装](#安装)
  - [环境依赖脚本](#环境依赖脚本)
- [目录结构](#目录结构)
- [核心功能](#核心功能)
- [如何使用](#如何使用)
  - [基础操作](#基础操作)
- [扩展配置](#扩展配置)
  - [添加新插件](#添加新插件)
  - [添加 LSP 服务器](#添加-lsp-服务器)
  - [配置 LSP](#配置-lsp)
  - [添加代码格式化工具](#添加代码格式化工具)
  - [自定义快捷键](#自定义快捷键)
  - [修改编辑器选项](#修改编辑器选项)
- [故障排除](#故障排除)

## 快速开始

### 要求

- Neovim >= 0.11.0（使用原生 `vim.lsp.enable`）
- Git
- `curl`、`tar`
- C 编译器与 `tree-sitter` CLI（用于编译 Treesitter parser）
- Nerd Font（推荐，用于显示图标）
- `make` 或 `gmake`（用于编译 telescope-fzf-native）
- Go 与 Python 开发工具链会由环境脚本安装/检查

### 安装

1. 备份现有配置（如有）：
```bash
mv ~/.config/nvim ~/.config/nvim.backup
```

2. 克隆配置：
```bash
git clone <your-repo-url> ~/.config/nvim
```

3. 安装/检查外部依赖（无需 sudo）：
```bash
cd ~/.config/nvim
./scripts/bootstrap.sh
```

4. 启动 Neovim：
```bash
nvim
```

Lazy.nvim 会自动安装所有插件。首次启动后等待插件和 Treesitter parser 安装完成，必要时重启 Neovim。

### 环境依赖脚本

`scripts/bootstrap.sh` 负责在用户目录内准备配置依赖，可重复执行，已存在的工具会跳过：

- **Go**：安装到 `~/.local/go`，并软链 `go` / `gofmt` 到 `~/.local/bin`
  - 可用 `GO_VERSION=1.27.5 ./scripts/bootstrap.sh` 指定版本
- **npm 与 Node provider**：如果缺少 npm，则通过 pnpm 安装；npm prefix 设为 `~/.local`，并安装全局 `neovim` npm 包
- **Python provider**：在 `~/.local/share/nvim/venv` 创建独立 venv 并安装 `pynvim`
- **tree-sitter-cli**：缺失时通过 npm 或 cargo 安装
- **Mason 工具**：`lua-language-server`、`stylua`、`yamlfmt`、`gopls`、`pyright`、`ruff`、`goimports`、`gofumpt`
- **Treesitter parser**：`bash`、`c`、`diff`、`go`、`gomod`、`gotmpl`、`html`、`lua`、`luadoc`、`markdown`、`markdown_inline`、`python`、`query`、`vim`、`vimdoc`

其中 Mason 工具与 Treesitter parser 的安装在 `scripts/bootstrap.lua` 中完成。

## 目录结构

```
~/.config/nvim/
├── init.lua                 # 入口文件
├── lazy-lock.json           # 插件版本锁定
├── lua/
│   ├── options.lua          # 编辑器选项、Provider、filetype 设置
│   ├── keymaps.lua          # 所有自定义快捷键（统一位置）
│   ├── lazy-bootstrap.lua   # lazy.nvim 引导
│   ├── lazy-plugins.lua     # 插件列表
│   └── plugins/             # 插件配置目录
│       ├── alpha.lua        # 启动页
│       ├── blink-cmp.lua    # 自动补全
│       ├── bufferin.lua     # Buffer 切换面板
│       ├── bufferline.lua   # 标签栏
│       ├── colorful-menu.lua # 补全菜单配色
│       ├── conform.lua      # 代码格式化
│       ├── gitsigns.lua     # Git 集成
│       ├── indent_line.lua  # 缩进参考线
│       ├── lspconfig.lua    # 原生 LSP 配置 + Mason 工具安装
│       ├── lspsaga.lua      # LSP UI 增强
│       ├── mini.lua         # 工具集合
│       ├── neo-tree.lua     # 文件树
│       ├── noice.lua        # UI 美化
│       ├── telescope.lua    # 模糊搜索
│       ├── treesitter.lua   # 语法高亮
│       ├── wakatime.lua     # 时间追踪
│       └── which-key.lua    # 快捷键提示
├── scripts/
│   ├── bootstrap.sh         # 用户级环境依赖安装脚本
│   └── bootstrap.lua        # Mason / Treesitter headless 安装逻辑
└── README.md
```

## 核心功能

- **🎨 主题**: Gruvbox（默认）、Kanagawa、Solarized Osaka
- **📁 文件管理**: Neo-tree 文件浏览器 + Telescope 模糊搜索
- **🔍 智能搜索**: Telescope 支持文件、文本、符号搜索
- **⚡ LSP 支持**: 原生 `vim.lsp.config` / `vim.lsp.enable` + Mason 自动安装
- **🐹 Go 支持**: `gopls`、`goimports`、`gofumpt` + Treesitter `go`/`gomod`/`gotmpl`
- **🐍 Python 支持**: `pyright` + `ruff`（LSP/格式化）+ Treesitter `python`
- **📝 自动补全**: Blink.cmp 提供快速补全体验
- **🎭 语法高亮**: Treesitter 提供精确的语法解析
- **🔧 代码格式化**: Conform.nvim 保存时自动格式化
- **📊 Git 集成**: Gitsigns 显示代码变更
- **⌨️ 快捷键提示**: Which-key 显示可用快捷键

## 如何使用

### 基础操作

#### 文件与搜索

| 快捷键 | 功能 |
|--------|------|
| `<leader>e` | 打开/关闭文件树 |
| `<leader>b` | 打开 Buffer 列表 |
| `<leader><leader>` | 查找已打开的 Buffer |
| `<leader>sf` | 搜索文件 |
| `<leader>sg` | 全局文本搜索 |
| `<leader>sw` | 搜索当前光标下的单词 |
| `<leader>sd` | 搜索诊断信息 |
| `<leader>sh` | 搜索帮助文档 |
| `<leader>sk` | 搜索快捷键 |
| `<leader>sr` | 恢复上次搜索 |
| `<leader>s.` | 最近打开的文件 |
| `<leader>/` | 在当前缓冲区中搜索 |
| `<leader>s/` | 在已打开文件中实时搜索 |
| `<leader>sn` | 搜索 Neovim 配置文件 |

#### 窗口与编辑

| 快捷键 | 功能 |
|--------|------|
| `<Ctrl-h/j/k/l>` | 在窗口间移动 |
| `jk` | 插入模式下退出到普通模式 |
| `<Esc>` | 清除搜索高亮 |
| `<leader>+` / `<leader>-` | 增加/减少数字 |
| `<leader>f` | 格式化当前缓冲区 |

#### LSP 操作

| 快捷键 | 功能 |
|--------|------|
| `gd` | 跳转到定义 |
| `gr` | Lspsaga finder（查找引用/定义等） |
| `K` | 显示文档 |
| `grn` | 重命名符号 |
| `gra` | 代码操作（Normal/Visual） |
| `grr` | Telescope 查找引用 |
| `gri` | Telescope 查找实现 |
| `grd` | Telescope 查找定义 |
| `grD` | 跳转到声明 |
| `gO` / `gW` | 文档符号 / 工作区符号 |
| `grt` | 类型定义 |
| `<leader>rn` | Lspsaga 重命名 |
| `<leader>ca` | Lspsaga 代码操作 |
| `<leader>th` | 切换 Inlay Hints |
| `[d` / `]d` | 上一个/下一个诊断 |

#### Git 操作

| 快捷键 | 功能 |
|--------|------|
| `]c` / `[c` | 下一个/上一个变更 |
| `<leader>hs` / `<leader>hr` | Stage / Reset hunk |
| `<leader>hS` / `<leader>hR` | Stage / Reset buffer |
| `<leader>hu` | Undo stage hunk |
| `<leader>hp` | 预览 hunk |
| `<leader>hb` | Blame 当前行 |
| `<leader>hd` / `<leader>hD` | 与索引 / 上次提交比较 |
| `<leader>tb` / `<leader>tD` | 切换行 Blame / 预览删除内容 |

## 扩展配置

### 添加新插件

在 `lua/plugins/` 目录下创建新的 Lua 文件：

```lua
-- lua/plugins/my-plugin.lua
return {
    "author/plugin-name",
    event = "VeryLazy",  -- 可选：延迟加载事件
    dependencies = {
        "dependency/plugin",
    },
    opts = {
        -- 插件配置选项
    },
    config = function(_, opts)
        require("plugin-name").setup(opts)
        -- 额外的配置代码
    end,
}
```

然后在 `lua/lazy-plugins.lua` 中引入：

```lua
require("lazy").setup({
    -- ... 其他插件
    require("plugins.my-plugin"),
}, { ... })
```

快捷键统一写在 `lua/keymaps.lua`，不要在插件配置里定义自定义映射；需要时在回调中延迟 `require` 插件模块。

**示例：添加 nvim-tree（替代 neo-tree）**

```lua
-- lua/plugins/nvim-tree.lua
return {
    "nvim-tree/nvim-tree.lua",
    dependencies = "nvim-tree/nvim-web-devicons",
    config = function()
        require("nvim-tree").setup({
            sort_by = "case_sensitive",
            view = { width = 30 },
            renderer = { group_empty = true },
            filters = { dotfiles = false },
        })
    end,
}
```

### 添加 LSP 服务器

编辑 `lua/plugins/lspconfig.lua` 中的 `servers` 表。配置使用原生 `vim.lsp.config` / `vim.lsp.enable`，不需要 `mason-lspconfig`：

```lua
local servers = {
    -- 现有配置
    lua_ls = { ... },
    gopls = {},
    pyright = {},
    ruff = {},

    -- 添加新的 LSP（例如 rust_analyzer）
    rust_analyzer = {
        settings = {
            ["rust-analyzer"] = {
                checkOnSave = true,
            },
        },
    },

    -- 简单的 LSP，无需额外配置
    clangd = {},
}
```

`servers` 表的键会自动转换为对应的 Mason 包名并加入 `mason-tool-installer` 的安装列表（例如 `lua_ls` → `lua-language-server`），同时通过：

```lua
vim.lsp.config(name, server)
vim.lsp.enable(vim.tbl_keys(servers))
```

完成原生 LSP 启用。Neovim 会依据 nvim-lspconfig 自带的 `lsp/<server>.lua`（或 `runtimepath` 中的配置）匹配文件类型并启动服务器。

**常用 LSP 服务器列表：**

| 语言 | LSP 服务器 | 安装包名（Mason） |
|------|-----------|------------------|
| Lua | lua_ls | `lua-language-server` |
| Python | pyright / basedpyright | `pyright` / `basedpyright` |
| Python 辅助 | ruff | `ruff` |
| Go | gopls | `gopls` |
| Rust | rust_analyzer | `rust-analyzer` |
| TypeScript | ts_ls | `typescript-language-server` |
| C/C++ | clangd | `clangd` |
| Java | jdtls | `jdtls` |

也可以手动安装：`:MasonInstall <包名>`。

### 配置 LSP

#### 1. 修改诊断显示

在 `lua/plugins/lspconfig.lua` 中修改 `vim.diagnostic.config`：

```lua
vim.diagnostic.config({
    virtual_text = {
        spacing = 2,
        format = function(diagnostic)
            return diagnostic.message
        end,
    },
    signs = true,
    underline = true,
    update_in_insert = false,
    severity_sort = true,
    float = {
        border = "rounded",
        source = "if_many",
    },
})
```

#### 2. 添加 LSP 快捷键

所有快捷键集中在 `lua/keymaps.lua`。LSP 快捷键通过 `LspAttach` 中的 `map` 辅助函数创建：

```lua
vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("user-lsp-keymaps", { clear = true }),
    callback = function(event)
        local function map(keys, func, desc, mode)
            mode = mode or "n"
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
        end

        -- 添加自定义快捷键
        map("gw", vim.lsp.buf.add_workspace_folder, "[W]orkspace [A]dd Folder")
        map("gW", vim.lsp.buf.remove_workspace_folder, "[W]orkspace [R]emove Folder")
    end,
})
```

#### 3. 配置 LSP 能力

在 `lua/plugins/lspconfig.lua` 中修改 capabilities：

```lua
local capabilities = require("blink.cmp").get_lsp_capabilities()

-- 添加额外的能力
capabilities.textDocument.completion.completionItem.snippetSupport = true
capabilities.textDocument.completion.completionItem.resolveSupport = {
    properties = { "documentation", "detail", "additionalTextEdits" },
}
```

这些 capabilities 会在 `vim.lsp.config` 配置每个 server 时合并进去。

### 添加代码格式化工具

编辑 `lua/plugins/conform.lua`：

```lua
opts = {
    formatters_by_ft = {
        go = { "goimports" },
        lua = { "stylua" },
        python = { "ruff_format" },
        yaml = { "yamlfmt" },
        -- 添加新的格式化工具
        javascript = { "prettierd", "prettier", stop_after_first = true },
        rust = { "rustfmt" },
    },
}
```

格式化工具可以通过 `:MasonInstall <工具名>` 安装，或在 `lua/plugins/lspconfig.lua` 的 `ensure_installed` 列表中追加。

### 自定义快捷键

所有自定义快捷键统一放在 `lua/keymaps.lua`，包括通用、Telescope、LSP、Gitsigns 快捷键：

```lua
local keymap = vim.keymap.set

-- 普通模式快捷键
keymap("n", "<leader>w", "<cmd>w<cr>", { desc = "Save file" })
keymap("n", "<leader>q", "<cmd>q<cr>", { desc = "Quit" })

-- 视觉模式快捷键
keymap("v", "<", "<gv", { desc = "Indent left and reselect" })
keymap("v", ">", ">gv", { desc = "Indent right and reselect" })

-- 插入模式快捷键
keymap("i", "<C-s>", "<cmd>w<cr>", { desc = "Save file" })

-- 使用 Lua 函数的快捷键
keymap("n", "<leader>x", function()
    print("Hello from custom keymap!")
end, { desc = "Custom action" })
```

Gitsigns 的 buffer-local 快捷键定义在 `lua/keymaps.lua` 的 `M.gitsigns(bufnr)` 中，由 `lua/plugins/gitsigns.lua` 的 `on_attach` 调用。

### 修改编辑器选项

编辑 `lua/options.lua`：

```lua
local opt = vim.opt

-- 修改现有选项
opt.number = true
opt.relativenumber = true  -- 启用相对行号
opt.tabstop = 2            -- Tab 宽度改为 2
opt.shiftwidth = 2

-- 添加新选项
opt.colorcolumn = "80"     -- 显示 80 列标记线
opt.showmatch = true       -- 显示匹配的括号
opt.matchtime = 2          -- 匹配括号高亮时间

-- 禁用某些选项
opt.wrap = true            -- 启用自动换行
```

`lua/options.lua` 还包含：

- Python provider 使用的 venv 路径（`~/.local/share/nvim/venv/bin/python3`）
- 禁用不用的 Perl / Ruby provider
- Go template 文件类型识别（`*.gotmpl` / `*.gohtml` → `gotmpl`）

## 故障排除

### 插件未加载

1. 检查 `lazy-lock.json` 是否存在
2. 运行 `:Lazy sync` 同步插件
3. 检查 `:checkhealth lazy` 输出

### LSP 未启动

1. 确认 LSP 已安装：`:Mason`
2. 检查原生配置是否启用：
   ```vim
   :checkhealth vim.lsp
   :lua vim.print(vim.lsp.get_clients())
   ```
3. 确认对应服务器名称在 `lua/plugins/lspconfig.lua` 的 `servers` 表中
4. 查看 `:messages` 中的错误信息

### Go / Python 工具链缺失

运行环境脚本重新检查并安装：

```bash
./scripts/bootstrap.sh
```

检查 `:checkhealth mason` 中 Go、Python、npm、node、pip 是否正常。

### Treesitter 报错

确认 `tree-sitter` 命令存在且版本满足 `nvim-treesitter` 要求：

```bash
tree-sitter --version
```

然后重新运行 `./scripts/bootstrap.sh` 或执行 `:TSInstall <语言>`。

### 快捷键冲突

所有自定义快捷键都在 `lua/keymaps.lua`。如果与插件默认快捷键冲突，使用：

```vim
:verbose map <key>
```

查看快捷键被哪个插件映射。

## 参考资源

- [Neovim 官方文档](https://neovim.io/doc/)
- [Lazy.nvim 文档](https://lazy.folke.io/)
- [nvim-lspconfig 文档](https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md)
- [Awesome Neovim](https://github.com/rockerBOO/awesome-neovim)
