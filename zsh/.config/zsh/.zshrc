# zmodload zsh/zprof

source "${XDG_CONFIG_HOME:-$HOME/.config}/common/common_funcs"

commonrc_locs=("${XDG_CONFIG_HOME:-$HOME/.config}/common/commonrc" "$HOME/.commonrc")
source_first_found "${commonrc_locs[@]}"

# XDG cache directory & completions path (used by OMZP::docker, OMZP::podman, OMZP::git, OMZP::npm)
export ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
[[ -d "$ZSH_CACHE_DIR/completions" ]] || mkdir -p "$ZSH_CACHE_DIR/completions"
export ZSH_COMPDUMP="$ZSH_CACHE_DIR/zcompdump-$HOST"
fpath=("$ZSH_CACHE_DIR/completions" $fpath)

autoload -Uz is-at-least colors && colors

###############################################
### Native Zsh options (replacing OMZ libs) ###
###############################################

# Prompt & colors (replaces OMZL::theme-and-appearance.zsh)
setopt prompt_subst
if [[ -z "$LS_COLORS" ]] && (( $+commands[dircolors] )); then
	[[ -f "$HOME/.dircolors" ]] \
		&& source <(dircolors -b "$HOME/.dircolors") \
		|| source <(dircolors -b)
fi
if command ls --color /dev/null &>/dev/null; then
	alias ls='ls --color=tty'
fi

# Misc interactive options (from OMZL::misc.zsh)
setopt interactivecomments
setopt multios
setopt long_list_jobs

# History & globbing (combines OMZL::history.zsh + user settings)
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
typeset +x HISTFILE
(( HISTSIZE < 50000 )) && HISTSIZE=50000
setopt extended_history
setopt hist_expire_dups_first
setopt hist_ignore_dups
setopt hist_ignore_all_dups
setopt hist_find_no_dups
setopt hist_save_no_dups
setopt hist_ignore_space
setopt hist_reduce_blanks
setopt hist_verify
setopt share_history
setopt bang_hist
setopt cshnullglob

# Native git_current_branch helper (used by OMZP::git and common/aliases' grbiacurr, replacing OMZL::git.zsh)
function git_current_branch() {
	local ref
	ref=$(GIT_OPTIONAL_LOCKS=0 command git symbolic-ref --quiet HEAD 2>/dev/null)
	local ret=$?
	if [[ $ret != 0 ]]; then
		[[ $ret == 128 ]] && return
		ref=$(GIT_OPTIONAL_LOCKS=0 command git rev-parse --short HEAD 2>/dev/null) || return
	fi
	echo ${ref#refs/heads/}
}

export DEFAULT_USER='snyder'

#######################
### Zinit bootstrap ###
#######################
typeset -gA ZINIT
ZINIT[HOME_DIR]="${XDG_DATA_HOME:-$HOME/.local/share}/zinit"
ZINIT[BIN_DIR]="${ZINIT[HOME_DIR]}/zinit.git"
ZINIT[ZCOMPDUMP_PATH]="$ZSH_COMPDUMP"

if [[ ! -f "${ZINIT[BIN_DIR]}/zinit.zsh" ]]; then
	print -P "%F{33}▓▒░ %F{160}Installing %F{33}ZDHARMA-CONTINUUM%F{160} Zinit…%f"
	command mkdir -p "${ZINIT[HOME_DIR]}" && command chmod g-w "${ZINIT[HOME_DIR]}"
	command git clone https://github.com/zdharma-continuum/zinit.git "${ZINIT[BIN_DIR]}" && \
		print -P "%F{33}▓▒░ %F{34}Installation successful.%f" || \
		print -P "%F{160}▓▒░ The clone has failed.%f"
fi

source "${ZINIT[BIN_DIR]}/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit

######################################
### Immediate (synchronous) loads  ###
######################################
SPACESHIP_PROMPT_ORDER=(
	user host dir git exec_time line_sep jobs exit_code char
)
SPACESHIP_RPROMPT_ORDER=(time)
SPACESHIP_TIME_SHOW=true
SPACESHIP_TIME_FORMAT='%@'
SPACESHIP_CHAR_SYMBOL='≫'
SPACESHIP_CHAR_SUFFIX=' '
SPACESHIP_GIT_STATUS_STASHED=''

zinit light spaceship-prompt/spaceship-prompt

HYPHEN_INSENSITIVE="true"
zinit for \
	OMZL::completion.zsh \
	OMZL::directories.zsh \
	OMZL::functions.zsh \
	OMZL::key-bindings.zsh \
	OMZL::termsupport.zsh

# Load vi-mode synchronously after OMZL::key-bindings.zsh (which runs `bindkey -e`)
# and before custom cursor switching and keybindings so it does not clobber them.
# Without OMZL::clipboard.zsh, clipcopy/clippaste are unset; disable clipboard wrapping to avoid extra subshells.
VI_MODE_DISABLE_CLIPBOARD=true
zinit snippet OMZP::vi-mode

############################################
### Custom cursor switching & keybinding ###
############################################
_cursor_line() { echo -ne '\e[5 q' }
_cursor_block() { echo -ne '\e[1 q' }
# Starts in insert
precmd_functions+=(_cursor_line)

# Remove mode switching delay.
KEYTIMEOUT=30

# Change cursor shape for different vi modes.
function zle-keymap-select {
	case ${KEYMAP} in
		vicmd)
			_cursor_block
			;;
		main | viins | '')
			_cursor_line
			;;
	esac
}
zle -N zle-keymap-select

