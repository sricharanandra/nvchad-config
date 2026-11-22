return {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
        spec = {
            { "<leader>f", group = "find" },
            { "<leader>x", group = "trouble" },
            { "<leader>g", group = "git" },
            { "<leader>n", group = "new" },
            { "<leader>c", group = "code" },
            { "<leader>t", group = "theme" },
        },
    },
}
