local file = vim.fn.stdpath("state") .. "/colorscheme"
local fallback = "catppuccin-mocha"

local function read()
    local f = io.open(file, "r")
    if not f then
        return nil
    end
    local name = f:read("*l")
    f:close()
    return name ~= "" and name or nil
end

local saved = read()
if not (saved and pcall(vim.cmd.colorscheme, saved)) then
    vim.cmd.colorscheme(fallback)
end

-- Some themes (black-metal variants) set g:colors_name to the base theme, so remember the requested name.
local group = vim.api.nvim_create_augroup("persist-colorscheme", { clear = true })
local requested

vim.api.nvim_create_autocmd("ColorSchemePre", {
    group = group,
    callback = function(ev)
        requested = ev.match
    end,
})

vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = function(ev)
        vim.fn.mkdir(vim.fs.dirname(file), "p")
        local f = io.open(file, "w")
        if f then
            f:write(requested or ev.match, "\n")
            f:close()
        end
    end,
    desc = "Persist the chosen colorscheme",
})
