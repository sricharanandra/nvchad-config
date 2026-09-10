local on_attach = require("nvchad.configs.lspconfig").on_attach
local on_init = require("nvchad.configs.lspconfig").on_init
local capabilities = require("nvchad.configs.lspconfig").capabilities

-- list of servers configured with default config.
local default_servers = { "cssls", "pyright", "html", "ts_ls", "tailwindcss", "emmet_ls", "jdtls" }

-- lsps with default config
for _, lsp in ipairs(default_servers) do
    vim.lsp.config(lsp, {
        on_attach = on_attach,
        on_init = on_init,
        capabilities = capabilities,
    })
    vim.lsp.enable(lsp)
end
