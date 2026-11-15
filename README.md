# fish-git-updater

`pull_all_repos` — a fish function that recursively `git pull`s every repository
under a directory.

Fish port of the team's `pull_all_repos.sh` v1.2.0 (the fast, prune-based
version), with one difference: it's an autoloaded fish function, so you call it
from **any** directory and nothing has to sit in your git root.

## Install

With [Fisher](https://github.com/jorgebucaran/fisher):

```fish
fisher install lin-stephen/fish-git-updater
```

No Fisher yet? One line, then the above:

```fish
curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher
```

Fisher copies the files into `~/.config/fish/` and records the plugin in
`~/.config/fish/fish_plugins`. Fish autoloads it — no `source`, no restart.

```fish
fisher update lin-stephen/fish-git-updater   # pick up new versions
fisher remove lin-stephen/fish-git-updater   # uninstall
```

Requires fish 3.x or later and `git`. Tested on fish 4.9 / macOS.

## Install from a local clone

Use this if you want to read the code before running it, if your network can't
reach GitHub, or if you intend to change something.

```fish
git clone https://github.com/lin-stephen/fish-git-updater.git ~/projects/fish-git-updater
fisher install ~/projects/fish-git-updater
```

Fisher takes a local path as happily as a GitHub one; `fish_plugins` records the
path. To refresh after upstream changes:

```fish
git -C ~/projects/fish-git-updater pull
fisher update ~/projects/fish-git-updater
```

Note that Fisher only fetches from GitHub and gitlab.com — it has no support for
arbitrary git hosts, so a fork on a self-hosted GitLab has to be installed this
way.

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

## Contributing

Improvements welcome, from inside or outside the company — fork, branch, pull
request.

A Fisher install is a *copy*, so edits to your clone don't reach your shell
until you `fisher update`. While iterating it's easier to symlink:

```fish
fisher remove ~/projects/fish-git-updater
ln -sf ~/projects/fish-git-updater/functions/pull_all_repos.fish ~/.config/fish/functions/pull_all_repos.fish
ln -sf ~/projects/fish-git-updater/completions/pull_all_repos.fish ~/.config/fish/completions/pull_all_repos.fish
```

Then every save is live in a new shell. Switch back to
`fisher install ~/projects/fish-git-updater` when you're done.

Before opening a PR:

```fish
fish -n functions/pull_all_repos.fish   # syntax check
fish_indent -w functions/pull_all_repos.fish
```

and exercise it against a throwaway tree rather than your real repos — a few
clones of one upstream, one of them dirty, one under `node_modules` to confirm
pruning still skips it.

## License

[MIT](LICENSE)
