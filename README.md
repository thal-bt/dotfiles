# dotfiles

Personal dotfiles for use in devcontainers. Currently holds:

- `git/gitconfig` — Git configuration and aliases
- `bin/` — custom CLI tools, symlinked into `~/.local/bin` by `install.sh`
  - `git-browse` — browse git history with fzf (`git browse`, see below)

Zsh support may be added later; the layout (`<tool>/file`, plus a plain
`install.sh`) is ready for it.

## Tools

### git-browse

Interactive `git log` browser built on [fzf](https://github.com/junegunn/fzf).
Run it as `git browse` from any repository. Optional niceties if present:
`diff-so-fancy` (prettier diffs) and a clipboard helper named `cb`
(copy commit SHA with Tab).

Vendored from [agross/dotfiles](https://github.com/agross/dotfiles)
(`git/bin/git-browse`).

### Installing fzf in a devcontainer

`git-browse` needs `fzf`. If your base image does not ship it, install it
with a devcontainer feature in the project's `devcontainer.json`:

```jsonc
{
  "name": "My project",
  "image": "mcr.microsoft.com/devcontainers/base:ubuntu",
  "features": {
    // fzf, pinned to major version 1 of the feature (see its docs for
    // a "version" option, e.g. "v0.72.0")
    "ghcr.io/jsburckhardt/devcontainer-features/fzf": {}
  }
}
```

Alternatively, without a feature, add it to the image or run
`apt-get install -y fzf` in a `postCreateCommand`.

## Installation

Run `./install.sh`. It is idempotent and:

1. symlinks `~/.gitconfig` to `git/gitconfig`,
2. symlinks every executable in `bin/` into `~/.local/bin`,
3. appends a guarded PATH block for `~/.local/bin` to `~/.bashrc`.

To update inside a devcontainer, pull the repo and re-run `./install.sh`.

## Using with Dev Containers

VS Code (and the `devcontainer` CLI) can clone this repository into every
devcontainer and run `install.sh` automatically.

### devcontainer.json

```jsonc
{
  // ...
  "dotfiles.repository": "https://github.com/YOUR-USER/dotfiles.git",
  "dotfiles.targetPath": "~/dotfiles",
  "dotfiles.installCommand": "~/dotfiles/install.sh"
}
```

`dotfiles.repository` can also be set as a user setting
(`dotfiles.repository`) or via `"customizations": { "codespaces": ... }`
for GitHub Codespaces; the JSON above works with the Dev Containers
extension and `devcontainer` CLI.

### GitHub Codespaces

Set repository `YOUR-USER/dotfiles` under
*Settings → Codespaces → Dotfiles repository* and enable
*Install dotfiles automatically*. Codespaces runs `install.sh` (or
`install`/`bootstrap.sh`, whichever exists first) automatically.

## Adding things later

- **CLI tool**: drop an executable into `bin/`, re-run `./install.sh`.
  Keep each tool self-contained (a `git-*` file automatically becomes a
  `git <name>` subcommand).
- **zsh**: add a `zsh/` directory with `zshrc` and extend `install.sh`
  with a symlink for `~/.zshrc`.
