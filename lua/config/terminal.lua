-- Three persistent, single-instance terminals (horizontal, vertical, floating) toggled with one key each.
local M = {}

-- Space-prefixed keys only in normal mode: a <leader> map in terminal mode would make every space typed
-- in the shell wait for 'timeoutlen'. Alt keys work in both modes.
local terms = {
    horizontal = { keys = { n = { "<leader>h", "<A-h>" }, t = { "<A-h>" } }, desc = "Toggle horizontal terminal" },
    vertical = { keys = { n = { "<leader>v", "<A-v>" }, t = { "<A-v>" } }, desc = "Toggle vertical terminal" },
    float = { keys = { n = { "<A-i>" }, t = { "<A-i>" } }, desc = "Toggle floating terminal" },
}

local function job_alive(t)
    return t.job ~= nil and vim.fn.jobwait({ t.job }, 0)[1] == -1
end

local function open_window(kind, buf)
    if kind == "horizontal" then
        vim.cmd("botright 15split")
        vim.api.nvim_win_set_buf(0, buf)
        return vim.api.nvim_get_current_win()
    elseif kind == "vertical" then
        vim.cmd(("botright %dvsplit"):format(math.floor(vim.o.columns * 0.4)))
        vim.api.nvim_win_set_buf(0, buf)
        return vim.api.nvim_get_current_win()
    end
    local width = math.floor(vim.o.columns * 0.8)
    local height = math.floor(vim.o.lines * 0.8)
    return vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        col = math.floor((vim.o.columns - width) / 2),
        row = math.floor((vim.o.lines - height) / 2) - 1,
        style = "minimal",
        border = "rounded",
        title = " Terminal ",
        title_pos = "center",
    })
end

local function hide(t)
    if t.win and vim.api.nvim_win_is_valid(t.win) then
        pcall(vim.api.nvim_win_close, t.win, true)
    end
    t.win = nil
end

local function show(kind)
    local t = terms[kind]
    local fresh = not (t.buf and vim.api.nvim_buf_is_valid(t.buf) and job_alive(t))
    if fresh then
        if t.buf and vim.api.nvim_buf_is_valid(t.buf) then
            vim.api.nvim_buf_delete(t.buf, { force = true })
        end
        t.buf = vim.api.nvim_create_buf(false, true)
        vim.bo[t.buf].bufhidden = "hide"
    end
    t.win = open_window(kind, t.buf)
    vim.wo[t.win].number = false
    vim.wo[t.win].relativenumber = false
    vim.wo[t.win].signcolumn = "no"
    if fresh then
        vim.api.nvim_win_call(t.win, function()
            t.job = vim.fn.jobstart(vim.o.shell, { term = true })
        end)
        vim.bo[t.buf].buflisted = false
        local buf = t.buf
        vim.api.nvim_create_autocmd("TermClose", {
            buffer = buf,
            once = true,
            callback = function()
                vim.schedule(function()
                    if vim.api.nvim_buf_is_valid(buf) then
                        vim.api.nvim_buf_delete(buf, { force = true })
                    end
                end)
            end,
        })
        if kind == "float" then
            vim.api.nvim_create_autocmd("WinLeave", {
                buffer = buf,
                callback = function()
                    vim.schedule(function()
                        hide(t)
                    end)
                end,
            })
        end
    end
    vim.cmd.startinsert()
end

function M.toggle(kind)
    local t = terms[kind]
    if t.win and vim.api.nvim_win_is_valid(t.win) then
        hide(t)
    else
        show(kind)
    end
end

for kind, t in pairs(terms) do
    for mode, lhss in pairs(t.keys) do
        for _, lhs in ipairs(lhss) do
            vim.keymap.set(mode, lhs, function()
                M.toggle(kind)
            end, { desc = t.desc })
        end
    end
end

local group = vim.api.nvim_create_augroup("native-terminal", { clear = true })

vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
    group = group,
    pattern = "term://*",
    callback = function()
        vim.cmd.startinsert()
    end,
    desc = "Always land in terminal-insert mode",
})

vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Leave terminal mode" })
vim.keymap.set("t", "<C-x>", [[<C-\><C-n>]], { desc = "Leave terminal mode" })
for _, dir in ipairs({ "h", "j", "k", "l" }) do
    vim.keymap.set("t", "<C-" .. dir .. ">", [[<C-\><C-n><C-w>]] .. dir, { desc = "Window " .. dir })
end

return M
