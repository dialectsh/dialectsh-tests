# %(fmt)T in the zone of the script's exported TZ (a prefix assignment too; not the process's), and in its LC_TIME
f='%(%F %T %Z %z %s)T\n'
for z in UTC Asia/Tokyo Europe/Dublin Australia/Lord_Howe America/St_Johns JST-9 '<+0330>-3:30' \
  'CET-1CEST,M3.5.0,M10.5.0/3' 'IST-1GMT0,M10.5.0,M3.5.0/1' 'AAA-2BBB-3,0/0,364/23:59' Nope/Zone '' ':UTC'; do
  for t in 0 1700000000 1711846800 1720000000 1735689599 4102444800 -2000000000; do
    # (BASHDIFF_SKIP universal: the host's glibc names TZ='' Universal, without tzdata-legacy; dialectsh says UTC)
    case "$z| $BASHDIFF_SKIP " in "| "*" universal "*) TZ=$z printf "$z: $f" "$t" | sed 's/ Universal / UTC /';; *) TZ=$z printf "$z: $f" "$t";; esac
  done
done
x=$(export TZ=Asia/Kolkata; printf '%(%H:%M %Z)T' 0); echo "$x"
TZ=UTC; printf '%(%Z)T\n' 0 | wc -c
g() { printf '%(%H %Z)T\n' 0; }; TZ=UTC g
TZ=UTC printf -v v '%(%H %%s %s)T' 86400; echo "$v"
LC_ALL=C TZ=UTC printf '%(%c|%x %X|%A %B %p)T|%()T\n' 0 0
LC_ALL=C; LANG=xx_YY; TZ=UTC printf '%(%c)T\n' 0
