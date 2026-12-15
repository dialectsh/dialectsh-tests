set dotenv-load
x := env_var("A")
a:
  echo {{x}} $A $B "$C" "$D" $E
  echo "$Q|$R|$S"
