# Internal helper for git_sync_all --pull. This is the original git_pull_all
# behaviour, unchanged: pull every repo in turn, then list the ones that ended
# in conflicts and the ones that failed for other reasons.
#
# Pulls stay sequential on purpose. A pull writes to the working tree, so
# running many at once makes a failure harder to read and harder to undo.

function _git_sync_all_pull --description "Internal: git pull every repo in turn"
    set -l sep (contains -i -- -- $argv)
    set -l repos $argv[1..(math $sep - 1)]
    set -l git_args $argv[(math $sep + 1)..]

    set -l conflict_repos
    set -l other_failures
    set -l pulled 0

    for repo in $repos
        echo "=== Pulling $repo ==="

        if git -C $repo -c color.ui=always pull --autostash $git_args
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
