local function builtin(name, opts)
    return function()
        require("telescope.builtin")[name](opts)
    end
end

return {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    dependencies = {
        "nvim-lua/plenary.nvim",
        { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
        "nvim-telescope/telescope-ui-select.nvim",
    },
    keys = {
        {
            "<leader>ff",
            builtin("find_files", { hidden = true, file_ignore_patterns = { "%.git/" } }),
            desc = "Find files",
        },
        {
            "<leader>fa",
            builtin("find_files", {
                hidden = true,
                no_ignore = true,
                follow = true,
                file_ignore_patterns = {
                    "%.git/",
                    "node_modules/",
                    "target/",
                    "%.venv/",
                    "__pycache__/",
                    "dist/",
                    "build/",
                },
            }),
            desc = "Find all files (incl. ignored)",
        },
        { "<leader>fw", builtin("live_grep"), desc = "Live grep" },
        { "<leader>fb", builtin("buffers"), desc = "Buffers" },
        { "<leader>fo", builtin("oldfiles"), desc = "Recent files" },
        { "<leader>fz", builtin("current_buffer_fuzzy_find"), desc = "Fuzzy find in buffer" },
        { "<leader>fh", builtin("help_tags"), desc = "Help tags" },
        { "<leader>fk", builtin("keymaps"), desc = "Keymaps" },
        { "<leader>fr", builtin("resume"), desc = "Resume last picker" },
        { "<leader>fd", builtin("diagnostics"), desc = "Diagnostics" },
        { "<leader>gt", builtin("git_status"), desc = "Git status" },
        {
            "<leader>th",
            builtin("colorscheme", { enable_preview = true, ignore_builtins = true }),
            desc = "Colorscheme picker",
        },
    },
    config = function()
        local telescope = require("telescope")
        telescope.setup({
            extensions = { ["ui-select"] = require("telescope.themes").get_dropdown() },
        })
        pcall(telescope.load_extension, "fzf")
        pcall(telescope.load_extension, "ui-select")
    end,
}
