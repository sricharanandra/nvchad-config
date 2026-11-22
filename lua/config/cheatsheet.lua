-- :Keys / <leader>? — a popup cheatsheet of every key this config adds (plus the useful built-ins).
-- Curated by hand: add a line here whenever you add a keymap.
local M = {}

M.sections = {
    {
        "Find (Telescope)",
        { "␣ff", "files" },
        { "␣fa", "all files (+hidden/ignored)" },
        { "␣fw", "grep text in project" },
        { "␣fb", "open buffers" },
        { "␣fo", "recent files" },
        { "␣fz", "fuzzy in this file" },
        { "␣fd", "diagnostics" },
        { "␣fk", "search all keymaps" },
        { "␣fh", "help pages" },
        { "␣fr", "resume last picker" },
        { "␣gt", "git status" },
    },
    {
        "Files",
        { "C-n", "file tree (toggle)" },
        { "-", "Oil: edit folder as text" },
        { "␣nf", "new file" },
        { "␣nd", "new directory" },
    },
    {
        "Harpoon",
        { "␣a", "add file" },
        { "␣e", "menu (reorder/delete)" },
        { "␣1..7", "jump to file N" },
    },
    {
        "LSP",
        { "gd / gD", "definition / declaration" },
        { "␣D", "type definition" },
        { "K", "hover docs" },
        { "grr / gri", "references / implementations" },
        { "␣ra", "rename" },
        { "␣ca", "code action" },
        { "␣ih", "toggle inlay hints" },
        { "C-s (insert)", "signature help" },
    },
    {
        "Diagnostics",
        { "]d / [d", "next / prev diagnostic" },
        { "C-w d", "diagnostic float" },
        { "␣xx", "Trouble: all" },
        { "␣xX", "Trouble: this buffer" },
        { "␣xs", "Trouble: symbols" },
        { "␣xl", "Trouble: LSP refs/defs" },
        { "␣xq", "Trouble: quickfix" },
        { "␣q", "diagnostics → quickfix" },
    },
    {
        "Git",
        { "]h / [h", "next / prev hunk" },
        { "␣gp", "preview hunk" },
        { "␣gs", "stage hunk" },
        { "␣gr", "reset hunk" },
        { "␣gb", "blame line" },
    },
    {
        "Editing",
        { "␣/", "toggle comment" },
        { "gc{motion}", "comment motion" },
        { "ys{m}{c}", "surround add (ysiw\")" },
        { "ds{c} / cs{o}{n}", "surround delete / change" },
        { "␣s", "replace word (v: in sel.)" },
        { "␣p (visual)", "paste, keep register" },
        { "J / K (visual)", "move lines down / up" },
        { "an / in (visual)", "grow / shrink selection" },
        { "␣fm", "format" },
        { ":FormatToggle", "format-on-save on/off" },
    },
    {
        "Completion",
        { "Tab / S-Tab", "next / prev item" },
        { "Enter", "accept" },
        { "C-space", "open / docs" },
        { "C-e", "close menu" },
    },
    {
        "Terminal",
        { "␣h / ␣v", "bottom / right terminal" },
        { "A-h / A-v", "toggle (also inside term)" },
        { "A-i", "floating terminal" },
        { "Esc Esc / C-x", "terminal → normal mode" },
    },
    {
        "General",
        { ";", "command mode" },
        { "jk", "leave insert mode" },
        { "C-s", "save" },
        { "C-h/j/k/l", "move between windows" },
        { "␣th", "theme picker" },
        { "␣? / :Keys", "this cheatsheet" },
        { ":Update", "update everything" },
        { ":UpdateCheck", "what's outdated" },
    },
    {
        "Inside Oil / tree",
        { "Enter", "open" },
        { "- (Oil)", "parent directory" },
        { "a r d (tree)", "create / rename / delete" },
        { "g?", "all keys for that view" },
    },
}

local KEY_W, DESC_W, GAP = 16, 28, 3

-- Pad by display width, not bytes ("␣" is 3 bytes but 1 column).
local function pad(str, w)
    return str .. string.rep(" ", math.max(1, w - vim.fn.strdisplaywidth(str)))
end

local function render_section(sec)
    local lines = { { sec[1], "header" } }
    for i = 2, #sec do
        local key = sec[i][1]
        lines[#lines + 1] = { "  " .. pad(key, KEY_W + 1) .. sec[i][2], "entry", #key }
    end
    lines[#lines + 1] = { "", "blank" }
    return lines
end

function M.open()
    local col_w = 2 + KEY_W + 1 + DESC_W
    local ncols = math.max(1, math.min(3, math.floor((vim.o.columns - 4) / (col_w + GAP))))

    -- Greedy fill: each section goes to the currently shortest column.
    local cols = {}
    for i = 1, ncols do
        cols[i] = {}
    end
    for _, sec in ipairs(M.sections) do
        local shortest = 1
        for i = 2, ncols do
            if #cols[i] < #cols[shortest] then
                shortest = i
            end
        end
        vim.list_extend(cols[shortest], render_section(sec))
    end

    local height = 0
    for _, c in ipairs(cols) do
        height = math.max(height, #c)
    end

    local text, marks = {}, {}
    for row = 1, height do
        local parts, offset = {}, 0
        for ci, c in ipairs(cols) do
            local cell = c[row] or { "", "blank" }
            local s = cell[1]
            local pad = col_w - vim.fn.strdisplaywidth(s)
            parts[#parts + 1] = s .. (ci < ncols and string.rep(" ", pad + GAP) or "")
            if cell[2] == "header" then
                marks[#marks + 1] = { row - 1, offset, offset + #s, "Title" }
            elseif cell[2] == "entry" then
                marks[#marks + 1] = { row - 1, offset + 2, offset + 2 + cell[3], "Special" }
            end
            offset = offset + #parts[#parts]
        end
        text[row] = " " .. table.concat(parts)
    end

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, text)
    local ns = vim.api.nvim_create_namespace("cheatsheet")
    for _, m in ipairs(marks) do
        vim.api.nvim_buf_set_extmark(buf, ns, m[1], m[2] + 1, { end_col = m[3] + 1, hl_group = m[4] })
    end
    vim.bo[buf].modifiable = false
    vim.bo[buf].bufhidden = "wipe"

    local width = 0
    for _, l in ipairs(text) do
        width = math.max(width, vim.fn.strdisplaywidth(l))
    end
    width = math.min(width + 1, vim.o.columns - 2)
    local win_h = math.min(height, vim.o.lines - 4)
    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = win_h,
        row = math.floor((vim.o.lines - win_h) / 2) - 1,
        col = math.floor((vim.o.columns - width) / 2),
        style = "minimal",
        border = "rounded",
        title = " Keys  (␣ = space · q to close · ␣fk to search all) ",
        title_pos = "center",
    })
    vim.wo[win].wrap = false
    for _, lhs in ipairs({ "q", "<Esc>", "<leader>?" }) do
        vim.keymap.set("n", lhs, function()
            pcall(vim.api.nvim_win_close, win, true)
        end, { buffer = buf, nowait = true })
    end
    vim.api.nvim_create_autocmd("WinLeave", {
        buffer = buf,
        once = true,
        callback = function()
            pcall(vim.api.nvim_win_close, win, true)
        end,
    })
end

vim.api.nvim_create_user_command("Keys", M.open, { desc = "Show the keymap cheatsheet" })
vim.keymap.set("n", "<leader>?", M.open, { desc = "Keymap cheatsheet" })

return M
