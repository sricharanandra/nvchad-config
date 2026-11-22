local servers = {
    "lua_ls",
    "vtsls",
    "eslint",
    "html",
    "cssls",
    "tailwindcss",
    "emmet_language_server",
    "gopls",
    "jdtls",
    "basedpyright",
    "ruff",
    "jsonls",
    "yamlls",
    "taplo",
    "bashls",
    "dockerls",
    "docker_compose_language_service",
    "marksman",
    "prismals",
    "rust_analyzer",
}

-- Neovim 0.12 has no compose filetype; the compose language service attaches to yaml.docker-compose only.
vim.filetype.add({
    filename = {
        ["docker-compose.yml"] = "yaml.docker-compose",
        ["docker-compose.yaml"] = "yaml.docker-compose",
        ["compose.yml"] = "yaml.docker-compose",
        ["compose.yaml"] = "yaml.docker-compose",
    },
    pattern = { ["docker%-compose%..*%.ya?ml"] = "yaml.docker-compose" },
})

vim.lsp.config("rust_analyzer", {
    settings = { ["rust-analyzer"] = { check = { command = "clippy" } } },
})

vim.lsp.config("gopls", {
    settings = {
        gopls = {
            staticcheck = true,
            gofumpt = true,
            usePlaceholders = false,
            analyses = { unusedparams = true },
            hints = {
                assignVariableTypes = true,
                compositeLiteralFields = true,
                compositeLiteralTypes = true,
                constantValues = true,
                functionTypeParameters = true,
                parameterNames = true,
                rangeVariableTypes = true,
            },
        },
    },
})

vim.lsp.config("basedpyright", {
    settings = {
        basedpyright = {
            disableOrganizeImports = true, -- ruff handles imports
            analysis = { typeCheckingMode = "standard" },
        },
    },
})

vim.lsp.config("ruff", {
    -- basedpyright provides hover
    on_attach = function(client)
        client.server_capabilities.hoverProvider = false
    end,
    init_options = {
        settings = { configurationPreference = "filesystemFirst", lineLength = 80 },
    },
})

-- Upstream falls back to any `.git` root, which starts tailwind in every repo. Only attach to real Tailwind
-- projects: a tailwind.config.* (v3) or a package.json that depends on tailwindcss (v4).
vim.lsp.config("tailwindcss", {
    root_dir = function(bufnr, on_dir)
        local fname = vim.api.nvim_buf_get_name(bufnr)
        local markers = { "tailwind.config.js", "tailwind.config.cjs", "tailwind.config.mjs", "tailwind.config.ts" }
        markers = require("lspconfig.util").insert_package_json(markers, "tailwindcss", fname)
        local found = vim.fs.find(markers, { path = fname, upward = true })[1]
        if found then
            on_dir(vim.fs.dirname(found))
        end
    end,
})

-- Recent jdtls needs a newer Java than the system one; nvim-lean-update keeps the latest LTS JDK here.
local jdk = vim.fn.stdpath("data") .. "/jdk"
if vim.uv.fs_stat(jdk) then
    vim.lsp.config("jdtls", { cmd_env = { JAVA_HOME = jdk } })
end

-- Schemas are resolved when the server starts, which loads SchemaStore on demand.
vim.lsp.config("jsonls", {
    before_init = function(_, config)
        config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
            json = { schemas = require("schemastore").json.schemas(), validate = { enable = true } },
        })
    end,
})

vim.lsp.config("yamlls", {
    before_init = function(_, config)
        config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
            yaml = {
                schemaStore = { enable = false, url = "" },
                schemas = require("schemastore").yaml.schemas(),
            },
        })
    end,
})

vim.lsp.enable(servers)

vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
    callback = function(ev)
        local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = desc })
        end
        map("n", "gd", vim.lsp.buf.definition, "Go to definition")
        map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
        map("n", "<leader>D", vim.lsp.buf.type_definition, "Go to type definition")
        map("n", "<leader>ra", vim.lsp.buf.rename, "Rename symbol")
        map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
        map("n", "<leader>ih", function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf }), { bufnr = ev.buf })
        end, "Toggle inlay hints")
    end,
})

-- Long messages ran off-screen. Other lines get a one-line summary; the cursor line gets the full
-- message as virtual lines below it, word-wrapped to the window width.
local function summary(d)
    local msg = d.message:gsub("\n.*", "")
    msg = msg:match("^(.-[%.%?!])%s") or msg -- first sentence
    return #msg > 60 and msg:sub(1, 57) .. "…" or msg
end

local function wrapped(d)
    local info = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
    local width = math.max(40, info.width - info.textoff - d.col - 8)
    local out = {}
    for _, para in ipairs(vim.split(d.message, "\n")) do
        local line = ""
        for word in para:gmatch("%S+") do
            if line ~= "" and #line + #word + 1 > width then
                out[#out + 1] = line
                line = word
            else
                line = line == "" and word or line .. " " .. word
            end
        end
        out[#out + 1] = line
    end
    local text = table.concat(out, "\n")
    return d.source and ("%s [%s]"):format(text, d.source) or text
end

vim.diagnostic.config({
    severity_sort = true,
    float = { border = "rounded", source = "if_many" },
    virtual_text = { spacing = 2, current_line = false, format = summary },
    virtual_lines = { current_line = true, format = wrapped },
    underline = true,
    update_in_insert = false,
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = "󰅚",
            [vim.diagnostic.severity.WARN] = "󰀪",
            [vim.diagnostic.severity.INFO] = "󰋽",
            [vim.diagnostic.severity.HINT] = "󰌶",
        },
    },
})
