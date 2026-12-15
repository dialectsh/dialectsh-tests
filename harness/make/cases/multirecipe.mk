#>
all: p1
all: p2 ; @echo "$^|$<"
all: p3
p1 p2 p3:
x: ; @echo x1
x: ; @echo x2
