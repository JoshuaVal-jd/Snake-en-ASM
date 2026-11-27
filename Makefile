all: snake
snake: src/main.s
	as --64 -o main.o $<
	ld -o $@ main.o
test: snake
	python3 tests/test.py
clean:
	rm -f main.o snake
.PHONY: all test clean
