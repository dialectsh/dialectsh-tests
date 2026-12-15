#! printf 'int a(void){return 0;}\n' > a.c; printf 'int main(void){return 0;}\n' > b.c
#>
#>
#! sleep 0.05; touch a.c
#>
#> clean
#> nothere
CC = cc
OBJ = a.o b.o
prog: $(OBJ)
	$(CC) -o $@ $^
.PHONY: clean
clean:
	rm -f prog $(OBJ)
