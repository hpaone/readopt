
# Readopt

```shell 
	# Define the header of the help message
	local usage='tac [OPTION] [FILES]\n'
    usage+="Print files or stdin in reverse to stdout. '-' means stdin \\n"
    
	# Describe the arguments in the format [NAME]='TYPE DOCSTRING'
	local -A o=(
	[b]='f Attach separator before the record'
	[r]='f Treat argument to -s as a regex'
	[s]="v Value to use as separator"
    )
    
	# Parse the options
	readopt o "$usage" "$@"
	
	# Remove any non-option argument from the command-line
	set -- $(IFS=, ; echo ${o[--]})
	
	# See the parsed arguments
	declare -p o
```

`Readopt` is a declarative option parser written in pure bash. It's
meant to be a simpler alternative to other methods like `getopt`.

Both the implementation and interface design were created with
simplicity in mind. The user supplies an option array, the header
usage message, and the arguments to be parsed. The given array is then
populated according to the provided type of each of its elements and a
help message is generated according to the provide documentation
strings.

The idea was to implement a bare-minimum declarative options parser
with the sole purpose of filtering options from the command-line. To
this end, many features were disregarded and some perhaps strange
choices were made, like not handling GNU style long options and using
the option names as keys in the options array. The only QOL features
present being the help utilities (automatic help message assembly and
output on `-h` being found in the command-line) and throwing an error
when detecting an unsupported option.

For another, more feature heavy approach, see my project `stdopt`
function in my other project:
[stdbash](https://codeberg.org/paone/stdbash)
