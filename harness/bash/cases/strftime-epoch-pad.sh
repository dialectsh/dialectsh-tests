# %s with a width: date and ls pad it as the GNU tools do (zeros, after the sign; _ spaces; - none), bash's
# printf %()T as the C library does (spaces)
case " $BASHDIFF_SKIP " in *" nongnudate "*) exit 0;; esac
for t in 1 -5; do date -d @$t '+[%10s] [%_10s] [%-10s] [%010s] [%^10s] [%2s] [%s]'; done
# + pads with zeros as 0 does, no plus sign; the last of _ - 0 + decides
for t in 1 -5 12345678901; do date -u -d @$t '+[%+10s] [%+s] [%+3s] [%+_10s] [%_+10s] [%+-10s] [%-+10s] [%#+10s]'; done
TZ=America/New_York date -u -d @1 '+[%10s]'
printf '[%(%10s)T] [%(%_10s)T] [%(%-10s)T] [%(%s)T]\n' -5 1 1 1
touch -d @5 f; ls -l --time-style=+[%10s] f | sed 's/.*\[/[/'; rm -f f
