# fish-git-updater

`pull_all_repos` — a fish function that recursively `git pull`s every repository
under a directory.

Fish port of the team's `pull_all_repos.sh` v1.2.0 (the fast, prune-based
version), with one difference: it's an autoloaded fish function, so you call it
from **any** directory and nothing has to sit in your git root.

## Install

Packaged as a [Fisher](https://github.com/jorgebucaran/fisher) plugin.

Don't have Fisher yet:

```fish
curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher
```

Then, from a GitHub remote:

```fish
fisher install <user>/fish-git-updater
```

Or from a local clone — this is the route for our self-hosted GitLab, since
Fisher can only fetch from GitHub and gitlab.com:

```fish
git clone <repo-url> ~/projects/fish-git-updater
fisher install ~/projects/fish-git-updater
```

Fisher copies the files into `~/.config/fish/` and records the plugin in
`~/.config/fish/fish_plugins`. Fish autoloads it — no `source`, no restart.

Update / remove:

```fish
git -C ~/projects/fish-git-updater pull   # local installs: refresh the source first
fisher update ~/projects/fish-git-updater
fisher remove ~/projects/fish-git-updater
```

### Hacking on it

A local Fisher install is a copy, so edits to the repo don't take effect until
you `fisher update`. If you're changing the function often, symlink instead:

```fish
fisher remove ~/projects/fish-git-updater
ln -sf ~/projects/fish-git-updater/functions/pull_all_repos.fish ~/.config/fish/functions/pull_all_repos.fish
ln -sf ~/projects/fish-git-updater/completions/pull_all_repos.fish ~/.config/fish/completions/pull_all_repos.fish
```

## Use

```fish
pull_all_repos                   # every repo under the current directory
pull_all_repos ~/titansoft/git   # every repo under that directory
pull_all_repos . --rebase        # extra args are forwarded to git pull
pull_all_repos --version
pull_all_repos --help
```

Each repo is pulled with `--autostash`. At the end you get a count plus two
lists: repos that ended in conflicts, and repos that failed for other reasons
(no upstream, auth, etc.) — resolve those by hand. Exit status is 0 only when
every repo pulled cleanly.

Speed comes from a single `find` pass that prunes directories that never hold a
repo you care about: `node_modules bin obj .venv venv target dist packages .vs`.
Edit `prune_dirs` in `functions/pull_all_repos.fish` to add your own noise
directories.

## Layout

```
functions/pull_all_repos.fish     the function
completions/pull_all_repos.fish   tab completions
```
