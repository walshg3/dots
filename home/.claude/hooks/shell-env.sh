#!/bin/sh
# Make the zsh that Claude Code runs commands in behave the way agents write them.
# An unmatched glob (grep --include=*.md, ls dir/*) otherwise aborts the command, often with
# no error flagged, so a search looks like it found nothing. Aliases such as g=git also break
# functions an agent defines with the same name. Your own terminals are not affected.
[ -n "$CLAUDE_ENV_FILE" ] || exit 0
echo '[ -n "${ZSH_VERSION:-}" ] && { setopt nonomatch; unalias -a; } 2>/dev/null; true' >> "$CLAUDE_ENV_FILE"
