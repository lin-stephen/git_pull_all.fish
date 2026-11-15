# fish-git-updater

`pull_all_repos` — a fish function that recursively `git pull`s every repository
under a directory. Fish port of the team's `pull_all_repos.sh` v1.2.0
(the fast, prune-based version), with one difference: it is a function on your
`$PATH`-equivalent, so you call it from **any** directory and nothing has to sit
in your git root.

## Install

```fish
git clone <this repo> ~/projects/fish-git-updater
ln -sf ~/projects/fish-git-updater/pull_all_repos.fish ~/.config/fish/functions/pull_all_repos.fish
ln -sf ~/projects/fish-git-updater/pull_all_repos.completions.fish ~/.config/fish/completions/pull_all_repos.fish
```

Symlinks, so `git pull` on this repo updates the installed function. Fish
autoloads it — no `source`, no shell restart.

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
(no upstream, auth, etc.) — resolve those by hand.

Speed comes from a single `find` pass that prunes directories that never hold a
repo you care about: `node_modules bin obj .venv venv target dist packages .vs`.
Edit `prune_dirs` in `pull_all_repos.fish` to add your own noise directories.

Exit status is 0 only when every repo pulled cleanly.
