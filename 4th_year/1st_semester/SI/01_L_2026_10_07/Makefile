##
# Project Title
#
# @file
# @version 0.1

CC      = gcc
CFLAGS  = -std=c11 -Wall -Wextra -Wpedantic -O3 -march=native -mtune=native -flto
LDFLAGS = -flto
OUT     = out

SOURCES = $(wildcard [0-9][0-9]_*.c)
TARGETS = $(patsubst %.c,$(OUT)/%.out,$(SOURCES))

.PHONY: all clean 01 02 03 04 05

all: $(TARGETS)

$(OUT):
	mkdir -p $(OUT)

$(OUT)/%.out: %.c | $(OUT)
	$(CC) $(CFLAGS) $< $(LDFLAGS) -o $@

01: $(OUT)/01_hello_world.out
	./$<

02: $(OUT)/02_show_args.out
	./$<

03: $(OUT)/03_fib.out
	./$<

04: $(OUT)/04_print_nums.out
	./$<

05: $(OUT)/05_words_rect_frame.out
	./$<

clean:
	rm -rf $(OUT)

# end
