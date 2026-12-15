# W7-50: dequote completion prefixes without expanding or executing them.
for word in "''" "'s" '"s' 's"t"' "s't'" 's\t' 's\' '"s\t' '\\s' '$s' '$(touch bad)' "s' t" "'s\t" "'s\"t" "'s\t'" "'s\"t'"; do
  printf '<%s>\n' "$word"
  compgen -W 'start stop st stat stest' -- "$word"
  echo status=$?
done
mkdir 'some dir'
: > 'some file'
for word in "'so" '"so' 'some\ '; do
  compgen -f -- "$word" | sort
  compgen -d -- "$word" | sort
done
# W7-51: completion reads short option letters, not the help's prose.
for topic in cd kill read printf help; do
  help "$topic" | /usr/bin/sed -n 's/^[[:space:]]*\(-[a-zA-Z@]\)[[:space:]].*/\1/p' | sort -u
done
help -s cd
# Mixed quotes and backslashes exercise each dequoting state, including unfinished quotes.
for first in s t "'" '"' '\'; do
  for second in s t "'" '"' '\'; do
    for third in s t "'" '"' '\'; do
      compgen -W 'start stop st stat stest' -- "$first$second$third"
      echo status=$?
    done
  done
done
