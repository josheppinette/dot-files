statuses=$(tmux list-windows -a -F '#{@workmux_status}')

out=""
for icon in "$WORKING" "$WAITING" "$DONE"; do
	count=$(grep -cF -- "$icon" <<<"$statuses" || true)
	if [ "$count" -gt 0 ]; then
		out+="$icon $count  "
	fi
done

printf '%s' "${out:-idle}"
