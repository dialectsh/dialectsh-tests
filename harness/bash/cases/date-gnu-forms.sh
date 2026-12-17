# date: %s in the command's own zone (date -u +%s was an hour off where the process's zone is not UTC: probe 2, tasks
# 242 and 325), the forms GNU date reads that scripts use (openssl's notAfter, RFC 2822, relative items: tasks 235,
# 274, 325, 332), and what neither reads
export TZ=Europe/Prague
date -u -d '2026-03-29T00:00:00Z' +%s
date -u -d @0 +%s
date -u -d @0 '+%s %F %T %z %Z'
TZ=UTC date -d '2026-03-29T00:00:00Z' +%s
TZ=America/New_York date -d @0 '+%s %F %T %z'
for d in '2026-03-29T00:00:00+01:00' '2026-03-29T00:00:00-05:00' '2026-03-29 00:00:00' '2026-07-01 12:00'; do
  printf '%s -> %s | %s\n' "$d" "$(date -d "$d" +%s)" "$(date -u -d "$d" +%s)"
done
[ "$(date -u +%s)" = "$(date +%s)" ] || [ "$(date -u +%s)" = "$(( $(date +%s) - 1 ))" ] && echo 'now: same epoch'
for d in 'Mar 10 12:00:00 2026 GMT' 'Jan  5 12:00:00 2027 GMT' 'Jan  5 12:00:00 2027' '01 Mar 2026 11:00:03 +0100' \
  'Sun, 01 Mar 2026 11:00:03 +0100' 'Sun, 01 Mar 2026 11:00:03 GMT' 'Mar 10 2026' '10 Mar 2026' 'March 10, 2026' \
  '2026/03/10' '20260327' '2026-03-27 UTC'; do
  printf '%s -> %s | %s\n' "$d" "$(date -d "$d" '+%F %T %z')" "$(date -u -d "$d" '+%F %T %z')"
done
for d in '2026-03-27 + 1 day' '2026-03-27 +1 day' '2026-03-27 1 day' '2026-03-27 -1 day' '2026-03-27 1 day ago' \
  '2026-03-27 next day' '2026-03-27 tomorrow' '2026-03-27 +1 day 2 hours' '2026-03-27 + 2 days ago' \
  '2026-01-31 +1 month' '2026-03-31 -1 month' '2026-03-28 00:00 +1 day' '2026-03-28 12:00 +24 hours' \
  '2026-03-27 12:00 +1 day' '2026-03-27T12:00:00Z +1 day' '2026-03-27 12:00:00 +0100 +1 day' \
  '2026-03-27 + 1 day 00:00' '2026-03-27 00:00 UTC +1 day' '2026-10-24 12:00 +1 day' '2026-10-24 12:00 +24 hours'; do
  printf '%s -> %s | %s\n' "$d" "$(date -d "$d" '+%F %T %z')" "$(date -u -d "$d" '+%F %T %z')"
done
# business days (task 332): the loop advances
d=2026-03-27; n=0; while [ $n -lt 3 ]; do d=$(date -u -d "$d + 1 day" +%F); case $(date -u -d "$d" +%u) in 6|7) ;; *) n=$((n+1));; esac; done; echo "$d"
# relative items after a fixed date (a Friday), so the output does not depend on the day the case runs
for d in tomorrow yesterday today now '+1 day' '1 day ago' '2 weeks ago' 'next week' 'last month' '1 year ago' \
  'fortnight ago' 'tomorrow 10:00' '10:00 tomorrow'; do
  printf '%s -> %s\n' "$d" "$(date -d "2026-03-27 $d" '+%F %T')"
done
# a weekday from today: its day of the week and midnight (GNU date ignores a weekday after a calendar date)
for d in 'next monday' monday 'last friday' 'this thursday' 'monday next week'; do
  printf '%s -> %s\n' "$d" "$(date -d "$d" '+%u %T')"
done
# from now: only the distance, in UTC (no daylight-saving day), allowing for a second boundary
for d in tomorrow yesterday '+1 day' '1 day ago' '2 hours ago'; do
  n=$(TZ=UTC date +%s); s=$(TZ=UTC date -d "$d" +%s); x=$(( s - n ))
  case $d in tomorrow|'+1 day') w=86400;; '2 hours ago') w=-7200;; *) w=-86400;; esac
  [ $x -ge $w ] && [ $x -le $((w + 1)) ] && echo "$d: ok" || echo "$d: $x"
done
# refused by both
for d in 'next' '1 fooday' 'ago' 'noon' '2026-02-29' '2026-13-01' '2026-03-29 02:30' 'next day ago'; do
  date -d "$d" +%s >/dev/null 2>&1; echo "$d: $?"
done
# %0N is the default 9 digits; a % that ends the format is printed as it stands
for f in '+%0N' '+%3N' '+x%' '+%' '+%s.%0N|%Y'; do TZ=UTC date -d @1700000000.123456 "$f"; echo "rc=$?"; done
