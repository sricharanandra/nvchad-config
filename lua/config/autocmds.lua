local group = vim.api.nvim_create_augroup("config", { clear = true })
local function au(event, opts)
    opts.group = group
    vim.api.nvim_create_autocmd(event, opts)
end

au("TextYankPost", {
    callback = function()
        vim.hl.on_yank()
    end,
    desc = "Highlight yanked text",
})

au({ "FocusGained", "BufEnter", "TermLeave" }, {
    callback = function()
        if vim.fn.mode() ~= "c" then
            vim.cmd.checktime()
        end
    end,
    desc = "Reload files changed outside nvim",
})

au("BufReadPost", {
    callback = function(ev)
        local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
        if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
    desc = "Restore last cursor position",
})

au("FileType", {
    pattern = { "help", "qf", "checkhealth", "man", "lspinfo" },
    callback = function(ev)
        vim.bo[ev.buf].buflisted = false
        vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = ev.buf, silent = true, desc = "Close window" })
    end,
    desc = "Close utility windows with q",
})

au("VimResized", { command = "wincmd =", desc = "Equalize splits" })
