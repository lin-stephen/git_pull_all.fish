# git_pull_all.fish
# Backwards-compatible name for the pulling behaviour. git_sync_all fetches by
# default; this name keeps pulling, exactly as it did before v4.0.0.
#
# Keeping the old name on the old action is deliberate. A command called
# git_pull_all that quietly stopped pulling would leave repos behind with no
# warning.
#
# Deliberately not --wraps git_sync_all: that would offer --ff in completions,
# and --ff conflicts with --pull. This name has its own completions file.

function git_pull_all --description "git pull every repo under a directory (recursive)"
    switch "$argv[1]"
        case -v --version
            echo (git_sync_all --version | string replace git_sync_all git_pull_all)" (alias for 'git_sync_all --pull')"
            return 0
        case -h --help
            echo "git_pull_all runs 'git_sync_all --pull'. It pulls every repo,"
            echo "one at a time, as it always has."
            echo
            echo "To fetch instead, which never touches your working tree and"
            echo "cannot conflict, use git_sync_all. Its help follows."
            echo
            git_sync_all --help
            return 0
    end

    git_sync_all $argv --pull
end
