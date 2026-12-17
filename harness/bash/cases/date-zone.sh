# date -u and zones in date strings (shunit2's XML timestamps): the zone is the command's, not the process's
# (BASHDIFF_SKIP nongnudate: the host's date is not GNU coreutils', so its date -d is no oracle; not compared there)
case " $BASHDIFF_SKIP " in *" nongnudate "*) echo "not compared: the host's date is not GNU coreutils"; exit 0;; esac
date -u -d @1700000000 '+%F %T %z'
date --utc -d '2023-11-14 22:13:20' '+%F %T %Z'
for d in '2023-11-14T22:13:20+0000' '2023-11-14T22:13:20Z' '2023-11-14 22:13:20 UTC' '2023-11-14T22:13:20+01:00' '2023-11-14 22:13:20' '@1700000000'; do
  printf '%s -> %s\n' "$d" "$(date -d "$d" '+%F %T %z')"
done
TZ=UTC date -d '2023-11-14 22:13:20' '+%F %T %z'
TZ=Asia/Tokyo date -d @1700000000 '+%F %T %z'
date -d @1700000000 '+%F %T %z'
date -D '%Y' -d 2023 >/dev/null 2>&1; echo "-D: $?"
# all in the applet (core/tz.c), no host date: long options, zones in the string, TZ for one command, both sides of
# a repeated hour, several zones at once
date -u -d @1700000000 '+%F %T %z %Z'
date --universal -d '2023-11-14 22:13:20' '+%F %T %Z'
date --date='2023-11-14 22:13:20Z' '+%F %T %z'
for d in '2023-11-14 22:13:20 GMT' '2023-11-14T22:13:20-0530' '2023-07-01 12:00:00' '2023-11-14T22:13:20+01:00'; do
  printf '%s -> %s | %s | %s\n' "$d" "$(date -d "$d" '+%F %T %z %Z')" "$(TZ=America/New_York date -d "$d" '+%F %T %z %Z')" "$(date -u -d "$d" '+%F %T %z %Z')"
done
TZ=Asia/Tokyo date -d @1700000000 '+%F %T %z %Z'
TZ=Europe/Berlin date -d '2023-10-29 02:30:00' '+%F %T %z'
# (BASHDIFF_SKIP universal: the host's glibc names TZ='' Universal, without tzdata-legacy; dialectsh says UTC)
case " $BASHDIFF_SKIP " in *" universal "*) TZ= date -d @0 '+%F %T %z %Z' | sed 's/ Universal$/ UTC/';; *) TZ= date -d @0 '+%F %T %z %Z';; esac
TZ=EST5EDT date -d @1700000000 '+%F %T %z %Z'
TZ=Asia/Tokyo date -d @0 +%H > a & TZ=America/New_York date -d @0 +%H > b & date -u -d @0 +%H > c; wait; cat a b c; rm -f a b c
