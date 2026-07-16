# Repository Guidelines

## File Change Boundaries

This agent **may write or modify files only within the current folder and its subfolders**. Files at or above the parent directory tree must not be changed unless the user explicitly accepts — always ask first.

- **Allowed** (write without asking): any file under the current working directory.
- **Read-only** (may view, but ask before modifying): any file outside the current working directory (parent, sibling, or unrelated paths).

## Project Structure & Module Organization

This repository is a Neovim configuration with `lazy.nvim` as the plugin manager.

```
~/.config/nvim/
├── init.lua             # Entry point; sets leader key, loads config and plugins
├── .vimrc               # Vim options sourced by init.lua (clipboard, line numbers, etc.)
├── HOTKEYS.md           # Reference table of custom key mappings
├── README.md            # Dependencies and feature overview
├── lua/
│   ├── config/          # Core settings (theme, search, LSP, debug, git, etc.)
│   │   ├── lazy.lua     # lazy.nvim bootstrap & plugin spec import
│   │   ├── lsp/         # LSP configuration + language adapters (php, python, ts, …)
│   │   └── debug/       # Debug adapter configuration
│   └── plugins/         # Plugin-specific specs (editor, lsp, git, themes, …)
└── lazy-lock.json       # Plugin lock file (auto-generated, git-committed)
```

- **Config modules** (`lua/config/*`) handle one concern each (theme, search, indent, etc.).
- **Plugin specs** (`lua/plugins/*`) declare plugins with `lazy.nvim`'s `{ import = "plugins" }` convention.
- **LSP adapters** (`lua/config/lsp/adapters/`) isolate per-language server setup.

## Build, Test, and Development Commands

This is a Lua-only configuration. There is no build step or test suite.

- **`nvim`** — Run Neovim with the current config to verify it loads without errors.
- **`:Lazy`** — Open the lazy.nvim plugin dashboard (check status, update plugins).
- **`:Lazy check`** — Check for plugin updates.
- **`:Lazy clean`** — Remove unused plugin directories.
- **`nvim -c ':checkhealth'`** — Run Neovim's health check to diagnose configuration issues.

## Coding Style & Naming Conventions

- **Indentation**: 2 spaces. No tabs.
- **Language**: Lua (for Neovim config). Vimscript only in `.vimrc` for legacy options.
- **Naming**:
  - Lua files: `snake_case.lua` (e.g., `autocompletion.lua`, `code-style.lua`).
  - Module directories: `snake_case` (e.g., `lsp/adapters/`).
  - Keymaps: describe the mapping, not the keys (e.g., `<leader>ff` = "Search in files").
- **Formatting**: No automatic formatter configured. Follow existing style (2-space indent, lowercase with underscores).
- **Comments**: Use `--` for Lua comments. Prefer concise inline comments over block comments unless documenting intent.

## Testing Guidelines

There are no automated tests for this configuration. Validation is manual:

1. Open Neovim and observe startup messages for errors.
2. Run `:checkhealth` to verify plugin and language server integration.
3. Test LSP features on a file of the relevant language (e.g., `.ts`, `.py`, `.php`).
4. Verify custom keymaps work as documented in `HOTKEYS.md`.

If adding a new feature, also add or update the relevant section in `HOTKEYS.md` or `README.md`.

## Commit & Pull Request Guidelines

This is a personal config, but conventions from Git history apply:

- **Commit messages**: Short, imperative, and descriptive of the change (e.g., `Fix <leader>c being slow`, `Add neogit`, `Map q to quit current window`). No commit body unless necessary.
- **Scope**: One logical change per commit. No unrelated edits in the same commit.
- **Pull requests**: Not actively used (single-contributor repo). If contributing via fork, describe what the change does and why, and attach a screenshot if it affects the UI.
