-- Every yank/delete/paste goes through the system clipboard.
vim.opt.clipboard = "unnamedplus"

local env = vim.env
local remote = env.SSH_TTY or env.SSH_CONNECTION or (env.DISPLAY == nil and env.WAYLAND_DISPLAY == nil)

if remote then
    -- Copy via OSC 52. Paste returns the unnamed register: terminals often block OSC 52 reads, which would hang.
    -- Text from outside comes in through the terminal's own paste (bracketed paste).
    local osc52 = require("vim.ui.clipboard.osc52")
    local function paste()
        return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
    end
    vim.g.clipboard = {
        name = "OSC 52",
        copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
        paste = { ["+"] = paste, ["*"] = paste },
    }
end
