return {
    {
        "catppuccin/nvim",
        name = "catppuccin",
        lazy = false,
        priority = 1000,
        opts = {
            flavour = "mocha",
            integrations = {
                blink_cmp = true,
                gitsigns = true,
                harpoon = true,
                mini = { enabled = true },
                telescope = { enabled = true },
                treesitter = true,
                which_key = true,
                native_lsp = { enabled = true },
            },
        },
    },
    { "scottmckendry/cyberdream.nvim", lazy = false, priority = 1000 },
    { "blazkowolf/gruber-darker.nvim", lazy = false, priority = 1000 },
    { "metalelf0/black-metal-theme-neovim", lazy = false, priority = 1000 },
}
