require("nvchad.mappings")

-- add yours here

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

-- Create new file
map("n", "<leader>nf", function()
    local file = vim.fn.input("Create file: ")
    if file ~= "" then
        -- Create parent directories if they don't exist
        local dir = vim.fn.fnamemodify(file, ":h")
        if dir ~= "." and vim.fn.isdirectory(dir) == 0 then
            vim.fn.mkdir(dir, "p")
        end
        vim.cmd("edit " .. file)
    end
end, { desc = "Create new file" })

-- Create new directory
map("n", "<leader>nd", function()
    local dir = vim.fn.input("Create directory: ")
    if dir ~= "" then
        vim.fn.mkdir(dir, "p")
        print("Created directory: " .. dir)
    end
end, { desc = "Create new directory" })

-- Search and replace
map(
    "n",
    "<leader>s",
    ":%s/\\<<C-r><C-w>\\>/<C-r><C-w>/gI<Left><Left><Left>",
    { desc = "Search and replace word under cursor" }
)
map("v", "<leader>s", ":s/", { desc = "Search and replace in selection" })

-- Clear search highlights
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlights" })

-- Better paste (doesn't replace clipboard with deleted text)
map("x", "<leader>p", [["_dP]], { desc = "Paste without yanking" })

-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")
-- Plugin hotkeys
-- Trouble
map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Diagnostics (Trouble)" })
map("n", "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", { desc = "Buffer Diagnostics (Trouble)" })

-- Oil
map("n", "-", "<cmd>Oil<cr>", { desc = "Open parent directory in Oil" })

-- Harpoon
map("n", "<leader>e", function()
    local harpoon = require("harpoon")
    harpoon.ui:toggle_quick_menu(harpoon:list())
end, { desc = "Harpoon Menu" })
map("n", "<leader>a", function()
    require("harpoon"):list():add()
end, { desc = "Harpoon Add File" })
map("n", "<leader>1", function()
    require("harpoon"):list():select(1)
end, { desc = "Harpoon File 1" })
map("n", "<leader>2", function()
    require("harpoon"):list():select(2)
end, { desc = "Harpoon File 2" })
map("n", "<leader>3", function()
    require("harpoon"):list():select(3)
end, { desc = "Harpoon File 3" })
map("n", "<leader>4", function()
    require("harpoon"):list():select(4)
end, { desc = "Harpoon File 4" })
map("n", "<leader>5", function()
    require("harpoon"):list():select(5)
end, { desc = "Harpoon File 4" })
map("n", "<leader>6", function()
    require("harpoon"):list():select(6)
end, { desc = "Harpoon File 4" })
map("n", "<leader>7", function()
    require("harpoon"):list():select(7)
end, { desc = "Harpoon File 4" })
-- Neotest
map("n", "<leader>tr", function()
    require("neotest").run.run()
end, { desc = "Run nearest test" })
map("n", "<leader>tf", function()
    require("neotest").run.run(vim.fn.expand("%"))
end, { desc = "Run tests in file" })
map("n", "<leader>ts", function()
    require("neotest").summary.toggle()
end, { desc = "Toggle test summary" })

-- Rustaceanvim
map("n", "<leader>ca", function()
    vim.cmd.RustLsp("codeAction")
end, { desc = "Rust code action" })

-- Quality of Life Keybinds
-- Centered scrolling & searching
map("n", "<C-d>", "<C-d>zz", { desc = "Scroll down and center" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll up and center" })
map("n", "n", "nzzzv", { desc = "Next search result and center" })
map("n", "N", "Nzzzv", { desc = "Prev search result and center" })

-- Move visual blocks
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move block down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move block up" })
map("n", "<leader>q", vim.diagnostic.setqflist, { desc = "Open diagnostic [Q]uickfix list" })
-- Terminal Binds (NvChad built-in)
-- map({"n", "t"}, "<leader>th", function() require("nvchad.term").toggle { pos = "sp", id = "htoggleTerm" } end, { desc = "Toggle horizontal terminal" })
map({ "n", "t" }, "<leader>tv", function()
    require("nvchad.term").toggle({ pos = "vsp", id = "vtoggleTerm" })
end, { desc = "Toggle vertical terminal" })
