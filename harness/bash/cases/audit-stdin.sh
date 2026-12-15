# a script on standard input runs a command at a time: its reads get the lines after it
bash -s <<< $'read -r x; echo "<$x>"\n: payload'
printf 'read -r y\npayload2\necho "<$y>"\n' | bash
printf 'read -r y\npayload3\necho "<$y>"\nhead -1\nrest\necho end\n' > s2; bash < s2
printf 'if true\nthen echo a\nfi\ncat <<E\nb\nE\nf() {\n echo f\n}\nf\necho $((1+\n2))\nexit 3\necho no\n' | bash; echo "st=$?"
printf 'echo a\nif\n' | bash; echo "st=$?"
