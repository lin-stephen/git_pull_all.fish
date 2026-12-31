# Internal helper for git_sync_all: the POSIX sh program that fetches one repo.
#
# This runs as an external command, not as a backgrounded fish function, for
# one reason. Fish sets $last_pid only for a backgrounded *command*, so this is
# the only way the caller learns the PID of each job it started. With those
# PIDs it can `wait` on its own jobs alone. A bare `wait` would also block on
# whatever the user happens to be running in the background, and git_sync_all
# would hang until their dev server exited.
#
# Arguments: $1 result file, $2 repo, everything after: git fetch arguments.
# Line 1 of the result file is git's exit status; the rest is its output.

function _git_sync_all_fetch --description "Internal: sh program that fetches one repo"
    echo 'out=$1; repo=$2; shift 2
log=$(git -C "$repo" fetch "$@" 2>&1)
code=$?
{ printf "%s\n" "$code"; printf "%s\n" "$log"; } >"$out"'
end
