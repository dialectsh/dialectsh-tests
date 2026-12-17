# a name of the local zone is read as that zone at that date: the standard name in summer, or the summer name in
# winter, is no zone there (GNU date: invalid date, status 1); a fixed name of another zone is its offset
case " $BASHDIFF_SKIP " in *" nongnudate "*) exit 0;; esac
for z in America/New_York America/Chicago Europe/Prague UTC Australia/Sydney; do
  for d in '2024-07-01 12:00 EST' '2024-01-01 12:00 EDT' '2024-07-01 12:00 EDT' '2024-01-01 12:00 EST' \
      '2024-07-01 12:00 CST' '2024-01-01 12:00 CDT' '2024-01-01 12:00 AEST' \
      '2024-07-01 12:00 AEDT' 'Mon Jul  1 12:00:00 EST 2024'; do
    r=$(TZ=$z date -d "$d" '+%F %T %z' 2>/dev/null); echo "$z $d: $? $r"
  done
done
# (CET and CEST elsewhere are no names ours knows: only the local ones and RFC 5322's are read)
for d in '2024-07-01 12:00 CET' '2024-01-01 12:00 CEST' '2024-07-01 12:00 CEST' '2024-01-01 12:00 CET'; do
  r=$(TZ=Europe/Prague date -d "$d" '+%F %T %z' 2>/dev/null); echo "Prague $d: $? $r"
done
# a fixed standard zone name may take an offset after it: UTC+2 is two hours east of UTC; after a summer name or a
# local one it is refused, and "+2 hours" after a name is a relative item
export TZ=Europe/Prague
for w in UTC+2 UTC-2 UTC+0230 UTC+02:30 'UTC +2' 'UTC+ 2' EST+1 EST-1 UT+1 GMT+14 GMT+25 Z+2 UTC+123 UTC+24 \
    UTC+24:01 CEST+1 EDT+1 XYZ+1 'UTC+2 hours' 'UTC+2 days' 'UTC+2 tomorrow' 'UTC+2 +3' 'EST+1 hour' \
    UTC+02:30:10 UTC+2:00:00 UTC+0200:00 +02:30:10 'UTC+2 :30' UTC+02:3 'UTC+2 12:00' 'UTC+2,' 'UTC+2, tomorrow' \
    'UTC,' '12:00' '+02 12:00' 'monday, 12:00' ', tomorrow' '+1 day, +2 hours'; do
  r=$(date -d "2024-07-01 10:00 $w" '+%F %T %z' 2>/dev/null); echo "$w: $? $r"
done
# date -u reads the fixed US names before those of the zone it replaced: EST+1 is -0400 in winter and in summer
export TZ=America/New_York
for d in 2024-01-01 2024-07-01; do
  for w in EST+1 'EST -1:30' EST EDT CST+1 EDT+1; do
    r=$(date -u -d "$d 12:00 $w" '+%F %T %z' 2>/dev/null); echo "-u $d $w: $? $r"
  done
done
