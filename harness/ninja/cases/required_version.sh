printf 'ninja_required_version = 1.5\nrule r\n  command = touch $out\nbuild a: r\n' > build.ninja
n -j1
printf 'ninja_required_version = 9.0\n' > build.ninja
n -j1
