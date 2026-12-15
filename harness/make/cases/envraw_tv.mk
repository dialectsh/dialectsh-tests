# an environment variable that a target or pattern rule changes reaches the recipe with that value; one they leave alone is exported as it came
#! printf 'debug: CFLAGS += -g -O0\ndebug: build\nbuild:\n\t@echo "make sees: $(CFLAGS)"\n\t@sh -c '"'"'echo "env sees: $$CFLAGS"'"'"'\n' > in1.mk
#! printf 'a: FOO = tgt\nb: FOO := simple\nc: FOO += more\nd:\n%%.x: FOO += pat\nall: a b c d e.x\na b c d e.x:\n\t@printf "$@ env=[%%s]\\n" "$$FOO"\n' > in2.mk
#! printf 'all: B += more\nall:\n\t@$(MAKE) -s -f in4.mk\n' > in3.mk
#! printf 'all:\n\t@printf "sub B=[%%s]\\n" "$$B"\n' > in4.mk
all:
	@env CFLAGS=-O2 $(MAKE) -s -f in1.mk debug
	@env FOO=env $(MAKE) -s -f in2.mk
	@env B='y$$$$z' $(MAKE) -s -f in3.mk
	@env FOO=env $(MAKE) -s -e -f in2.mk
	@env FOO=env $(MAKE) -s -f in2.mk FOO=cmd
#> -s