# Allow editing commands in vim
autoload -U edit-command-line
zle -N edit-command-line
# Emacs style
bindkey '^xe' edit-command-line
bindkey '^x^e' edit-command-line
# Vi style
bindkey -M vicmd '^xe' edit-command-line
bindkey -M vicmd '^x^e' edit-command-line

# https://sheerun.net/2014/03/21/how-to-boost-your-vim-productivity/
fancy-ctrl-z () {
	if [[ $#BUFFER -eq 0 ]]; then
		BUFFER="fg"
		zle accept-line
	else
		zle push-input
		# zle clear-screen
	fi
}
zle -N fancy-ctrl-z
bindkey '^Z' fancy-ctrl-z

bindkey '^xa' _expand_alias
bindkey '^x^a' _expand_alias

###############################################
### Plugin configuration (before Turbo)     ###
###############################################
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE="20"
ZSH_AUTOSUGGEST_USE_ASYNC=1
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#628262"

zbell_ignore=(
	$EDITOR
	$PAGER
	agy
	editrcs
	fg
	gc
	gd
	gdt
	htop
	irb
	less
	man
	nload
	nvim
	sl
	tail
	timer
	tmux
	vim
	vimg
	vlc
)
if [[ -n $SSH_CONNECTION || -n $SSH_CLIENT || -e /proc/sys/fs/binfmt_misc/WSLInterop ]]; then
	zbell_use_notify_send=false
fi

export PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"
[[ -d "$PNPM_HOME/bin" ]] && pathmunge "$PNPM_HOME/bin"

###################################
### Turbo-mode plugins/snippets ###
###################################

# Completion-only OMZ files (fetched directly since GitHub sunset SVN)
zinit wait"0a" lucid as"completion" for \
	OMZP::dnf/_dnf5 \
	OMZP::extract/_extract \
	OMZP::ng/_ng

# OMZ plugin snippets (order preserved so alias precedence matches original .zshrc)
zinit wait"0a" lucid for \
	OMZP::azure \
	OMZP::dnf \
	atclone'mkdir -p completions && curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/plugins/docker/completions/_docker -o completions/_docker' \
	atpull'%atclone' \
	atinit'[[ -f ${ZINIT[SNIPPETS_DIR]}/OMZP::docker/completions/_docker ]] || { mkdir -p ${ZINIT[SNIPPETS_DIR]}/OMZP::docker/completions && curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/plugins/docker/completions/_docker -o ${ZINIT[SNIPPETS_DIR]}/OMZP::docker/completions/_docker; }' \
	OMZP::docker \
	OMZP::dotnet \
	OMZP::extract \
	OMZP::git \
	OMZP::npm \
	OMZP::nvm \
	OMZP::podman \
	OMZP::rbenv \
	OMZP::safe-paste \
	OMZP::sudo \
	OMZP::systemd \
	OMZP::zbell

# FZF shell integration & fzf-git.sh
zinit wait"0a" lucid has"fzf" for \
	OMZP::fzf \
	pick"fzf-git.sh" junegunn/fzf-git.sh

# Atuin shell history (loaded after OMZP::fzf so Atuin owns Ctrl-R, and before wait"0b" for completions/ZLE widgets)
zinit wait"0a" lucid as"command" from"gh-r" bpick"atuin-*.tar.gz~*server*" mv"atuin*/atuin -> atuin" \
	atclone"./atuin init zsh > init.zsh; ./atuin gen-completions --shell zsh > _atuin" \
	atpull"%atclone" src"init.zsh" for \
	atuinsh/atuin

# Cached pnpm completions (regenerated on install / zinit update)
zinit wait"0a" lucid has"pnpm" id-as"pnpm-completion" \
	atclone"pnpm completion zsh > pnpm.zsh" atpull"%atclone" run-atpull pick"pnpm.zsh" \
	for zdharma-continuum/null

# Re-apply personal aliases so they override OMZ snippets, initialize completions,
# and load syntax highlighting + autosuggestions.
zinit wait"0b" lucid for \
	atload"!_zsh_autosuggest_start; bindkey '^ ' autosuggest-accept" \
		zsh-users/zsh-autosuggestions \
	atinit"load_aliases; zicompinit; zicdreplay" \
		zdharma-continuum/fast-syntax-highlighting

# Personal aliases (loaded immediately as well so they are ready at prompt render)
load_aliases

local zshrc_local_locs=("$XDG_CONFIG_HOME/zsh/zshrc_local" "$HOME/.zshrc_local")
source_first_found "${zshrc_local_locs[@]}"

if (( $+commands[fd] )); then
	typeset -a _fzf_ignored_dirs=(.steam Steam .docker .git)
	typeset _fzf_ignore="${(j: :)${(@)_fzf_ignored_dirs/#/-E }}"
	export FZF_DEFAULT_COMMAND="command fd --follow --hidden $_fzf_ignore -tf ."
	export FZF_CTRL_T_COMMAND="command fd --follow --hidden $_fzf_ignore --min-depth 1 -tf -td -tl ."
	export FZF_ALT_C_COMMAND="command fd --follow --hidden $_fzf_ignore --min-depth 1 -td ."
	unset _fzf_ignored_dirs _fzf_ignore
fi

if [[ -n "$NVM_DIR" ]]; then
	typeset -a _nvm_bins=("$NVM_DIR"/versions/node/*/bin(NnOn))
	(( $#_nvm_bins )) && pathmunge "${_nvm_bins[1]}" after
	unset _nvm_bins
fi

# zprof
