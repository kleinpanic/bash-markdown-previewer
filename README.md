# Vimwiki Markdown Utilities

[![CI](https://github.com/kleinpanic/bash-markdown-previewer/actions/workflows/ci.yml/badge.svg)](https://github.com/kleinpanic/bash-markdown-previewer/actions/workflows/ci.yml)

A Bash script and a pair of Neovim keybindings for previewing a Markdown Vimwiki as HTML. `pandoc` does the conversion, `style.css` styles the output (a dark Catppuccin-style theme), and the result opens in qutebrowser or any browser you choose.

## What's in the repo

| File | Purpose |
| --- | --- |
| `vimwiki-markdown-preview.sh` | Converts the whole wiki or a single Markdown file to HTML and opens it |
| `keybindings.lua` | Neovim keymaps that call the script |
| `style.css` | Stylesheet linked into every generated page |
| `tests/` | Sample wiki and the offline smoke test that CI runs |

## Requirements

- `bash` 4.3 or newer
- `pandoc`
- `rsync`
- `find`, `sed`, `grep`, `diff`, `basename`, `mkdir` (present on any Linux)
- `qutebrowser`, or another browser set with `VIMWIKI_BROWSER` (see below)
- Neovim with Vimwiki using Markdown syntax, for the keybindings

On Debian/Ubuntu:

```bash
sudo apt install pandoc rsync qutebrowser
```

## Install

```bash
git clone https://github.com/kleinpanic/bash-markdown-previewer.git
cd bash-markdown-previewer

# The keybindings expect the script here
mkdir -p ~/.config/nvim/scripts
cp vimwiki-markdown-preview.sh ~/.config/nvim/scripts/

# The script looks for the stylesheet here (override with VIMWIKI_CSS)
mkdir -p ~/.local/share/nvim
cp style.css ~/.local/share/nvim/style.css

# Make the keybindings available to Neovim
mkdir -p ~/.config/nvim/lua
cp keybindings.lua ~/.config/nvim/lua/vimwiki_preview.lua
```

Then load it from your `init.lua`:

```lua
require('vimwiki_preview')
```

You can also paste the contents of `keybindings.lua` straight into `init.lua`. If you put the script somewhere else, change `script_path` in both functions in `keybindings.lua`.

## Keybindings

Both are normal-mode mappings defined in `keybindings.lua`:

| Keys | Function | What it does |
| --- | --- | --- |
| `<leader>mip` | `VimwikiMarkdownPreview()` | Runs the script with `--index-wiki`: converts the wiki and opens `index.html` |
| `<leader>mp` | `VimwikiConvertCurrent()` | Runs the script with `--convert` on the current buffer (must be a `.md` file) and opens the result |

## Usage

```bash
vimwiki-markdown-preview.sh --index-wiki   # or -iw
vimwiki-markdown-preview.sh --convert FILE # or -c FILE
vimwiki-markdown-preview.sh --help         # or -h
vimwiki-markdown-preview.sh --version      # or -V
```

### `--index-wiki`

1. Mirrors the wiki into `/tmp/vimwikihtml` with `rsync` (only `.md`, `.pdf`, `.png`, `.jpg`, `.jpeg` and `.gif` files).
2. Converts each new or changed `.md` file to HTML with `pandoc`, up to 4 at a time. Unchanged files are skipped on later runs.
3. Rewrites wiki links without an extension (`[Notes](notes)`) to point at the `.html` page, and prefixes absolute image paths with `/tmp/vimwikihtml`.
4. Removes the HTML for pages you deleted from the wiki.
5. Converts `index.md` and opens `/tmp/vimwikihtml/index.html` in the browser. The wiki must have an `index.md` at its root.

The page title comes from a `title:` line in the file, or the file name if there is none.

### `--convert FILE`

Copies one Markdown file to `/tmp/markdowndump/`, converts it to HTML there and opens it in the browser. File names may only contain letters, digits, `.`, `_` and `-`; other names are skipped with a warning.

### Configuration

| Variable | Default | Meaning |
| --- | --- | --- |
| `VIMWIKI_DIR` | `~/vimwiki` | Wiki source directory |
| `VIMWIKI_CSS` | `~/.local/share/nvim/style.css` | Stylesheet linked into each page (pages are built unstyled if it's missing) |
| `VIMWIKI_BROWSER` | `qutebrowser` | Command used to open the HTML |

Logs go to `/tmp/vimwikihtml/conversion.log` and `/tmp/vimwikihtml/error.log`.

## Testing

```bash
bash tests/smoke.sh
```

This converts the sample wiki in `tests/wiki` offline; no browser is opened. CI also runs ShellCheck, `bash -n` and a LuaJIT syntax check on `keybindings.lua`.

## Troubleshooting

- **"Script not found"** in Neovim: the script isn't at `~/.config/nvim/scripts/vimwiki-markdown-preview.sh`, or `script_path` in `keybindings.lua` doesn't match where you put it.
- **"Current file is not a Markdown file"**: `<leader>mp` only works on `.md` buffers.
- **"'index.md.old' not found"**: the wiki has no `index.md` at its root, or `VIMWIKI_DIR` points at the wrong place.
- **Browser doesn't open**: install qutebrowser or set `VIMWIKI_BROWSER`, for example `export VIMWIKI_BROWSER=firefox`.

## Contribution

Issues and pull requests are welcome.

## License

MIT. See [LICENSE](LICENSE).
