# The suite watchdog also bounds the time to mask a report.
printf -v report 'invoice=%06d paid\n' {1..100}
echo "${report//[0-9]/X}"
s='é2é5é9'
echo "${s/[0-9]/%&}" "${s//[2-5]/(&)}" "${s//[0-9]/\&}" "${s//[0-9]/}"
