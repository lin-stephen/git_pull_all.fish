# Completions for pull_all_repos
complete -c pull_all_repos -s v -l version -d "Print version" -x
complete -c pull_all_repos -s h -l help -d "Print help" -x
complete -c pull_all_repos -l rebase -d "Pass --rebase to git pull"
complete -c pull_all_repos -l ff-only -d "Pass --ff-only to git pull"
complete -c pull_all_repos -n "not __fish_seen_subcommand_from -v -h" -a "(__fish_complete_directories)" -d "Root directory"
