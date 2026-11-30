# Neovim configuration

Portable Neovim configuration managed by [lazy.nvim](https://github.com/folke/lazy.nvim).

Git stores the configuration and plugin lockfile, not the editor itself, downloaded plugins, compiled parsers, caches, or machine-specific backups. Install the prerequisites on each machine; lazy.nvim downloads the plugins and nvim-treesitter builds the Lua parser there.

## Requirements

- Neovim **0.12 or newer** for the configured nvim-treesitter `main` API. Tested with **0.12.6**.
- Tree-sitter CLI **0.26.1 or newer** on `PATH`. Tested with **0.27.2**; follow nvim-treesitter's guidance to use a native package or official release binary, not npm.
- Git, a C compiler (`cc`, GCC, or Clang), Make, `curl`, and `tar`.
- `ripgrep` (`rg`) for Telescope live grep. `fd`/`fdfind` is optional for file discovery.
- Internet access on first installation and when updating plugins/parsers.

Get Neovim from its [official installation instructions](https://neovim.io/doc/install/) and the CLI from [Tree-sitter releases](https://github.com/tree-sitter/tree-sitter/releases). Check the available versions before using your OS packages: an older distro package may not satisfy the minimums. Home-directory installs from release archives are not updated by `apt`.

These installation commands target Linux/macOS, using Neovim's default `~/.config/nvim` location. If you set `XDG_CONFIG_HOME`, use `$XDG_CONFIG_HOME/nvim` instead.

## Install on another machine

After installing the prerequisites:

```sh
nvim --version
tree-sitter --version
```

Clone this repository (skip this if you already have a clone):

```sh
git clone https://github.com/rmace001/AGENTS.git "$HOME/src/AGENTS"
```

Back up any existing configuration, then link this directory into Neovim's config location (or run the repo's `install.sh`, which links this and the other configs; see [../README.md](../README.md)). Adjust the source path if you cloned somewhere else:

```sh
mkdir -p "$HOME/.config"
if [ -e "$HOME/.config/nvim" ] || [ -L "$HOME/.config/nvim" ]; then
  mv "$HOME/.config/nvim" "$HOME/.config/nvim.backup.$(date +%Y%m%d-%H%M%S)"
fi
ln -s "$HOME/src/AGENTS/configs/nvim" "$HOME/.config/nvim"
```

Install/restore the plugin versions recorded in the lockfile, then wait for the Lua parser to finish installing:

```sh
nvim --headless '+Lazy! restore' +qa
nvim --headless '+lua require("nvim-treesitter").install({"lua"}):wait(300000)' +qa
```

Open a Lua file and check the setup:

```sh
nvim "$HOME/.config/nvim/init.lua"
```

Inside Neovim:

- `:Lazy` shows installed plugins.
- `:checkhealth nvim-treesitter` checks parser tooling.
- `:Inspect` shows highlight information at the cursor.
- `:InspectTree` shows the syntax tree for the current file.

A successful launch alone does not prove every plugin configured successfully: read any startup errors. If the parser is still installing during an interactive first launch, reopen the Lua file after installation finishes.

## What is in here?

| File | Purpose |
| --- | --- |
| `init.lua` | Loads options, keybindings, and the plugin manager. |
| `lua/config/options.lua` | Line numbers, cursor highlighting, and indentation width. |
| `lua/config/keybinds.lua` | Sets Space as the leader key and adds the file-explorer mapping. |
| `lua/config/lazy.lua` | Bootstraps lazy.nvim and imports plugin specs. |
| `lua/plugins/colors.lua` | Tokyo Night colors, transparent background, and the status line. |
| `lua/plugins/telescope.lua` | File/buffer/help search and live grep, with a compiled FZF extension. |
| `lua/plugins/harpoon.lua` | Project bookmarks, direct jumps, and a searchable Telescope picker. |
| `lua/plugins/treesitter.lua` | Installs the Lua parser and enables Lua highlighting and experimental Tree-sitter indentation. |
| `lazy-lock.json` | Records exact plugin commits for repeatable restores. |

Tree-sitter understands source-code structure. Its parser turns a Lua file into a syntax tree; highlight queries identify things such as strings and function calls; Neovim applies highlight groups; the colorscheme supplies the colors.

The config uses the rewritten nvim-treesitter `main` API, not the old `require('nvim-treesitter.configs').setup(...)` API. It currently enables Tree-sitter only for **Lua**. Automatic HTML tag closing is not configured.

## Keybindings

The leader key is **Space**. Press the keys in sequence in normal mode:

| Keys | Action |
| --- | --- |
| `Space c d` | Open Neovim's directory explorer. |
| `Space f f` | Find files. |
| `Space f g` | Search text in the current working directory. |
| `Space f b` | Find an open buffer. |
| `Space f h` | Search help tags. |
| `Space a` | Bookmark the current file in Harpoon. |
| `Ctrl-E` | Search Harpoon bookmarks with Telescope. |
| `Space h` | Open Harpoon's native editable quick menu. |
| `Space 1` / `Space 2` | Jump directly to bookmark slot 1 / 2. |

Harpoon is your small, persistent list of frequently used files; Telescope is a searchable window into that list. Open a project from its root directory (`cd /path/to/project && nvim`), open a file, and press `Space a`. Repeat for another file, then press `Ctrl-E`. Type to filter, use `Ctrl-N`/`Ctrl-P` to move, and press Enter to open the selected file. In Telescope's default insert mode, press `Ctrl-C` to close, or Escape to enter normal mode and then Escape again to close. These are the default Telescope mappings, not additional Harpoon configuration.

Harpoon uses the current working directory as its default project key, so opening Neovim in a different directory gives you a different bookmark list. `Space h` remains the native quick menu for editing/reordering the list; it is intentionally different from the Telescope picker. Ctrl-E is registered through Lazy's `keys` table so it works even before Harpoon has loaded. The integration declares Telescope as a dependency and skips empty bookmark slots. An empty list shows instructions instead of an empty picker. Telescope may hide the preview in a narrow terminal.

## Update and sync between machines

1. Pull repository changes with `git pull --ff-only` from the clone when your local changes are committed or otherwise safely handled.
2. Run `:Lazy restore` to use the plugin versions in `lazy-lock.json`, then `:TSUpdate` to align installed parsers with that plugin version. Wait for completion and restart Neovim.
3. To deliberately upgrade plugins instead, run `:Lazy update`. The Tree-sitter build hook runs `:TSUpdate`; the plugin lockfile changes when versions change.
4. Review and commit intentional config and lockfile changes, then push. On other machines, pull and restore rather than independently updating everything.

Because the config directory is a symlink, edits through `~/.config/nvim` change the files in your clone directly. On the original machine this configuration was copied from, the live config remains a separate directory unless you choose to link it too.

The editor, Tree-sitter CLI, plugin manager/plugins, and parsers have separate update mechanisms. Keep the editor/CLI compatible with the plugin's current requirements, and test after updates. A plugin lockfile pins plugin commits, not editor or CLI binaries.

To enable another language, add its parser name to `install({ 'lua' })` and its Neovim filetype to the `FileType` pattern in `lua/plugins/treesitter.lua` (use a list for multiple filetypes). Parser names and filetypes can differ. Run `:TSInstall <parser>` and reopen the file after installation.
