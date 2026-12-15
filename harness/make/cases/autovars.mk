#! mkdir -p d; touch d/p1.c p2 p3; sleep 0.05; touch d/out.o; sleep 0.05; touch p2
#>
d/out.o: d/p1.c p2 p3 p2 | oo
	@echo '@=$@ <=$< ^=$^ +=$+ ?=$? |=$| *=$*'
	@echo 'D=$(@D) F=$(@F) <D=$(<D) <F=$(<F) ^D=$(^D)'
oo:
	@echo oo
