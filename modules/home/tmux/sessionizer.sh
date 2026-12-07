# Picks home or a repo in ~/Projects and switches to its session, creating it if needed.
# home is the session each new kitty window lands in, so it's listed first.
name=$({
	echo home
	find ~/Projects -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort
} | fzf --no-preview) || exit 0

if [ "$name" = home ]; then
	dir=$HOME
else
	dir=~/Projects/$name
fi

# tmux turns "." and ":" in session names into "_".
session=$(tr .: __ <<<"$name")
tmux has-session -t "=$session" 2>/dev/null ||
	tmux new-session -d -s "$session" -c "$dir"
tmux switch-client -t "=$session"
