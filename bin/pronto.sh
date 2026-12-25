#!/bin/bash
#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#
#          pronto ~ safety wrapper for proton-drive
#                   Copyright (c) 2026
#            Janne Järvenpää <jarvenja@gmail.com>
#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#

download () { # relativePath fileStrategy
	[ $# -ne 2 ] && wac "$@"
	if [ "${1}" = "/" ]; then
		while IFS= read -r line; do
			download "${line#* - }" "${2}"
		done < <(./proton-drive fs list "${REMOTE}/${1}")
	else
		echo "-> Downloading /${1}..."
		./proton-drive fs download "${REMOTE}/${1}" $(dirname "../${1}") -d merge -f "${2}"
	fi
}

fatal () { # msg
	echo -e "\e[1;91mError: ${1}\e[0m" >&2
	exit 1
}

remoteParent () { # file
	if [ $# -eq 1 ]; then
		local dir=$(dirname "${1}")
		if [ "${dir}" = "." ]; then
			echo "${REMOTE}"
		else
			echo "${REMOTE}/${dir}"
		fi
	fi
}

usage () {
	echo -en "\e[92m-=- Simple safety wrapper for https://proton.me/support/drive-cli\n\n"
	echo -en "Usage: ./pronto COMMAND\n\n"
	echo -e "  add <localPath>    -> upload only new files into remote store"
	echo -e "  fetch              -> download new files into default local store. (Same than 'get /')"
	echo -e "  get <locRelPath>   -> download new files into local relative file path <locRelPath>"
	echo -e "  help               -> print this help information"
	echo -e "  list <remoteDir>   -> perform 'filesystem list /my-files/<remoteDir>'"
	echo -e "  logdir             -> list files in current log directory"
	echo -e "  logfile            -> print the current log file name"
	echo -e "  login              -> perform 'auth login' command"
	echo -e "  logout             -> perform 'auth logout' command"
	echo -e "  ok?                -> check if the binary is present"
	echo -e "  pull               -> download files from remote; merges & updates them into default local store"
	echo -e "  put <localPath>    -> upload new file or folder into remote store\e[0m"
}

wac () { # args...
	fatal "Wrong number ($#) of arguments $* in ${FUNCNAME[1]}!"
}

# download from https://proton.me/download/drive/cli/index.html
readonly LOGDIR="~/.local/state/proton-drive-cli"
readonly REMOTE=/my-files # could be also /devices /shared-with-me
case "${1}" in
	#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#
	fetch) [ $# -ne 1 ] && wac "$@" || download / skip ;;
	get) [ $# -ne 2 ] && wac "$@" || download "${2}" skip ;;
	pull) [ $# -ne 1 ] && wac "$@" || download / replace ;;
	#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#
	add) [ $# -ne 2 ] && wac "$@" || ./proton-drive fs upload "../${2}" $(remoteParent "${2}") -d merge -f skip ;;
	put) [ $# -ne 2 ] && wac "$@" || ./proton-drive fs upload "../${2}" $(remoteParent "${2}") -d merge -f replace ;;
	#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#=#
	list) [ $# -ne 2 ] && wac "$@" || ./proton-drive fs list "${REMOTE}/${2}" ;;
	logdir) [ $# -ne 1 ] && wac "$@" || ls "${LOGDIR}" ;;
	logfile) [ $# -ne 1 ] && wac "$@" || echo "${LOGDIR}/proton-drive.log" ;;
	login) [ $# -ne 1 ] && wac "$@" || ./proton-drive auth login ;;
	logout) [ $# -ne 1 ] && wac "$@" || ./proton-drive auth logout ;;
	ok|ok?)
		if [ $# -ne 1 ]; then wac "$@"
		elif [ -f ./proton-drive ]; then echo "The binary file is in place and working." 
		else fatal "Missing binary file!"
		fi
		;;
	help|'') usage ;;
	*) fatal "Invalid command '$@'" ;;
esac