local ensure_installed = {
    "bash", "css", "fish", "html", "java", "javascript", "json", "lua", "luadoc", "markdown", "printf", "python", "rust", "toml", "tsx", "typescript", "vim", "vimdoc", "yaml"
}

require('nvim-treesitter').setup()

vim.schedule(function()
    require('nvim-treesitter').install(ensure_installed)
end)

-- Enable syntax highlighting
vim.api.nvim_create_autocmd('FileType', {
    pattern = { '*' },
    callback = function(args)
        local filetype = vim.bo[args.buf].filetype
        if vim.tbl_contains({ "lazy", "mason", "oil", "trouble", "harpoon", "NvimTree", "nvchad" }, filetype) then
            return
        end
        local max_filesize = 100 * 1024 -- 100 KB
        local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(args.buf))
        if ok and stats and stats.size > max_filesize then
            return
        end
        pcall(vim.treesitter.start, args.buf)
    end,
})
