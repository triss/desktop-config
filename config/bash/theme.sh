# Catppuccin Mocha Bash prompt for this machine.

case $- in
	*i*)
		;;
	*)
		return
		;;
esac

PROMPT_DIRTRIM=3

C_RESET='\[\e[0m\]'
C_LAVENDER='\[\e[38;2;180;190;254m\]'
C_BLUE='\[\e[38;2;137;180;250m\]'
C_GREEN='\[\e[38;2;166;227;161m\]'
C_PEACH='\[\e[38;2;250;179;135m\]'

__suckless_git_prompt() {
	local branch dirty

	command -v git >/dev/null 2>&1 || return
	git rev-parse --is-inside-work-tree >/dev/null 2>&1 || return

	branch="$(git symbolic-ref --quiet --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)" || return
	dirty=''
	if [ -n "$(git status --porcelain --untracked-files=no --ignore-submodules=dirty 2>/dev/null)" ]; then
		dirty="${C_PEACH}*${C_RESET}"
	fi

	printf ' %s[%s%s%s]%s' "$C_LAVENDER" "$C_GREEN" "$branch" "$dirty" "$C_RESET"
}

__suckless_prompt_command() {
	local git_segment

	git_segment="$(__suckless_git_prompt)"
	PS1="${C_LAVENDER}[\u@\h]${C_RESET} ${C_BLUE}\w${C_RESET}${git_segment}\n${C_GREEN}"'\$'"${C_RESET} "
}

export HISTCONTROL=ignoreboth
shopt -s histappend
if command -v dircolors >/dev/null 2>&1 && [ -r "$HOME/.config/suckless/dircolors" ]; then
	eval "$(dircolors -b "$HOME/.config/suckless/dircolors")"
fi
PROMPT_COMMAND=__suckless_prompt_command
__suckless_prompt_command
