# TaskLang++ Makefile

CC      = gcc
CFLAGS  = -Wall -g

all: tasklang

tasklang: parser.tab.c parser.tab.h lex.yy.c
	$(CC) $(CFLAGS) -o tasklang parser.tab.c lex.yy.c -lfl

parser.tab.c parser.tab.h: parser.y
	bison -d parser.y

lex.yy.c: lexer.l parser.tab.h
	flex lexer.l

clean:
	rm -f tasklang parser.tab.c parser.tab.h lex.yy.c *.o

test: tasklang
	@echo "==============================="
	@echo "TEST 1: Simple daily task"
	@echo "==============================="
	./tasklang < tests/test1_simple.tl

	@echo "==============================="
	@echo "TEST 2: Multi-step workflow"
	@echo "==============================="
	./tasklang < tests/test2_workflow.tl

	@echo "==============================="
	@echo "TEST 3: Weekly task"
	@echo "==============================="
	./tasklang < tests/test3_weekly.tl

	@echo "==============================="
	@echo "TEST 4: Retry and notify"
	@echo "==============================="
	./tasklang < tests/test4_retry.tl

	@echo "==============================="
	@echo "TEST 5: Circular dependency"
	@echo "==============================="
	./tasklang < tests/test5_circular.tl

	@echo "==============================="
	@echo "TEST 6: INVALID - syntax error"
	@echo "==============================="
	./tasklang < tests/test6_invalid.tl || true

	@echo "==============================="
	@echo "TEST 7: INVALID - bad token"
	@echo "==============================="
	./tasklang < tests/test7_badtoken.tl || true
