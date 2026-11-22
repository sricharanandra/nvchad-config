-- :Update / :UpdateCheck run the external script; a throttled daily check nudges when something is stale.
local M = {}

local script = vim.fn.expand("~/.local/bin/nvim-lean-update")
local stamp = vim.fn.stdpath("state") .. "/update-check"
local interval = 24 * 60 * 60

local function run(args)
    vim.cmd.tabnew()
    vim.fn.jobstart(vim.list_extend({ script }, args), { term = true })
    vim.cmd.startinsert()
end

vim.api.nvim_create_user_command("Update", function()
    run({})
end, { desc = "Update nvim, tools, plugins, LSPs, parsers" })
vim.api.nvim_create_user_command("UpdateCheck", function()
    run({ "--check" })
end, { desc = "Report what is outdated" })

-- Names of installed Mason packages that are behind the registry (pinned packages are skipped).
function M.outdated_mason()
    local pinned = {}
    local spec = require("lazy.core.config").plugins["mason-tool-installer.nvim"]
    for _, item in ipairs(spec and spec.opts and spec.opts.ensure_installed or {}) do
        if type(item) == "table" and item.version then
            pinned[item[1]] = true
        end
    end
    local names = {}
    for _, pkg in ipairs(require("mason-registry").get_installed_packages()) do
        if not pinned[pkg.name] and pkg:get_installed_version() ~= pkg:get_latest_version() then
            names[#names + 1] = pkg.name
        end
    end
    return names
end

local function due()
    local stat = vim.uv.fs_stat(stamp)
    return not stat or os.time() - stat.mtime.sec > interval
end

local function check()
    vim.fn.mkdir(vim.fs.dirname(stamp), "p")
    vim.fn.writefile({ tostring(os.time()) }, stamp) -- written first so offline starts don't retry every launch

    local findings = {}
    local pending = 2
    local function finish()
        pending = pending - 1
        if pending == 0 and #findings > 0 then
            table.insert(findings, "Run :Update to update (or :UpdateCheck for details).")
            vim.notify(table.concat(findings, "\n"), vim.log.levels.WARN, { title = "nvim-lean" })
        end
    end

    vim.system(
        { "curl", "-fsSL", "--max-time", "5", "https://api.github.com/repos/neovim/neovim/releases/latest" },
        { text = true },
        vim.schedule_wrap(function(res)
            local ok, data = pcall(vim.json.decode, res.stdout or "")
            local latest = ok and type(data) == "table" and data.tag_name and vim.version.parse(data.tag_name)
            if latest and vim.version.gt(latest, vim.version()) then
                table.insert(
                    findings,
                    ("Neovim %s is available (running %s)."):format(data.tag_name, tostring(vim.version()))
                )
            end
            finish()
        end)
    )

    local ok_mason = pcall(function()
        local registry = require("mason-registry")
        registry.refresh(vim.schedule_wrap(function()
            local ok, outdated = pcall(M.outdated_mason)
            if ok and #outdated > 0 then
                table.insert(
                    findings,
                    ("%d Mason package(s) outdated: %s"):format(#outdated, table.concat(outdated, ", "))
                )
            end
            finish()
        end))
    end)
    if not ok_mason then
        finish() -- still report the Neovim result if Mason is unavailable
    end
end

vim.api.nvim_create_autocmd("User", {
    pattern = "VeryLazy",
    once = true,
    callback = function()
        if due() then
            vim.defer_fn(check, 2000)
        end
    end,
    desc = "Daily staleness check",
})

return M
