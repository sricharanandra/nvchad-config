require "nvchad.mappings"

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
map("n", "<leader>s", ":%s/\\<<C-r><C-w>\\>/<C-r><C-w>/gI<Left><Left><Left>", { desc = "Search and replace word under cursor" })
map("v", "<leader>s", ":s/", { desc = "Search and replace in selection" })

-- Clear search highlights
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlights" })

-- Better paste (doesn't replace clipboard with deleted text)
map("x", "<leader>p", [["_dP]], { desc = "Paste without yanking" })

-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")