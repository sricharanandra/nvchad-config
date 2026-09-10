local lint = require("lint")

lint.linters_by_ft = {
    python = { "flake8" },
    javascript = { "eslint_d" },
    typescript = { "eslint_d" },
    javascriptreact = { "eslint_d" },
    typescriptreact = { "eslint_d" },
}

local eslint = lint.linters.eslint_d
-- modify the arguments to avoid errors when eslint is not found locally
eslint.args = {
    "--no-warn-ignored",
    "--format",
    "json",
    "--stdin",
    "--stdin-filename",
    function()
        return vim.api.nvim_buf_get_name(0)
    end,
}

local function get_eslint_config()
    local cwd = vim.fn.getcwd()
    local has_eslint = vim.fs.find({
        ".eslintrc",
        ".eslintrc.js",
        ".eslintrc.cjs",
        ".eslintrc.yaml",
        ".eslintrc.yml",
        ".eslintrc.json",
        "eslint.config.js",
        "eslint.config.mjs",
        "eslint.config.cjs",
    }, { path = cwd, upward = true })[1]
    return has_eslint
end

vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
    callback = function()
        local filetype = vim.bo.filetype
        local is_js_ts = filetype == "javascript" or filetype == "typescript" or filetype == "javascriptreact" or filetype == "typescriptreact"
        
        if is_js_ts and not get_eslint_config() then
            -- Skip linting if no eslint config is found to prevent ERR_MODULE_NOT_FOUND
            return
        end

        lint.try_lint()
    end,
})
