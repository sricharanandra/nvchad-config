local prettier = { "prettierd", "prettier", stop_after_first = true }

return {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    keys = {
        {
            "<leader>fm",
            function()
                require("conform").format({ async = true, lsp_format = "fallback" })
            end,
            mode = { "n", "x" },
            desc = "Format buffer",
        },
    },
    init = function()
        vim.api.nvim_create_user_command("FormatToggle", function(args)
            if args.bang then
                vim.b.disable_autoformat = not vim.b.disable_autoformat
                print("Buffer autoformat " .. (vim.b.disable_autoformat and "disabled" or "enabled"))
            else
                vim.g.disable_autoformat = not vim.g.disable_autoformat
                print("Global autoformat " .. (vim.g.disable_autoformat and "disabled" or "enabled"))
            end
        end, { bang = true, desc = "Toggle format on save (! for buffer only)" })
    end,
    opts = {
        formatters_by_ft = {
            lua = { "stylua" },
            javascript = prettier,
            typescript = prettier,
            javascriptreact = prettier,
            typescriptreact = prettier,
            css = prettier,
            scss = prettier,
            html = prettier,
            json = prettier,
            jsonc = prettier,
            yaml = prettier,
            markdown = prettier,
            graphql = prettier,
            python = { "ruff_organize_imports", "ruff_format" },
            java = { "google-java-format" },
            go = { "goimports", "gofumpt" },
            rust = { "rustfmt" },
            sh = { "shfmt" },
            bash = { "shfmt" },
            toml = { "taplo" },
        },
        formatters = {
            ruff_format = {
                -- Fallback line length only when the project has no ruff configuration.
                append_args = function(_, ctx)
                    local found = vim.fs.find({ "ruff.toml", ".ruff.toml", "pyproject.toml" }, {
                        path = ctx.dirname,
                        upward = true,
                    })
                    return #found == 0 and { "--line-length", "80" } or {}
                end,
            },
        },
        format_on_save = function(buf)
            if vim.g.disable_autoformat or vim.b[buf].disable_autoformat then
                return nil
            end
            return { timeout_ms = 500, lsp_format = "fallback" }
        end,
    },
}
