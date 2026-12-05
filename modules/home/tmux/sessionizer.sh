# Picks a repo in ~/Projects and switches to its session, creating it if needed.
name=$(find ~/Projects -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort | fzf --no-preview) || exit 0

# tmux turns "." and ":" in session names into "_".
session=$(tr .: __ <<<"$name")
tmux has-session -t "=$session" 2>/dev/null ||
	tmux new-session -d -s "$session" -c ~/Projects/"$name"
tmux switch-client -t "=$session"
