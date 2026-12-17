# date -d with a zone name: date's own output read back in any zone (the zone in it was skipped, so date -d "$(date -u)"
# was off by the local offset), a name picking its side of a repeated hour, the RFC 5322 names, asctime's form without
# a zone, and a name that is no zone refused (status only: the messages differ)
# (BASHDIFF_SKIP nongnudate: the host's date is not GNU coreutils', so its date -d is no oracle; not compared there)
case " $BASHDIFF_SKIP " in *" nongnudate "*) echo "not compared: the host's date is not GNU coreutils"; exit 0;; esac
export LC_ALL=C
for z in Europe/Prague America/New_York unset; do
  if [ $z = unset ]; then (unset TZ; date -d "$(date -u -d @1797371178)" +%s)
  else TZ=$z date -d "$(TZ=$z date -u -d @1797371178)" +%s; fi
done
for z in Europe/Prague America/New_York Asia/Kolkata Australia/Lord_Howe UTC; do
  for t in 1797371178 1784144778; do s=$(TZ=$z date -d @$t); printf '%s %s -> %s\n' "$z" "$s" "$(TZ=$z date -d "$s" +%s)"; done
done
# date -u reads times without a zone as UTC, and still the names of the zone it replaced
for t in 1797371178 1784144778 1792888200; do TZ=Europe/Prague date -u -d "$(TZ=Europe/Prague date -d @$t)" +%s; done
(unset TZ; date -u -d "$(date -d @1784144778)" +%s)
export TZ=Europe/Prague
date -d 'Sun Oct 25 02:30:00 CEST 2026' +%s
date -d 'Sun Oct 25 02:30:00 CET 2026' +%s
date -d 'Sun Oct 25 02:30:00 cest 2026' '+%F %T %Z'
for w in GMT UT Z utc EST PDT +0100 -05:30; do printf '%s -> %s\n' "$w" "$(date -d "Tue Dec 15 21:46:18 $w 2026" +%s)"; done
for d in '15 Dec 2026 21:46:18 EST' '15 Dec 2026 21:46:18 UT' 'Dec 15 21:46:18 2026 PST' '2026-12-15 21:46:18 PDT' '2026-12-15 10:00 CET' 'Tue Dec 15 21:46:18 UTC 2026 +1 day'; do
  printf '%s -> %s\n' "$d" "$(date -d "$d" +%s)"
done
date -d 'Tue Dec 15 21:46:18 2026' +%s
date -d 'Tue Dec 15 21:46:18 2026' '+%F %T %Z'
date -d 'TZ="Europe/Prague" 2026-12-15 10:00' +%s
TZ=America/New_York date -d 'TZ="Europe/Prague" 2026-12-15 10:00' +%s
for d in 'Tue Dec 15 21:46:18 XYZ 2026' 'Tue Dec 15 21:46:18 CEST 2026' 'Sun Mar 29 02:30:00 CET 2026' '2026-12-15 21:46:18 XYZ'; do
  date -d "$d" +%s 2>/dev/null; echo "$d: $?"
done
# a zone name holds its offset across relative items; a local name its clock does not show then is refused
TZ=America/New_York date -d '2026-03-07 12:00 EST +1 month' +%s
TZ=Europe/Prague date -d '2026-03-28 12:00 CET +1 day' +%s
for z in EST EDT; do TZ=America/New_York date -d "2026-03-08 02:30 $z" +%s 2>/dev/null; echo "gap $z: $?"; done
# the repeated hour in New York by name, and touch with no name takes its first occurrence, as GNU touch
for z in EDT EST; do TZ=America/New_York date -d "Sun Nov  1 01:30:00 $z 2026" +%s; done
TZ=America/New_York touch -d '2026-11-01 01:30' tf; TZ=UTC date -r tf +%s
TZ=America/New_York touch -t 202611010130 tf; TZ=UTC date -r tf +%s
