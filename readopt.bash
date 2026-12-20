
# Pure Bash declarative option parser
#
# Handles bundled arguments, arguments with values, repeated arguments
# and switches, '--' for marking end of options and automatic help
# messages organized alphabetically.
#
# Usage: readopt OPTIONS USAGE ARGS
#
# OPTIONS: Associative array describing how to parse each option
# USAGE:   A string with the header for the help message
# ARGS:    The arguments to be parsed
#
# OPTIONS is set to the parsed arguments. Any leftover argument is put
# in the key '--'.
#
# If the '-h' options is found before a '--' option, the program will
# output the usage message and exit with success status.
#
# If an unsupported option is found, the program will show the help
# message and then exit with failure status.
#
# The OPTIONS array
#
# Each entry in the OPTIONS array is an argument to be parsed. Its
# format is:
#
# [SHORT_FORM]='TYPE DOCSTRING'
#
# SHORT_FORM is the short option name, it's used as the key in the
# OPTIONS array; DOCSTRING is the text for the help message.
#
# TYPE describes how to handle the argument, setting the respective
# entry in the OPTIONS array accordingly. Possible values are:
#
# value:    Set the following argument as the its value.
# flag:     If present, set its value to 1, otherwise it's empty.
# counter:  Counts each occurrence of the argument.
#
# Observations
#
# Failing to provide an argument to a value-type option will cause it
# consume whatever succeeds it. Validation is left up to the user.
#
# A hack is used to handle bundled option: a random value is injected
# in the arguments to signal that a bundled option was detected.

readopt()
{
    local -n O=$1
    local -A P
    local t a M=$SRANDOM usage="$2\n"$(
	local -A K
	for k in ${!O[@]} ; do K[$k]= ; done
	for _ in ${!O[@]} ; do
	    for k in ${!K[@]} ; do
		[[ $least > $k ]] && least=$k
	    done
	    s+="-$k\t${O[$k]#* }\n"
	    unset K[$k]
	done; echo $s); shift
    die() ( >&2 echo -e "$usage\n$0: $1" ; kill $$ )
    while { shift ; (($# > 0)) } ; do
	[[ $1 == -- ]] && { shift; P[--]+="${@/%/,}"; break;}
	[[ ${1:0:1} == - ]] &&
	[[ $1 != - ]] && a=${1#-} || { P[--]+="$1,"; continue;}
	((${#a} > 1)) && { set -- $M -${a:1} "${@:2}"; a=${a:0:1};}
	[[ $a == h ]] && { echo -e "$usage"; exit;}
	t=${O[$a]}
	case ${t%% *} in
	    f) P[$a]=1 ;; c) ((P[$a]++)) ;;
	    v) [[ $1 == $M ]] && P[$a]=${2#-} || P[$a]=$2 ; shift ;;
	    *) die "Bad option: '-$a'"
	esac
    done
    P[--]=${P[--]:0: -1} P[--]=${P[--]//, /,} P="${P[@]@A}"
    eval ${P/declare -A P/O}
}
