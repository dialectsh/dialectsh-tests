# awk: gawk's FPAT (probe 2, task 264: -v FPAT=... was ignored and quoted CSV fields split on commas), FS and FPAT
# switching by the last assigned, -v FPAT (the refusals of FIELDWIDTHS and IGNORECASE are in t/regress.sh)
for s in 'a,,b' 'a,b' 'a,' ',a' ',' '' '"x,y",z,"",w' 'a,"b,c"d,e' 'Prague,"Brno, CZ",12.5'; do
  printf '%-24s ' "[$s]"
  printf '%s\n' "$s" | awk -v FPAT='([^,]*)|("[^"]*")' '{printf "NF=%d", NF; for(i=1;i<=NF;i++) printf " <%s>", $i; print ""}'
done
printf '%s\n' 'name,"city, country",temp' 'b,"x, y",3' > c.csv
awk 'BEGIN { FPAT = "([^,]+)|(\"[^\"]+\")" } { print $2 }' c.csv
echo 'aa bb  cc' | awk -v FPAT='[a-z]+' '{print NF, $2; $2="X"; print; print NF}'
echo 'a1b22c' | awk '{FPAT="[0-9]+"; $0=$0; print NF, $1, $2}'
echo 'a1b22c' | awk 'BEGIN{FPAT="[0-9]+"} {print NF, $1, $2; FS="b"; $0=$0; print NF, $1}'
echo 'abc' | awk -v FPAT='x*' '{print NF; for(i=1;i<=NF;i++) printf "<%s>", $i; print ""}'
echo 'axxbc' | awk -v FPAT='x*' '{print NF; for(i=1;i<=NF;i++) printf "<%s>", $i; print ""}'
echo 'žluť kůň' | awk -v FPAT='[^ ]+' '{print NF, $2}'
echo 'a b' | awk 'BEGIN{print FPAT} {print NF}'
echo 'ABC' | awk 'BEGIN { IGNORECASE = 0 } /abc/ { print "matched" } END { print "done" }'
echo 'ABC' | awk -v IGNORECASE=0 '/abc/ { print "m" } END { print "done" }'
echo 'a,b c' | awk -v FPAT='[^,]+' -v FS=' ' '{ print NF }'
