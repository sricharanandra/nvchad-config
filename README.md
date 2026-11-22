# nvim-lean

Lean Neovim 0.12 config using only native APIs where possible (`vim.lsp.config/enable`, built-in `gc`, native terminals).
Everything lives under `NVIM_APPNAME=nvim-lean`, so it is isolated from any other Neovim config.

## Install

Clone and run the installer (it symlinks the config to `~/.config/nvim-lean`, links the updater into
`~/.local/bin`, and reports any missing Arch packages):

```sh
git clone git@github.com:sricharanandra/nvchad-config.git ~/nvim-lean
cd ~/nvim-lean
git checkout nvim-lean
./install.sh
```

This config lives on the `nvim-lean` branch of the `nvchad-config` repo, next to the NvChad config on `main`.

## Launch

```sh
alias vl='NVIM_APPNAME=nvim-lean nvim'
```

First launch installs plugins (lazy.nvim), Mason tools and treesitter parsers in the background.
To pin plugins to the tested versions first: `NVIM_APPNAME=nvim-lean nvim --headless "+Lazy! restore" +qa`.
Needs `git`, `curl`, `unzip`, `gcc`, `make`, the `tree-sitter` CLI, `fd` and `ripgrep` (`<leader>fw` needs `rg`).
On Arch: `sudo pacman -S --needed neovim git curl unzip tree-sitter fd ripgrep base-devel`.

## Keys (leader = space)

| Key | Action |
| --- | --- |
| `;` / `jk` / `<C-s>` / `<Esc>` | `:` / leave insert / save / clear search highlight |
| `<C-h/j/k/l>` | window navigation |
| `<leader>/` | toggle comment (n, v) |
| `<leader>s` | substitute word under cursor (n) / in selection (v) |
| `<leader>p` (v) | paste without overwriting the register |
| `J` / `K` (v) | move selection down / up |
| `<leader>q` | diagnostics to quickfix |
| `<leader>nf` / `<leader>nd` | create file / directory (parents created) |
| `<leader>ff` / `fa` | find files / find all files (incl. gitignored, e.g. `.env`) |
| `<leader>fw` `fb` `fo` `fz` `fh` `fk` `fr` `fd` | grep, buffers, recent, buffer fuzzy, help, keymaps, resume, diagnostics |
| `<leader>gt` | git status picker |
| `<leader>th` | colorscheme picker (choice persists across restarts) |
| `-` | Oil file explorer |
| `<C-n>` | file tree sidebar (reveals the current file) |
| `<leader>?` / `:Keys` | popup cheatsheet of all keys |
| `<leader>a` / `e` / `1`..`7` | harpoon add / menu / jump |
| `<leader>xx` `xX` `xs` `xl` `xq` | Trouble: diagnostics, buffer diagnostics, symbols, LSP, quickfix |
| `]h` `[h` `<leader>gp` `gs` `gr` `gb` | gitsigns: next/prev hunk, preview, stage, reset, blame |
| `gd` `gD` `<leader>D` `<leader>ra` `<leader>ca` `<leader>ih` | LSP: definition, declaration, type def, rename, code action, inlay hints |
| `grr` `gri` `gra` `grn` `grt` `gO` `K` | Neovim 0.12 default LSP maps |
| `<leader>fm` | format buffer (also on save; `:FormatToggle` global, `:FormatToggle!` buffer) |
| `<leader>h` / `<leader>v` | open/hide horizontal / vertical terminal (normal mode) |
| `<A-h>` / `<A-v>` / `<A-i>` | toggle horizontal / vertical / floating terminal (works inside the terminal too) |
| `<Esc><Esc>` / `<C-x>` (terminal) | leave terminal mode |
| `ys` `ds` `cs` | mini.surround add / delete / replace |

Terminals are persistent (the shell keeps running while hidden), never show in buffer lists, always open in terminal-insert mode,
and the floating one hides itself when you click elsewhere. Inside a terminal, hide it with the Alt key (space-prefixed maps
are normal-mode only so typing spaces in the shell never lags).

## Diagnostics display

Other lines show a one-line summary at the end of the line; the line under the cursor shows the full message
word-wrapped underneath it (`virtual_lines`). `]d`/`[d` jump between them, `<C-w>d` opens a float, `<leader>xx` lists all.

## Adding a plugin

- Permanent / one-off: drop a file in `lua/plugins/` returning a lazy.nvim spec (it is imported automatically).
- Per project: put a `.nvim.lua` in the project root (`exrc` is on; Neovim asks you to `:trust` it once).

## Updating and rollback

`:Update` (or `nvim-lean-update`, linked into `~/.local/bin` by `install.sh`) updates everything in one go: Neovim, the tree-sitter CLI,
plugins, Mason tools, treesitter parsers, `rust-analyzer`/`rustfmt`/`clippy`, the private JDK used by jdtls, then reports Go/Node/Java/rustup toolchains
(report only) and writes a health report to `~/.local/state/nvim-lean/health-<date>.txt`.
`:UpdateCheck` / `nvim-lean-update --check` only reports. A daily, non-blocking check at startup notifies once if Neovim
or any Mason package is outdated (lazy.nvim's own checker reports plugin updates).

Rollback:
- Plugins: each update first copies `lazy-lock.json` to `~/.local/state/nvim-lean/lock-backups/` (last 20 kept).
  Restore with `cp <backup> ~/nvim-lean/lazy-lock.json` then `:Lazy restore`. Or `git checkout lazy-lock.json`.
- Neovim: previous releases stay in `~/.local/opt/nvim-<tag>`; `ln -sfn ~/.local/opt/nvim-<old>/bin/nvim ~/.local/bin/nvim`.

Health report noise that the script filters out (all intentional): disabled node/python/perl/ruby providers; optional Mason
language package managers (luarocks, composer, php, julia, ...); `infocmp`/`TERM not set` (headless run); "Unknown filetype"
for template languages that servers list but Neovim cannot detect (gotmpl, mdx, ...); the empty `site/pack/core` dir;
conform's unused `prettier` fallback and blink's "providers may show as disabled" note.

## Notes

- `jdtls` >= 1.62 needs Java 25+. The updater keeps the latest Temurin LTS JDK in `~/.local/share/nvim-lean/jdk`
  (checksum-verified, previous kept as `jdk.prev`) and it is used for jdtls only (`JAVA_HOME`); system Java is untouched.
- `docker-compose.yml`/`compose.yaml` are detected as `yaml.docker-compose` (Neovim has no such detection) so the compose server attaches.
- `eslint` only attaches with an eslint config; `tailwindcss` only with a `tailwind.config.*` or a `package.json` that
  depends on tailwindcss (upstream's any-git-root fallback is overridden).
