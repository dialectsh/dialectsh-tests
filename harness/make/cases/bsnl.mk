# a recipe after `;` that goes on with `\`: the shell gets the backslash-newline (gone outside quotes, kept in
# single quotes), and the next line's leading tab is dropped
#> fast
#> quoted
fast: ; @echo fa\
st
quoted: ; @echo 'sq\
	uote' "dq\
	uote"
