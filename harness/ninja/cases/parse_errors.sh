printf 'rule r\n  command = x\n  bogus = 1\n' > build.ninja
n
printf 'build a: nosuch\n' > build.ninja
n
printf 'rule r\n  command = x\nrule r\n  command = y\n' > build.ninja
n
printf 'x = $\n' > build.ninja
n
printf 'x = $!\n' > build.ninja
n
printf 'rule r\n  description = x\n' > build.ninja
n
printf '  x = 1\n' > build.ninja
n
printf 'pool p\n  depth = x\n' > build.ninja
n
printf 'rule r\n  command = touch $out\nbuild a: r\nbuild a: r\n' > build.ninja
n
printf 'build : phony\n' > build.ninja
n
printf 'rule r\n  command = touch $out\nbuild a: r\n  pool = nopool\n' > build.ninja
n
printf 'rule r\n  command = touch $out\nbuild a: r\ndefault b\n' > build.ninja
n
printf 'include nofile.ninja\n' > build.ninja
n
