local o = vim.opt

o.number = true
o.relativenumber = true
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.softtabstop = 4
o.smartindent = true
o.breakindent = true
o.ignorecase = true
o.smartcase = true
o.undofile = true
o.signcolumn = "yes"
o.splitright = true
o.splitbelow = true
o.updatetime = 250
o.timeoutlen = 400
o.scrolloff = 8
o.cursorline = true
o.mouse = "a"
o.laststatus = 3
o.showmode = false
o.list = true
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
o.inccommand = "split"
o.confirm = true
o.exrc = true
o.fillchars = { eob = " " }
o.shortmess:append("sI")
o.autoread = true
o.foldlevel = 99
o.foldlevelstart = 99

for _, p in ipairs({ "node", "python3", "perl", "ruby" }) do
    vim.g["loaded_" .. p .. "_provider"] = 0
end
