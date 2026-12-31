# Internal helper for git_sync_all. Fetches every repository in parallel, then
# reports how far each one sits from its upstream. With fast-forward enabled it
# also advances the branches where that is safe.
#
# Nothing here writes to a working tree unless do_ff is 1, and even then only
# through 'git merge --ff-only' on a clean, strictly-behind branch.

function _git_sync_all_survey --description "Internal: fetch every repo, then report upstream distance"
    set -l jobs $argv[1]
    set -l do_ff $argv[2]
    set -l no_prune $argv[3]

    set -l rest $argv[4..]
    set -l sep (contains -i -- -- $rest)
    set -l repos $rest[1..(math $sep - 1)]
    set -l git_args $rest[(math $sep + 1)..]

    set -l fetch_args --quiet --all
    test $no_prune -eq 1; or set -a fetch_args --prune
    set -a fetch_args $git_args

    # --- fetch, in batches of $jobs background jobs ---------------------------

    set -l tmp (mktemp -d)
    set -l n (count $repos)
    set -l idx 0
    set -l worker (_git_sync_all_fetch | string collect)

    echo "Fetching $n repositories, $jobs at a time..."

    # The progress counter rewrites one line with \r, so print it only when
    # stdout is a terminal. Redirected to a file it would just repeat itself.
    set -l show_progress 0
    isatty stdout; and set show_progress 1

    # Wait on the PIDs of this batch only, never a bare `wait`, which would
    # also block on the user's own background jobs.
    set -l batch_pids

    for repo in $repos
        set idx (math $idx + 1)
        sh -c "$worker" sh $tmp/$idx $repo $fetch_args &
        set -a batch_pids $last_pid
        if test (math "$idx % $jobs") -eq 0
            wait $batch_pids
            set batch_pids
            test $show_progress -eq 1; and printf '\r  %d/%d fetched' $idx $n
        end
    end
    if set -q batch_pids[1]
        wait $batch_pids
    end
    if test $show_progress -eq 1
        printf '\r  %d/%d fetched\n' $n $n
    end
    echo

    # --- classify each repo ---------------------------------------------------

    set -l width 0
    for repo in $repos
        set -l len (string length -- $repo)
        test $len -gt $width; and set width $len
    end

    set -l updated
    set -l behind_repos
    set -l diverged
    set -l ahead_only
    set -l current
    set -l no_upstream
    set -l detached
    set -l failed

    for i in (seq $n)
        set -l repo $repos[$i]
        set -l state
        set -l colour
        set -l note

        set -l lines (cat $tmp/$i 2>/dev/null)
        set -l code 1
        set -l log ""
        if set -q lines[1]
            set code $lines[1]
            # Line 2 is git's first output line, which carries the real error.
            set -q lines[2]; and set log $lines[2]
        end

        if test "$code" != 0
            set -a failed $repo
            set state FAILED
            set colour red
            set note (string sub -l 70 -- $log)
            _git_sync_all_line $width $colour $state $repo $note
            continue
        end

        set -l branch (git -C $repo symbolic-ref --quiet --short HEAD)
        if test -z "$branch"
            set -a detached $repo
            _git_sync_all_line $width magenta detached $repo "HEAD is not on a branch"
            continue
        end

        set -l counts (git -C $repo rev-list --left-right --count "HEAD...@{upstream}" 2>/dev/null)
        if test $status -ne 0
            set -a no_upstream $repo
            _git_sync_all_line $width magenta "no upstream" $repo $branch
            continue
        end

        set -l ab (string split -- \t $counts)
        set -l ahead $ab[1]
        set -l behind $ab[2]

        if test $behind -gt 0 -a $ahead -gt 0
            set -a diverged $repo
            _git_sync_all_line $width yellow diverged $repo \
                "$branch  +$ahead -$behind, merge or rebase by hand"
        else if test $behind -gt 0
            if test $do_ff -eq 1
                set -l dirty (git -C $repo status --porcelain --untracked-files=no)
                if set -q dirty[1]
                    set -a behind_repos $repo
                    _git_sync_all_line $width yellow "behind $behind" $repo \
                        "$branch  dirty, not fast-forwarded"
                else if git -C $repo merge --ff-only --quiet "@{upstream}" 2>/dev/null
                    set -a updated $repo
                    _git_sync_all_line $width green updated $repo \
                        "$branch  fast-forwarded +$behind"
                else
                    set -a behind_repos $repo
                    _git_sync_all_line $width yellow "behind $behind" $repo \
                        "$branch  fast-forward refused"
                end
            else
                set -a behind_repos $repo
                _git_sync_all_line $width yellow "behind $behind" $repo $branch
            end
        else if test $ahead -gt 0
            set -a ahead_only $repo
            _git_sync_all_line $width cyan "ahead $ahead" $repo \
                "$branch  unpushed commits"
        else
            set -a current $repo
            _git_sync_all_line $width green current $repo $branch
        end
    end

    rm -rf $tmp

    # --- summary --------------------------------------------------------------

    echo
    echo "Fetched "(math $n - (count $failed))" of $n repositories."

    if test (count $updated) -gt 0
        echo "Fast-forwarded "(count $updated)"."
    end

    if test (count $behind_repos) -gt 0
        echo
        echo "Behind upstream:"
        for repo in $behind_repos
            echo "- $repo"
        end
        if test $do_ff -eq 0
            echo "Run the same command with --ff to advance the clean ones."
        end
    end

    if test (count $diverged) -gt 0
        echo
        echo "Diverged from upstream, resolve by hand:"
        for repo in $diverged
            echo "- $repo"
        end
    end

    if test (count $failed) -gt 0
        echo
        echo "Fetch failed:"
        for repo in $failed
            echo "- $repo"
        end
    end

    if test (count $no_upstream) -gt 0
        echo
        echo "No upstream branch set:"
        for repo in $no_upstream
            echo "- $repo"
        end
    end

    test (count $failed) -eq 0
end
