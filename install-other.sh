#!/usr/bin/env bash

source ./common/.config/common/xdg_fixes

if ! command -v git >/dev/null 2>&1; then
	echo 'FAILURE: You need git.'
	exit 1
fi

if command -v curl >/dev/null 2>&1; then
	fetcher='curl -fSL -o'
elif command -v wget >/dev/null 2>&1; then
	fetcher='wget -O'
else
	echo 'FAILURE: wget nor curl are installed.'
	exit 1
fi

#####################
### zsh specifics ###
#####################
if command -v zsh >/dev/null 2>&1; then
	echo 'zsh is installed'

	### zinit
	# Plugins (fast-syntax-highlighting, zsh-autosuggestions, spaceship-prompt,
	# and OMZ snippets) are fetched and managed automatically by Zinit.
	zinit_home="${XDG_DATA_HOME:-$HOME/.local/share}/zinit"
	zinit_git="$zinit_home/zinit.git"
	if [[ ! -d $zinit_git ]]; then
		echo 'Fetching zinit'
		mkdir -p "$zinit_home" && chmod g-w "$zinit_home"
		git clone https://github.com/zdharma-continuum/zinit.git "$zinit_git"
	else
		echo "zinit already present at $zinit_git"
	fi

	mkdir -p "${XDG_STATE_HOME:-$HOME/.local/state}/zsh"
	touch "${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
	mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/completions"

	if ! grep --quiet --no-messages ZDOTDIR /etc/zshenv; then
		echo '/etc/zshenv is missing the ZDOTDIR export (reproduced in this script)'

		# export XDG_DATA_HOME="$HOME/.local/share"
		# export XDG_CONFIG_HOME="$HOME/.config"
		# export XDG_STATE_HOME="$HOME/.local/state"
		# export XDG_CACHE_HOME="$HOME/.cache"
		#
		# if [[ ! -d "$XDG_CONFIG_HOME"/zsh ]]; then
		# 	mkdir -p "$XDG_CONFIG_HOME"/zsh
		# fi
		# if [[ ! -d "$XDG_CACHE_HOME"/zsh ]]; then
		# 	mkdir -p "$XDG_CACHE_HOME"/zsh
		# fi
		#
		# export ZDOTDIR="$XDG_CONFIG_HOME"/zsh
	else
		sysz_loc="$HOME/.local/bin/sysz"
		if [[ ! -r $sysz_loc ]]; then
			eval "$fetcher $sysz_loc https://github.com/joehillen/sysz/releases/latest/download/sysz"
			chmod a+x "$sysz_loc"
		fi
	fi
else
	echo 'zsh not installed'
fi
