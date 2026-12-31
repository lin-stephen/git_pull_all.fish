# Completions for git_sync_all
complete -c git_sync_all -s v -l version -d "Print version" -x
complete -c git_sync_all -s h -l help -d "Print help" -x
complete -c git_sync_all -l ff -d "Fast-forward branches that are behind and clean"
complete -c git_sync_all -l pull -d "Pull instead of fetch (writes to working trees)"
complete -c git_sync_all -s j -l jobs -d "Parallel fetch jobs (default 8)" -x
complete -c git_sync_all -l no-prune -d "Do not pass --prune to git fetch"
complete -c git_sync_all -l rebase -n "__fish_seen_argument -l pull" -d "Pass --rebase to git pull"
complete -c git_sync_all -l ff-only -n "__fish_seen_argument -l pull" -d "Pass --ff-only to git pull"
complete -c git_sync_all -l tags -n "not __fish_seen_argument -l pull" -d "Pass --tags to git fetch"
complete -c git_sync_all -n "not __fish_seen_subcommand_from -v -h" -a "(__fish_complete_directories)" -d "Root directory"
