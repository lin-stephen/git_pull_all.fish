# git_pull_all.fish

Fish functions that walk a directory tree, find every git repository under it,
and bring you up to date with their remotes — from **any** directory, with
nothing sitting in your git root.

Two commands, each honest about what it does:

| Command | Action | Touches your working tree? |
|---|---|---|
| `git_sync_all` | `git fetch --all --prune` in every repo, in parallel, then reports how far each one sits from its upstream | No |
| `git_sync_all --ff` | the same, then fast-forwards the branches where that is safe | Only by fast-forward |
| `git_pull_all` | `git pull --autostash` in every repo, one at a time | Yes |

`git_sync_all` is the one to reach for. Fetch only writes to `.git`, so a sweep
across dozens of repos cannot produce a conflict, cannot create a merge commit
you did not plan, and is safe in a repo with dirty files or a detached HEAD.
You then see what changed and decide what to merge.

Fish port of the team's `pull_all_repos.sh` v1.2.0 (the fast, prune-based
version).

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

Requires fish 3.1 or later and `git`. Tested on fish 4.10 / macOS.

The repository keeps its original name, so the install line above does not
change. Only the command inside it is new.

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
git_sync_all                       # survey every repo under the current directory
git_sync_all ~/titansoft/git       # survey every repo under that directory
git_sync_all ~/titansoft/git --ff  # and fast-forward the ones that are safe
git_sync_all . -j 16               # 16 parallel fetches instead of 8
git_sync_all . --tags              # extra args are forwarded to git fetch
git_sync_all --help
```

One line per repository, then a summary:

```
  current      ~/titansoft/git/alpha    main
  behind 3     ~/titansoft/git/bravo    main
  ahead 2      ~/titansoft/git/charlie  main  unpushed commits
  diverged     ~/titansoft/git/delta    main  +1 -4, merge or rebase by hand
  no upstream  ~/titansoft/git/echo     wip
  detached     ~/titansoft/git/foxtrot  HEAD is not on a branch
  FAILED       ~/titansoft/git/golf     fatal: could not read Username for ...
```

Exit status is 0 only when every fetch succeeded. Being behind, ahead, or
diverged is information, not a failure.

### Fast-forwarding

`--ff` advances a repo only when all three hold:

1. the branch is behind its upstream,
2. it holds no local commits of its own, and
3. its tracked files are clean.

Anything else is reported and left alone. That covers almost every real sweep,
and it gives you the result of a pull with none of the conflict risk. A repo it
skips tells you why: `dirty, not fast-forwarded`.

### Still want a pull?

```fish
git_pull_all                   # every repo under the current directory
git_pull_all ~/titansoft/git   # every repo under that directory
git_pull_all . --rebase        # extra args are forwarded to git pull
```

`git_pull_all` is `git_sync_all --pull`. Each repo is pulled with `--autostash`,
one at a time. At the end you get a count plus two lists: repos that ended in
conflicts, and repos that failed for other reasons (no upstream, auth, etc.).
Exit status is 0 only when every repo pulled cleanly.

This is exactly what `git_pull_all` did before v4.0.0, down to the output. The
name kept its old behaviour on purpose: a `git_pull_all` that quietly stopped
pulling would leave your repos behind with no warning.

`pull_all_repos` still works too, as an alias for `git_pull_all`, so anyone used
to the original shell script's name can keep typing it.

## Speed

Discovery is a single `find` pass that prunes directories that never hold a repo
you care about: `node_modules bin obj .venv venv target dist packages .vs`. Edit
`prune_dirs` in `functions/git_sync_all.fish` to add your own noise directories.

Fetching is network-bound, so it runs 8 repos at a time. Raise or lower that
with `-j`. Pulls stay sequential: a pull writes to the working tree, and running
many at once makes a failure harder to read and harder to undo.

## Layout

```
functions/git_sync_all.fish          the command: argument handling, discovery
functions/_git_sync_all_survey.fish  fetch everything, report upstream distance
functions/_git_sync_all_fetch.fish   the sh program that fetches one repo
functions/_git_sync_all_line.fish    print one aligned, coloured report line
functions/_git_sync_all_pull.fish    the --pull path
functions/git_pull_all.fish          pulls, as it always has
functions/pull_all_repos.fish        alias for the old name
completions/git_sync_all.fish        tab completions
completions/git_pull_all.fish        tab completions, without the fetch-only flags
```

## Contributing

Improvements welcome, from inside or outside the company — fork, branch, pull
request.

A Fisher install is a *copy*, so edits to your clone don't reach your shell
until you `fisher update`. While iterating it's easier to point fish at the
clone:

```fish
fisher remove ~/projects/git_pull_all.fish
set -U fish_function_path ~/projects/git_pull_all.fish/functions $fish_function_path
set -U fish_complete_path ~/projects/git_pull_all.fish/completions $fish_complete_path
```

Then every save is live in a new shell. Switch back to
`fisher install ~/projects/git_pull_all.fish` when you're done, and drop those
two paths from the universal variables.

Conventions this plugin follows, matching fish and the wider plugin ecosystem:
public commands get plain names, and every internal helper is prefixed
`_git_sync_all_*` so it stays out of the global namespace.

Before opening a PR:

```fish
for f in functions/*.fish completions/*.fish
    fish -n $f; or echo "syntax error: $f"
end
fish_indent -w functions/*.fish completions/*.fish
```

and exercise it against a throwaway tree rather than your real repos. A useful
one holds a clone that is behind, one that is behind *and* dirty, one with a
local commit, one that has diverged, one on a branch with no upstream, one with
a detached HEAD, one whose remote URL is broken, and one under `node_modules` to
confirm pruning still skips it.

## License

[MIT](LICENSE)
