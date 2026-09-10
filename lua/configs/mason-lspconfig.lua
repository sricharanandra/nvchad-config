local ensure_installed = {
    "lua_ls",
    "html",
    "cssls",
    "emmet_ls",
    "jdtls",
    "pyright",
    "tailwindcss",
    "ts_ls",
}

require("mason-lspconfig").setup({
    ensure_installed = ensure_installed,
    automatic_installation = false,
})
