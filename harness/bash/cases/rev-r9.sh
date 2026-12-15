f(){ trap 'echo RET $FUNCNAME' RETURN; echo inf; }; f
g(){ echo ing; }; g
echo 'echo src' > "${TMPDIR:-/tmp}/s9.$$"; . "${TMPDIR:-/tmp}/s9.$$"
trap - RETURN
h(){ trap 'echo HRET' RETURN; k; echo inh; }; k(){ echo ink; }; h; k
