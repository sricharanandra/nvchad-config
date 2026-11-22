local function harpoon_select(n)
    return function()
        require("harpoon"):list():select(n)
    end
end

local keys = {
    {
        "<leader>a",
        function()
            require("harpoon"):list():add()
        end,
        desc = "Harpoon add file",
    },
    {
        "<leader>e",
        function()
            local harpoon = require("harpoon")
            harpoon.ui:toggle_quick_menu(harpoon:list())
        end,
        desc = "Harpoon menu",
    },
}
for i = 1, 7 do
    keys[#keys + 1] = { "<leader>" .. i, harpoon_select(i), desc = "Harpoon file " .. i }
end

return {
    {
        "ThePrimeagen/harpoon",
        branch = "harpoon2",
        dependencies = { "nvim-lua/plenary.nvim" },
        config = function()
            require("harpoon"):setup()
        end,
        keys = keys,
    },
    {
        "folke/trouble.nvim",
        cmd = "Trouble",
        opts = {},
        keys = {
            { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (Trouble)" },
            { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer diagnostics (Trouble)" },
            { "<leader>xs", "<cmd>Trouble symbols toggle focus=false<cr>", desc = "Symbols (Trouble)" },
            {
                "<leader>xl",
                "<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
                desc = "LSP references/defs (Trouble)",
            },
            { "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix (Trouble)" },
        },
    },
    {
        "stevearc/oil.nvim",
        lazy = false,
        dependencies = { "nvim-mini/mini.nvim" },
        opts = {
            default_file_explorer = true,
            view_options = { show_hidden = true },
            skip_confirm_for_simple_edits = true,
        },
        keys = { { "-", "<cmd>Oil<cr>", desc = "Open parent directory" } },
    },
    {
        "nvim-mini/mini.nvim",
        lazy = false,
        config = function()
            require("mini.icons").setup()
            MiniIcons.mock_nvim_web_devicons()
            require("mini.pairs").setup()
            require("mini.ai").setup({ n_lines = 500 })
            require("mini.surround").setup({
                mappings = {
                    add = "ys",
                    delete = "ds",
                    replace = "cs",
                    find = "",
                    find_left = "",
                    highlight = "",
                    update_n_lines = "",
                },
            })
            require("mini.statusline").setup({ use_icons = true })
        end,
    },
}
