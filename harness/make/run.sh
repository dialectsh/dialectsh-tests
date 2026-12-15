#!/bin/sh
# SPDX-License-Identifier: MIT
# make frontend tests: t/make/run.sh [build dir]. Every line must say ok. Spec: spec/11-make.md
H=$(realpath "$(dirname "$0")/../.."); B=$(realpath "${1:-$H/.tmp/frontends}"); M="$B/dsh-make"; T=$(mktemp -d); bad=0
cd "$T" || exit 1
# m NAME WANT ARGS…: run dsh-make, compare output (lines joined by spaces) and status
m() { n=$1 w=$2; shift 2; got=$(timeout 60 "$M" "$@" </dev/null 2>&1; echo "/$?"); got=$(printf %s "$got" | tr '\n' ' ' | sed 's, */\([0-9]*\) *$,/\1,')
  if [ "$got" = "$w" ]; then echo "ok $n"; else echo "BAD $n: want '$w' got '$got'"; bad=1; fi; }
mkdir src; printf 'int f(void){return 1;}\n' > src/f.c; printf 'int f(void);\nint main(void){return f()-1;}\n' > src/main.c
cat > Makefile <<'E'
# a small C project
CC ?= cc
SRC := $(wildcard src/*.c)
OBJ = $(patsubst src/%.c,obj/%.o,$(SRC))
NAMES = $(notdir $(basename $(SRC)))

.PHONY: all clean names
all: app

app: $(OBJ)
	$(CC) -o $@ $^

obj/%.o: src/%.c | obj
	@echo "compile $< -> $@"
	@$(CC) -c -o $@ $<

obj:
	mkdir -p obj

names:
	@echo $(NAMES) $(words $(SRC)) $(SRC:.c=.x) $$HOME-is-shell

clean:
	-rm -rf obj app
	@false
	@echo not reached
E
m build "mkdir -p obj compile src/f.c -> obj/f.o compile src/main.c -> obj/main.o cc -o app obj/f.o obj/main.o/0"
m uptodate "dsh-make: Nothing to be done for 'all'./0"
sleep 0.05; touch src/f.c
m one-changed "compile src/f.c -> obj/f.o cc -o app obj/f.o obj/main.o/0"
m functions "f main 2 src/f.x src/main.x $HOME-is-shell/0" names
m override "dsh-make: Nothing to be done for 'all'./0" CC=false
m no-rule "dsh-make: *** No rule to make target 'nothere'.  Stop./2" nothere
m failure "rm -rf obj app dsh-make: *** [Makefile:25: clean] Error 1/2" clean
printf 'all:\n\techo $(X) $(Y)\nX = a\nY := $(X)b\nX += c\n' > two.mk
m flavors "echo a c ab a c ab/0" -f two.mk
printf 'all:\n\t$(guile (+ 1 2))\n' > bad.mk
m not-yet "bad.mk:2: *** unsupported: the function 'guile' is not in dialectsh-make.  Stop./2" -f bad.mk
cat > def.mk <<'E'
define GREET
@echo hello
-@false
@echo bye
endef
override CC = mycc
X = 1
undefine X
all:
	$(GREET)
	@echo cc=$(CC) x=[$(X)]
	@echo a \
	  b
E
m define "hello dsh-make: [def.mk:10: all] Error 1 (ignored) bye cc=mycc x=[] a b/0" -f def.mk CC=gcc
m define-j "hello dsh-make: [def.mk:10: all] Error 1 (ignored) bye cc=mycc x=[] a b/0" -j2 -f def.mk CC=gcc
printf 'a: b\n\t@echo a\nb: a\n\t@echo b\n' > loop.mk
m cycle "dsh-make: Circular b <- a dependency dropped. b a/0" -f loop.mk
# -j: recipes run as parallel jobs, in dependency order
rm -rf obj app
out=$(timeout 60 "$M" -j4 </dev/null 2>&1; echo "/$?")
first=$(printf '%s\n' "$out" | head -1); last=$(printf '%s\n' "$out" | tail -2 | head -1); n=$(printf '%s\n' "$out" | grep -c '^compile')
if [ "$first" = "mkdir -p obj" ] && [ "$last" = "cc -o app obj/f.o obj/main.o" ] && [ "$n" = 2 ] && ./app; then echo "ok parallel-build"; else echo "BAD parallel-build: $out"; bad=1; fi
printf 'all: a b c d\na b c d:\n\t@sleep 0.5; echo made $@\n.PHONY: all a b c d\n' > par.mk
s=$(date +%s%N); out=$(timeout 60 "$M" -j 4 -f par.mk </dev/null | sort | tr '\n' ' '); ms=$(( ($(date +%s%N) - s) / 1000000 ))
if [ "$out" = "made a made b made c made d " ] && [ $ms -lt 1500 ]; then echo "ok parallel-time"; else echo "BAD parallel-time: '$out' in $ms ms"; bad=1; fi
printf 'all: ok bad\n.PHONY: all ok bad\nok:\n\t@sleep 0.3; echo ok done\nbad:\n\t@echo failing; false\n' > fail.mk
m parallel-fail "failing dsh-make: *** [fail.mk:6: bad] Error 1 dsh-make: *** Waiting for unfinished jobs.... ok done/2" -j 4 -f fail.mk
# conditionals, include, built-in rule, -n -s
printf 'X = 1\n' > inc.mk
cat > cond.mk <<'E'
include inc.mk
-include nothere.mk
OS = linux
ifeq ($(OS),linux)
  FLAG = L
else ifeq ($(OS),mac)
  FLAG = M
else
  FLAG = ?
endif
ifdef X
  HASX = yes
endif
ifndef NOPE
  UNSET = yes
endif
ifneq "$(X)" "2"
  NOT2 = yes
endif
all:
	@echo $(FLAG) $(HASX) $(UNSET) $(NOT2) $(X)
loud:
	echo loud
E
m cond "L yes yes yes 1/0" -f cond.mk
m cond-else "M yes yes yes 1/0" -f cond.mk OS=mac
m silent "loud/0" -s -f cond.mk loud
m dry "echo loud/0" -n -f cond.mk loud
printf 'ifeq (a,b)\nall:\n' > noend.mk
m missing-endif "noend.mk:3: *** missing 'endif'.  Stop./2" -f noend.mk
mkdir bi; printf 'int main(void){return 0;}\n' > bi/x.c; printf 'x: x.o\n\t$(CC) -o $@ $^\n' > bi/Makefile
m builtin-rule "dsh-make: Entering directory '$T/bi' cc    -c -o x.o x.c cc -o x x.o dsh-make: Leaving directory '$T/bi'/0" -C bi
# a real Makefile: Lua 5.4 from third_party, recursive $(MAKE), -j through MAKEFLAGS
cp -r "$H/lua" lua
out=$(cd lua && timeout 300 "$M" -j4 linux </dev/null 2>&1); st=$?
if [ $st = 0 ] && [ "$(timeout 5 lua/src/lua -e 'io.write(6 * 7)' </dev/null)" = 42 ]; then echo "ok build-lua"; else echo "BAD build-lua: $st $(printf '%s' "$out" | tail -3)"; bad=1; fi
n=$(cd lua && timeout 60 "$M" linux </dev/null 2>&1 | grep -c -- ' -c ')
if [ "$n" = 0 ]; then echo "ok build-lua-uptodate"; else echo "BAD build-lua-uptodate: $n compiles"; bad=1; fi
# onetrue-awk: a recipe-less rule adds prerequisites to the built-in %.o rule; bison and a generated source
cp -r "$H/awk-build" awk
out=$(cd awk && timeout 300 "$M" -f makefile -j4 </dev/null 2>&1); st=$?
if [ $st = 0 ] && [ "$(echo 'a b' | timeout 5 awk/a.out '{print $2}')" = b ]; then echo "ok build-awk"; else echo "BAD build-awk: $st $(printf '%s' "$out" | tail -3)"; bad=1; fi
# behaviours checked against GNU make
mkdir gnu; cd gnu
g() { n=$1 w=$2 mk=$3; shift 3; printf "$mk" > g.mk; m "$n" "$w" -f g.mk "$@"; }
touch out; g phony-forces "rebuilt/0" 'out: force ; @echo rebuilt\n.PHONY: force\nforce:\n'
touch out2; g recipe-less-keeps-prereqs "prepared/0" 'out2: prep\nprep: ; @echo prepared\n'
g repeated-rules "early late deps=early/0" 'all: early\nall: ; @echo "deps=$^"\nall: | late\nearly late: ; @echo $@\n'
g prereqs-read-now "before/0" 'D = before\nall: $(D) ; @echo "$^"\nD = after\nbefore after:\n'
touch x.in; g pattern-chain "made x.mid made x.out rm x.mid/0" 'all: x.out\n%%.out: %%.mid\n\t@touch $@; echo made $@\n%%.mid: %%.in\n\t@touch $@; echo made $@\nx.in:\n'
g parallel-lines "second/0" 'all:\n\t@exit 0\n\t@echo second\n' -j2
touch old; sleep 0.02; touch out8; sleep 0.02; touch new
g auto-vars "^=old new ?=new/0" 'out8: old new new\n\t@echo "^=$^"\n\t@echo "?=$?"\n'
g simple-is-final '$(Y)/0' "Y = expanded\nX := \$\$(Y)\nall: ; @echo '\$(X)'\n"
g cond-in-recipe "yes/0" 'all:\nifeq (yes,yes)\n\t@echo yes\nendif\n'
touch out9; g orderonly-phony "dsh-make: 'out9' is up to date./0" 'out9: | force\n\t@echo rebuilt\n.PHONY: force\nforce:\n'
cd ..
# jobserver: two sub-makes share the top's -j4 (8 jobs of 0.4 s take two rounds); the fifo goes away
mkdir js; printf 'all: s1 s2\n.PHONY: all s1 s2\ns1:\n\t@$(MAKE) -f sub.mk\ns2:\n\t@$(MAKE) -f sub.mk\n' > js/Makefile
printf 'all: a b c d\n.PHONY: all a b c d\na b c d:\n\t@sleep 0.4\n' > js/sub.mk
s=$(date +%s%N); (cd js && TMPDIR=$T timeout 60 "$M" -j4 </dev/null >/dev/null); st=$?; ms=$(( ($(date +%s%N) - s) / 1000000 ))
if [ $st = 0 ] && [ $ms -ge 750 ] && [ $ms -lt 2000 ] && [ -z "$(ls "$T" | grep dsh-make-)" ]; then echo "ok jobserver"; else echo "BAD jobserver: status $st, $ms ms, $(ls "$T" | grep dsh-make-)"; bad=1; fi
printf 'all:\n\t@echo one\n\t@false\n\t@echo never\n' > jl.mk
m parallel-fail-line "one dsh-make: *** [jl.mk:3: all] Error 1/2" -j2 -f jl.mk
# a target variable whose value has `;` (tcc's tests2/Makefile: FILTER += -e 's;..;..;g') is not a rule with a recipe
printf "a b:\n\t@echo \$@ \"\$(F)\"\nF = x\na b: F += \\\\\n  -e 's;1;2;g'\nc: ; @echo c=1\n" > tvsemi.mk
m tvar-semicolon "a x -e 's;1;2;g' b x -e 's;1;2;g' c=1/0" -s -f tvsemi.mk a b c
rm -rf "$T"
exit $bad
