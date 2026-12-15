set ignore-comments
_probe := `echo probe-ran >&2; exit 7`
x := _probe
y := "original"
all: (r "a\u{1}1\u{2}b" "c") (r "a" "b\u{1}1\u{2}c")
r p q:
    @echo ran
c:
    # {{ missing }}
    @echo ok
isfifo:
    @test -p /proc/self/fd/1
v:
    echo hi
