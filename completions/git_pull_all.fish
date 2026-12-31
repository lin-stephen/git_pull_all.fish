# Completions for git_pull_all. This name always pulls, so --ff and --pull are
# deliberately absent; see completions/git_sync_all.fish for the full set.
complete -c git_pull_all -s v -l version -d "Print version" -x
complete -c git_pull_all -s h -l help -d "Print help" -x
complete -c git_pull_all -l rebase -d "Pass --rebase to git pull"
complete -c git_pull_all -l ff-only -d "Pass --ff-only to git pull"
complete -c git_pull_all -n "not __fish_seen_subcommand_from -v -h" -a "(__fish_complete_directories)" -d "Root directory"
