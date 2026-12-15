set shell := ["python3", "-c"]
set export
V := "vv"
a p="q":
  import os; print("py", os.environ["V"], os.environ["p"])
sub:
  @echo hidden
