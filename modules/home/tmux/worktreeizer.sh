# Picks one of this project's worktrees and switches to its window, opening it
# if needed. The main checkout is listed by its branch and is always window 1.
worktrees=$(git worktree list --porcelain)
main=$(sed -n '1,/^$/s|^branch refs/heads/||p' <<<"$worktrees")
name=$({
	echo "$main"
	sed -n '1!s|^worktree .*/||p' <<<"$worktrees"
} | fzf --no-preview) || exit 0

if [ "$name" = "$main" ]; then
	tmux select-window -t :1
else
	workmux open "$name"
fi
