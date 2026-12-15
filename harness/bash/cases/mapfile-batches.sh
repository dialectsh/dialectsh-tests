# Stop inside a block, across a block boundary and at an unterminated line.
printf '%070000d:skip:one:two:three:four' 0 >data
{
  mapfile -d : -t -n 1 rows
  echo "${#rows[0]}"
  mapfile -d : -s 1 -n 2 rows
  printf '<%s>\n' "${rows[@]}"
  read -r -d : item
  echo "$item"
  mapfile -d : -t -n 2 rows
  printf '<%s>\n' "${rows[@]}"
} <data
printf 'a\0b\0c\0' >data
{ mapfile -d '' -t -n 2 rows; read -r -d '' more; echo "${rows[@]}" "$more"; } <data
printf 'x\ny\n' | { mapfile -t -n 1 rows; read -r more; echo "${rows[0]}" "$more"; }
