-- "sql" is omitted: its queries fail to parse against the parser after an :Update sync (upstream regression).
local parsers = {
    "bash",
    "css",
    "diff",
    "dockerfile",
    "git_config",
    "git_rebase",
    "gitcommit",
    "gitignore",
    "go",
    "gomod",
    "gosum",
    "gowork",
    "html",
    "java",
    "javascript",
    "jsdoc",
    "json",
    "lua",
    "luadoc",
    "markdown",
    "markdown_inline",
    "prisma",
    "python",
    "query",
    "regex",
    "rust",
    "scss",
    "toml",
    "tsx",
    "typescript",
    "vim",
    "vimdoc",
    "yaml",
}

return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
        local ts = require("nvim-treesitter")
        local function missing()
            local installed = ts.get_installed()
            return vim.tbl_filter(function(p)
                return not vim.list_contains(installed, p)
            end, parsers)
        end

        -- Async on startup (no-op once everything is installed); :TSEnsure blocks, for scripts.
        local pending
        local todo = missing()
        if #todo > 0 then
            pending = ts.install(todo)
        end
        vim.api.nvim_create_user_command("TSEnsure", function()
            -- Wait for the startup install first so the same parser is never built twice concurrently.
            if pending then
                pending:wait(600000)
            end
            local rest = missing()
            if #rest > 0 then
                ts.install(rest):wait(600000)
            end
        end, { desc = "Install missing treesitter parsers (blocking)" })

        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
            callback = function(ev)
                local buf = ev.buf
                if vim.bo[buf].buftype ~= "" then
                    return
                end
                local stat = vim.uv.fs_stat(vim.api.nvim_buf_get_name(buf))
                if stat and stat.size > 1024 * 1024 then
                    return
                end
                if pcall(vim.treesitter.start, buf) then
                    vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
                    vim.wo.foldmethod = "expr"
                    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end
            end,
        })
    end,
}
