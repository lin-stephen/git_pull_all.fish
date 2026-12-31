# Internal helper for git_sync_all: print one aligned, coloured report line.
# The status word is padded before the colour codes are added, because an
# escape sequence inside a printf field would break the column width.

function _git_sync_all_line --description "Internal: print one repo status line"
    set -l width $argv[1]
    set -l colour $argv[2]
    set -l state $argv[3]
    set -l repo $argv[4]
    set -l note $argv[5]

    set -l padded_state (printf '%-13s' $state)
    set -l padded_repo (printf '%-'$width's' $repo)

    printf '  %s%s%s%s  %s\n' \
        (set_color $colour) $padded_state (set_color normal) $padded_repo $note
end
