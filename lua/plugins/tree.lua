-- Sidebar file tree on demand. Oil (`-`) stays the default directory handler.
return {
    "nvim-tree/nvim-tree.lua",
    cmd = { "NvimTreeToggle", "NvimTreeFindFileToggle", "NvimTreeFocus" },
    keys = {
        { "<C-n>", "<cmd>NvimTreeFindFileToggle<cr>", desc = "File tree (reveal current file)" },
    },
    opts = {
        hijack_netrw = false,
        hijack_directories = { enable = false },
        sync_root_with_cwd = true,
        update_focused_file = { enable = true },
        view = { width = 32 },
        renderer = { group_empty = true, indent_markers = { enable = true } },
        filters = { dotfiles = false, git_ignored = false, custom = { "^\\.git$" } },
        diagnostics = { enable = true, show_on_dirs = true },
    },
}
