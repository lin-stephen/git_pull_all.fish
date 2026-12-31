# git_sync_all.fish
# Recursively survey every git repository under a directory (default: cwd):
# fetch each one in parallel, then report how far it sits from its upstream.
# Optionally fast-forward the branches where that is safe.
#
# Fetch never writes to the working tree, so a survey cannot create a conflict.
# The old pull behaviour is still here, behind --pull.
#
# Changelog:
#   4.0.0 - 2026-12-31  Fetch, in parallel, is the default. Report ahead/behind
#                       per repo. Add --ff, --pull, --jobs, --no-prune.
#                       Command renamed to git_sync_all; git_pull_all stays as
#                       an alias that forces --pull, so it still pulls.
#   3.0.0 - 2026-11-15  Rename the command to git_pull_all (git_<TAB> finds it);
#                       pull_all_repos kept as an alias.
#   2.0.0 - 2026-11-15  Fish function; runs from anywhere, no script file in
#                       the git root. Based on pull_all_repos.sh v1.2.0.
#   1.2.0 - 2026-07-20  Faster discovery: single find pass that prunes heavy
#                       build/dependency dirs (node_modules, bin, obj, ...)
#   1.1.0 - 2026-04-01  Add --autostash to git pull
#   1.0.0 - 2026-04-01  Initial version

function git_sync_all --description "git fetch (or pull) every repo under a directory (recursive)"
    set -l script_version 4.0.0

    argparse --ignore-unknown v/version h/help ff pull j/jobs= no-prune -- $argv
    or return 1

    if set -q _flag_version
        echo "git_sync_all v$script_version"
        return 0
    end

    if set -q _flag_help
        echo "Usage: git_sync_all [DIR] [OPTIONS] [git-options...]"
        echo
        echo "  Recursively finds every git repo under DIR (default: current"
        echo "  directory). By default it runs 'git fetch --all --prune' in each"
        echo "  one, in parallel, then reports how far each repo is from its"
        echo "  upstream. Fetch never touches your working tree, so a survey"
        echo "  cannot create a conflict."
        echo
        echo "  --ff            fast-forward the current branch where that is"
        echo "                  safe: the branch is behind, holds no local"
        echo "                  commits, and its tracked files are clean."
        echo "                  Every other repo is left alone."
        echo "  --pull          old behaviour: run 'git pull --autostash' in"
        echo "                  each repo, one at a time. This does write to"
        echo "                  your working tree, and it can conflict."
        echo "  -j, --jobs N    parallel fetch jobs (default 8)."
        echo "                  Ignored with --pull."
        echo "  --no-prune      do not pass --prune to git fetch"
        echo "  -v, --version   print version"
        echo "  -h, --help      print this help"
        echo
        echo "  Any other option is forwarded to git fetch, or to git pull"
        echo "  under --pull. Put DIR before such an option, or the option's"
        echo "  value may be read as DIR."
        echo
        echo "Examples:"
        echo "  git_sync_all                       # survey every repo under cwd"
        echo "  git_sync_all ~/titansoft/git       # survey that directory"
        echo "  git_sync_all ~/titansoft/git --ff  # and fast-forward safe repos"
        echo "  git_sync_all . --pull --rebase     # old behaviour, with --rebase"
        return 0
    end

    if set -q _flag_ff; and set -q _flag_pull
        echo "Error: --ff and --pull conflict. A pull already merges." >&2
        return 1
    end

    set -l jobs 8
    if set -q _flag_jobs
        if not string match -qr '^[1-9][0-9]*$' -- $_flag_jobs
            echo "Error: --jobs needs a positive integer, got '$_flag_jobs'." >&2
            return 1
        end
        set jobs $_flag_jobs
    end

    # The root is the first argument that is not an option. Everything left in
    # $argv after that is forwarded to git.
    set -l root .
    if set -q argv[1]
        for i in (seq (count $argv))
            if not string match -q -- '-*' $argv[$i]
                set root $argv[$i]
                set -e argv[$i]
                break
            end
        end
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

    set -l repos
    for git_path in $git_entries
        set -l repo (string replace -r '/\.git$' '' -- $git_path)
        test -d $repo; and set -a repos $repo
    end

    if test (count $repos) -eq 0
        echo "No git repositories found under '$root'."
        return 0
    end

    if set -q _flag_pull
        _git_sync_all_pull $repos -- $argv
        return $status
    end

    _git_sync_all_survey $jobs (set -q _flag_ff; and echo 1; or echo 0) \
        (set -q _flag_no_prune; and echo 1; or echo 0) $repos -- $argv
end
