# dotfiles

My personal dotfiles, managed with [chezmoi](https://www.chezmoi.io/).

## Install

Clone the repo into chezmoi's source directory without touching `$HOME` yet:

```sh
chezmoi init git@github.com:ahmadmuqri0/dotfiles.git
```

Then apply only the configs you want. `chezmoi apply` takes the **target**
path, which is where the file ends up in `$HOME`, not the name of the source file:

```sh
chezmoi diff  ~/.zshrc          # preview the change first
chezmoi apply ~/.zshrc          # apply a single file
chezmoi apply ~/.config/zsh     # apply a whole directory
chezmoi apply ~/.zshenv ~/.zshrc ~/.config/zsh   # several at once
```

Add `-v` to see what gets written, or `--dry-run` to see what would be written
without changing anything.

To apply everything at once:

```sh
chezmoi apply
```

> [!NOTE]
> The zsh files depend on each other. `.zshrc` uses the XDG variables set in
> `.zshenv` and sources every file in `~/.config/zsh/`. For a working shell,
> apply all three together:
> `chezmoi apply ~/.zshenv ~/.zshrc ~/.config/zsh`.

Plugins are cloned automatically on the first shell start (see [Plugins](#plugins)).

## Layout

```
.
├── dot_zshenv                  → ~/.zshenv          XDG dirs, PATH, MANPAGER
├── dot_zshrc                   → ~/.zshrc           history, options, completion, sources the rest
└── dot_config/zsh/             → ~/.config/zsh/
    ├── aliases.zsh             general aliases (eza, bat, rg, nixos-rebuild, ...)
    ├── git.zsh                 git aliases
    ├── fzf.zsh                 fzf defaults, previews and the Ctrl+F widget
    ├── bindings.zsh            vi-mode cursors and key bindings
    ├── plugins.zsh             tiny built-in plugin loader
    └── prompt.zsh              starship prompt
```

`README.md` is listed in `.chezmoiignore`, so it is never copied into `$HOME`.

## Requirements

| Tool                                               | Used for                                                  |
| -------------------------------------------------- | --------------------------------------------------------- |
| `zsh`                                              | the shell                                                 |
| `git`                                              | cloning and updating plugins                              |
| [`starship`](https://starship.rs)                  | prompt                                                    |
| [`zoxide`](https://github.com/ajeetdsouza/zoxide)  | smarter `cd` (`z`)                                        |
| [`fnm`](https://github.com/Schniz/fnm)             | Node.js version manager                                   |
| [`fzf`](https://github.com/junegunn/fzf)           | fuzzy finder (key bindings sourced from `/usr/share/fzf`) |
| [`fd`](https://github.com/sharkdp/fd)              | file listing for fzf                                      |
| [`bat`](https://github.com/sharkdp/bat)            | `cat` replacement, fzf previews, man pager                |
| [`eza`](https://github.com/eza-community/eza)      | `ls` / `tree` replacement                                 |
| [`ripgrep`](https://github.com/BurntSushi/ripgrep) | `grep` replacement                                        |

Optional, only needed for their aliases: `fastfetch`, `go-task`, `php`, NixOS.

## Highlights

### Environment (`.zshenv`)

- XDG directories (`XDG_CONFIG_HOME`, `XDG_CACHE_HOME`, `XDG_DATA_HOME`, `XDG_STATE_HOME`).
- `PATH` additions for `~/.local/bin`, Composer, Bun, Go, opencode, fnm and pnpm.
- `man` pages rendered through `bat`.

### Shell (`.zshrc`)

- 100k-line shared history stored in `$XDG_STATE_HOME/zsh/history`, with duplicates ignored.
- `AUTOCD`, no beep, numeric glob sorting.
- Menu-style, case-insensitive completion; the dump file lives in `$XDG_CACHE_HOME`.

### Plugins

`plugins.zsh` contains a small loader instead of a plugin manager. Each plugin
is shallow-cloned into `~/.local/share/zsh/plugins` the first time it is needed.

- [fast-syntax-highlighting](https://github.com/zdharma-continuum/fast-syntax-highlighting)
- [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions)
- [zsh-history-substring-search](https://github.com/zsh-users/zsh-history-substring-search)
- [zsh-vi-mode](https://github.com/jeffreytse/zsh-vi-mode)
- [fzf-tab](https://github.com/Aloxaf/fzf-tab)

Update all of them with:

```sh
zplugin-update
```

To add a plugin, append a line to `plugins.zsh`:

```zsh
_zplugin_load <github-user> <repo-name>
```

### Key bindings

| Key                 | Action                                  |
| ------------------- | --------------------------------------- |
| `Ctrl+→` / `Ctrl+←` | move forward / back one word            |
| `↑` / `↓`           | history substring search                |
| `Ctrl+T`            | fzf file picker (includes hidden files) |
| `Ctrl+F`            | fzf file picker (excludes hidden files) |
| `Ctrl+R`            | fzf history search                      |
| `Ctrl+\`            | toggle autosuggestions                  |

vi-mode uses a beam cursor in insert mode and a block cursor in normal/visual mode.

### Aliases

General:

| Alias                             | Command                                            |
| --------------------------------- | -------------------------------------------------- |
| `c` / `e`                         | `clear` / `exit`                                   |
| `ls`, `ll`                        | `eza` with icons, git status and directories first |
| `tree`                            | `eza --tree`                                       |
| `cat`                             | `bat`                                              |
| `grep`                            | `rg`                                               |
| `mkdir`                           | `mkdir -pv`                                        |
| `artisan`                         | `php artisan`                                      |
| `sail`                            | Laravel Sail (local `./sail` or `vendor/bin/sail`) |
| `task`                            | `go-task`                                          |
| `fetch`                           | `fastfetch`                                        |
| `rebuild-switch` / `rebuild-test` | `nixos-rebuild switch/test --flake ~/Nix`          |

Git (oh-my-zsh style), for example:

| Alias               | Command                           |
| ------------------- | --------------------------------- |
| `gst` / `gss`       | `git status` / `git status -s`    |
| `ga`                | `git add`                         |
| `gc` / `gcmsg`      | `git commit -v` / `git commit -m` |
| `gd` / `gdc`        | `git diff` / `git diff --cached`  |
| `gp` / `gl` / `gup` | push / pull / pull --rebase       |
| `glo` / `glgg`      | oneline log / graph log           |
| `gwip` / `gunwip`   | make / undo a `--wip--` commit    |

See [`dot_config/zsh/git.zsh`](dot_config/zsh/git.zsh) for the full list.

## Everyday chezmoi commands

```sh
chezmoi edit ~/.zshrc        # edit the source file
chezmoi diff                 # preview what would change
chezmoi apply                # write changes to $HOME
chezmoi add ~/.config/foo    # start tracking a new file
chezmoi cd                   # open a shell in the source directory
```
