# Search with ripgrep, preview matches in fzf, and open selected locations in $EDITOR.
rge() {
	rg --hidden --glob '!.git' --column --line-number --no-heading --color=always --smart-case "$*" |
		fzf \
			--multi \
			--ansi \
			--delimiter ':' \
			--preview 'bat --style=numbers --color=always --highlight-line {2} {1}' \
			--preview-window 'right,60%,border-left,+{2}+3/3' \
			--bind "ctrl-u:preview-half-page-up,ctrl-d:preview-half-page-down" |
		awk -F : '{print $1 ":" $2 ":" $3}' |
		xargs -r "$EDITOR"
}

# Search files with fd, preview them in fzf, and open selected files in $EDITOR.
fde() {
	fd --hidden --exclude .git --follow "$*" |
		fzf \
			--multi \
			--preview '
        if [ -d {} ]; then
          eza --tree --level=2 --color=always {}
        else
          bat --style=numbers --color=always {}
        fi
      ' \
			--preview-window 'right,60%,border-left' \
			--bind "ctrl-u:preview-half-page-up,ctrl-d:preview-half-page-down" |
		xargs -r "$EDITOR"
}

# Enable Markdown previews in mdpick.
mdpick() {
	local -x FZF_DEFAULT_OPTS="${FZF_DEFAULT_OPTS:-}"'
    --preview "mdcat --ansi -P --columns=\$FZF_PREVIEW_COLUMNS -- {}"
    --preview-window=right:60%
    --bind "ctrl-u:preview-half-page-up,ctrl-d:preview-half-page-down"
  '

	command mdpick "$@"
}
