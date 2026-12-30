#!/usr/bin/env bash

# shellcheck disable=SC2317
function debug {
export PS4='+ [${BASH_SOURCE[0]}:${LINENO}]: ${FUNCNAME[0]:+${FUNCNAME[0]}(): }'
set -x
exec > >(tee debug) 2>&1
}

#debug

# Same as set -euE -o pipefail
#set -o errexit
#set -o nounset
#set -o errtrace
#set -o pipefail
#IFS=$'\n\t'

shopt -s globstar
shopt -s dotglob
shopt -s extglob

_script_name=$(basename -s .sh "$0")

#-----------------------------------
# Usage Section

#<usage>
function __show_help__ {
	cat << EOF
Usage: ${_script_name} [OPTIONS]

Description: Manage your repos, man!

Options:
  -d, --debug		Enable debug mode
  -h, --help		Display this help message
  -c, --create-repo	Create a new repo in the current directory
  -e, --push-existing	Push an existing repo to github

Examples:
  ${_script_name}
  ${_script_name} --create-repo
EOF
}

#</usage>

#<created>
# Created: 2026-06-29T09:34:29+00:00
# Tristan M. Chase <tristan.m.chase@gmail.com>
#</created>

#<depends>
# Depends on:
#  list
#  of
#  dependencies
#</depends>

#-----------------------------------
# TODO Section

#<todo>
# TODO
# * Insert script
# * Clean up stray ;'s
# * Modify command substitution to "$(this_style)"
# * Rename function_name() to function __function_name__ /\w+\(\)
# * Rename $variables to "${_variables}" /\$\w+/s+1 @v vEl,{n
# * Check that _variable="variable definition" (make sure it's in quotes)
# * Update usage, description, and options section
# * Update dependencies section

# DONE

#</todo>

#-----------------------------------
# License Section

#<license>
# Put license here
#</license>

#-----------------------------------
_repo=$(basename $(pwd))

function __create_repo__ {
	echo "# "${_repo}"" > README.md
	git init
	git add --all
	git commit -m "Initial commit"
}

function __is_repo__ {
	if [[ "$(printf "%b\n" */ | grep .git/ | wc -l)" = 0 ]]; then
		printf "%b\n" "${_script_name}: Current directory (${_repo}) is not a git repository."
		exit 1
	fi
}

function __push_existing__ {
	__is_repo__
	git remote add origin git@github.com:tristanchase/"${_repo}".git
	git branch -M main
	git push -u origin main
}

function __main__ {
	__is_repo__
	printf "%b\n" "${_repo}"
	if [[ -r "${_repo}".sh ]]; then
		grep -m 1 "Description" "${_repo}".sh
	else
		printf "%b\n" "No description for ${_repo}."
	fi
}

#-----------------------------------
# Source helper functions
for _helper_file in functions colors git-prompt; do
	if [[ ! -e ${HOME}/."${_helper_file}".sh ]]; then
		printf "%b\n" "Downloading missing script file "${_helper_file}".sh..."
		sleep 1
		wget -nv -P ${HOME} https://raw.githubusercontent.com/tristanchase/dotfiles/main/"${_helper_file}".sh
		mv ${HOME}/"${_helper_file}".sh ${HOME}/."${_helper_file}".sh
	fi
done

source ${HOME}/.functions.sh

#-----------------------------------
# Get some basic options
# TODO Make this more robust
#<options>
shopt -s extglob
case "${1:-}" in
	(-d|--debug) __debugger__ ;;
	(-h|--help) __show_help__ ; exit 2 ;;
	(-c|--create-repo) __create_repo__ ;;
	(-e|--push-existing) __push_existing__ ;;
	(-*|--*)  printf "%b\n" ""${_script_name}": Option \""${1:-}"\" not recognized."  1>&2 ; __show_help__ ; exit 2  1>&2 ;;
	('') __main__ ;;
	(*)  printf "%b\n" ""${_script_name}": Argument \""${1:-}"\" not recognized."  1>&2 ; __show_help__ ; exit 2  1>&2 ;;
	#('') printf "%b\n" ""${_script_name}": Argument required." 1>&2 ; __show_help__ ; exit 2  1>&2 ;;
	#(*) _arg="${1:-}"
esac
#</options>

exit 0
