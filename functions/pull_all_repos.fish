# pull_all_repos.fish
# Backwards-compatible alias for git_pull_all, which this command used to be
# called (and which matches the team's original pull_all_repos.sh).
#
# --wraps makes fish reuse git_pull_all's completions, so there is no separate
# completions file for this name.

function pull_all_repos --wraps git_pull_all --description "Alias for git_pull_all"
    git_pull_all $argv
end
