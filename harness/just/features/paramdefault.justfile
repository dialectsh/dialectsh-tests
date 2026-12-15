export EA := "ea"
r $p1="P1" p2=`echo "EA=${EA:-unset} P1=${p1:-unset}"`:
    @echo "{{p2}} line-p1=$p1"
