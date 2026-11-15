# git_pull_all.fish
# Recursively git pull every repository under a directory (default: cwd),
# then report repos that ended with conflicts or other failures.
#
# Fish port of pull_all_repos.sh v1.2.0 — callable from any directory.
#
# Changelog:
#   3.0.0 - 2026-11-15  Rename the command to git_pull_all (git_<TAB> finds it);
#                       pull_all_repos kept as an alias.
#   2.0.0 - 2026-11-15  Fish function; runs from anywhere, no script file in
#                       the git root. Based on pull_all_repos.sh v1.2.0.
#   1.2.0 - 2026-07-20  Faster discovery: single find pass that prunes heavy
#                       build/dependency dirs (node_modules, bin, obj, ...)
#   1.1.0 - 2026-04-01  Add --autostash to git pull
#   1.0.0 - 2026-04-01  Initial version

function git_pull_all --description "git pull every repo under a directory (recursive)"
    set -l script_version 3.0.0

    switch "$argv[1]"
        case -v --version
            echo "git_pull_all v$script_version"
            return 0
        case -h --help
            echo "Usage: git_pull_all [DIR] [git-pull-options...]"
            echo
            echo "  Recursively finds every git repo under DIR (default: current"
            echo "  directory) and runs 'git pull --autostash' in each one."
            echo "  Repos with conflicts or other failures are listed at the end."
            echo
            echo "  -v, --version   print version"
            echo "  -h, --help      print this help"
            echo
            echo "Examples:"
            echo "  git_pull_all                  # pull everything under cwd"
            echo "  git_pull_all ~/titansoft/git  # pull everything under that dir"
            echo "  git_pull_all . --rebase       # extra args go to git pull"
            return 0
    end

    # First argument is the root only when it isn't an option.
    set -l root .
    if set -q argv[1]; and not string match -q -- '-*' $argv[1]
        set root $argv[1]
        set -e argv[1]
    end

    if not test -d $root
        echo "Error: root path '$root' is not a directory." >&2
        return 1
    end

    # Heavy directories that never hold a repository we care about. Pruning them
    # keeps `find` from descending into huge trees and is the bulk of the speedup.
    # Add project-specific noise dirs here (e.g. .gradle, __pycache__) as needed.
    set -l prune_dirs node_modules bin obj .venv venv target dist packages .vs

    # Assemble the prune predicate: ( -name a -o -name b -o ... )
    set -l prune_expr
    for d in $prune_dirs
        set -a prune_expr -name $d -o
    end
    set -e prune_expr[-1] # drop the trailing -o

    # Single traversal: skip the heavy dirs entirely, otherwise print each .git
    # (matching both real repos and submodule/worktree .git *files*) and don't
    # descend into it. One pass -> no duplicates, so no sort -u needed.
    set -l git_entries (
        find $root \
            "(" -type d "(" $prune_expr ")" -prune ")" \
            -o "(" -name .git -print0 -prune ")" | string split0
    )

    if test (count $git_entries) -eq 0
        echo "No git repositories found under '$root'."
        return 0
    end

    set -l conflict_repos
    set -l other_failures
    set -l pulled 0

    for git_path in $git_entries
        set -l repo (string replace -r '/\.git$' '' -- $git_path)

        test -d $repo; or continue

        echo "=== Pulling $repo ==="

        if git -C $repo -c color.ui=always pull --autostash $argv
            set pulled (math $pulled + 1)
        else if test -n (git -C $repo diff --name-only --diff-filter=U | string collect --allow-empty)
            set -a conflict_repos $repo
        else
            set -a other_failures $repo
        end
        echo
    end

    echo "Pulled $pulled of "(math $pulled + (count $conflict_repos) + (count $other_failures))" repositories."
    echo

    if test (count $conflict_repos) -gt 0
        echo "Repositories with pull conflicts:"
        for repo in $conflict_repos
            echo "- $repo"
        end
    else
        echo "No repositories encountered pull conflicts."
    end

    if test (count $other_failures) -gt 0
        echo
        echo "Repositories with other pull failures:"
        for repo in $other_failures
            echo "- $repo"
        end
    end

    test (count $conflict_repos) -eq 0; and test (count $other_failures) -eq 0
end
