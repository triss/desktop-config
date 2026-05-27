#!/bin/sh
set -eu

count="${1:-1}"
dir="${2:-.}"

case "$count" in
	''|*[!0-9]*)
		printf 'usage: %s [count] [directory]\n' "${0##*/}" >&2
		exit 2
		;;
esac

if [ ! -d "$dir" ]; then
	printf '%s: not a directory: %s\n' "${0##*/}" "$dir" >&2
	exit 1
fi

find "$dir" -type f -iname '*.wav' -print0 | shuf -z -n "$count" | tr '\0' '\n'
