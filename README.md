# git_pull_all.fish

`git_pull_all` — a fish function that recursively `git pull`s every repository
under a directory.

Fish port of the team's `pull_all_repos.sh` v1.2.0 (the fast, prune-based
version), with one difference: it's an autoloaded fish function, so you call it
from **any** directory and nothing has to sit in your git root.

## Install

With [Fisher](https://github.com/jorgebucaran/fisher):

```fish
fisher install lin-stephen/git_pull_all.fish
```

No Fisher yet? One line, then the above:

```fish
curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher
```

Fisher copies the files into `~/.config/fish/` and records the plugin in
`~/.config/fish/fish_plugins`. Fish autoloads it — no `source`, no restart.

```fish
fisher update lin-stephen/git_pull_all.fish   # pick up new versions
fisher remove lin-stephen/git_pull_all.fish   # uninstall
```

Requires fish 3.x or later and `git`. Tested on fish 4.9 / macOS.

## Install from a local clone

Use this if you want to read the code before running it, if your network can't
reach GitHub, or if you intend to change something.

```fish
git clone https://github.com/lin-stephen/git_pull_all.fish.git ~/projects/git_pull_all.fish
fisher install ~/projects/git_pull_all.fish
```

Fisher takes a local path as happily as a GitHub one; `fish_plugins` records the
path. To refresh after upstream changes:

```fish
git -C ~/projects/git_pull_all.fish pull
fisher update ~/projects/git_pull_all.fish
```

Note that Fisher only fetches from GitHub and gitlab.com — it has no support for
arbitrary git hosts, so a fork on a self-hosted GitLab has to be installed this
way.

## Use

```fish
git_pull_all                   # every repo under the current directory
git_pull_all ~/titansoft/git   # every repo under that directory
git_pull_all . --rebase        # extra args are forwarded to git pull
git_pull_all --version
git_pull_all --help
```

Each repo is pulled with `--autostash`. At the end you get a count plus two
lists: repos that ended in conflicts, and repos that failed for other reasons
(no upstream, auth, etc.) — resolve those by hand. Exit status is 0 only when
every repo pulled cleanly.

Speed comes from a single `find` pass that prunes directories that never hold a
repo you care about: `node_modules bin obj .venv venv target dist packages .vs`.
Edit `prune_dirs` in `functions/git_pull_all.fish` to add your own noise
directories.

`pull_all_repos` still works as an alias, so anyone used to the original shell
script's name can keep typing it.

Note that no fish function can be reached as a git subcommand: `git pull-all`
won't work, because git only finds subcommands as `git-*` executables on
`PATH`. The `git_` prefix is there so `git_`<kbd>Tab</kbd> finds the command
when you forget its name.

## Layout

```
functions/git_pull_all.fish       the function
functions/pull_all_repos.fish     alias for the old name
completions/git_pull_all.fish     tab completions
```

## Contributing

Improvements welcome, from inside or outside the company — fork, branch, pull
request.

A Fisher install is a *copy*, so edits to your clone don't reach your shell
until you `fisher update`. While iterating it's easier to symlink:

```fish
fisher remove ~/projects/git_pull_all.fish
ln -sf ~/projects/git_pull_all.fish/functions/git_pull_all.fish ~/.config/fish/functions/git_pull_all.fish
ln -sf ~/projects/git_pull_all.fish/completions/git_pull_all.fish ~/.config/fish/completions/git_pull_all.fish
```

Then every save is live in a new shell. Switch back to
`fisher install ~/projects/git_pull_all.fish` when you're done.

Conventions this plugin follows, matching fish and the wider plugin ecosystem:
one public command named after the repo, and any internal helper prefixed
`_git_pull_all_*` so it stays out of the global namespace.

Before opening a PR:

```fish
fish -n functions/git_pull_all.fish   # syntax check
fish_indent -w functions/git_pull_all.fish
```

and exercise it against a throwaway tree rather than your real repos — a few
clones of one upstream, one of them dirty, one under `node_modules` to confirm
pruning still skips it.

## License

[MIT](LICENSE)
