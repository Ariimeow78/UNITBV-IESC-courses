CC = gcc
CPPFLAGS = -Iinclude
CFLAGS = -std=c11 -Wall -Wextra -Wpedantic -O2

OUT_DIR = out
TARGET = $(OUT_DIR)/program
SOURCES = src/main.c src/generate.c src/merge.c src/print.c src/sort.c
OBJECTS = $(patsubst src/%.c,$(OUT_DIR)/%.o,$(SOURCES))

OPT_LEVELS = O0 O1 O2 O3

.PHONY: all build clean profile profile-all opt-O0 opt-O1 opt-O2 opt-O3 performance

all: build

build: $(TARGET)

$(TARGET): $(OBJECTS) | $(OUT_DIR)
	$(CC) $(CFLAGS) $(OBJECTS) -o $@

$(OUT_DIR)/%.o: src/%.c | $(OUT_DIR)
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

$(OUT_DIR):
	mkdir -p $(OUT_DIR)

profile:
	rm -f $(OBJECTS) $(TARGET) gmon.out
	$(MAKE) CFLAGS="$(CFLAGS) -pg" build
	./$(TARGET)
	gprof $(TARGET) gmon.out > $(OUT_DIR)/profil.txt
	rm -f gmon.out

profile-all:
	@for opt in $(OPT_LEVELS); do \
		echo "**** Profiling -$$opt"; \
		rm -f $(OBJECTS) $(TARGET) gmon.out; \
		$(MAKE) CFLAGS="-std=c11 -Wall -Wextra -Wpedantic -$$opt -pg" build; \
		{ time ./$(TARGET); } 2> $(OUT_DIR)/time_$$opt.txt; \
		gprof $(TARGET) gmon.out > $(OUT_DIR)/profil_$$opt.txt; \
		cp $(TARGET) $(OUT_DIR)/program_$$opt; \
		rm -f gmon.out; \
	done

opt-O0:
	$(MAKE) clean
	$(MAKE) CFLAGS="-std=c11 -Wall -Wextra -Wpedantic -O0" build

opt-O1:
	$(MAKE) clean
	$(MAKE) CFLAGS="-std=c11 -Wall -Wextra -Wpedantic -O1" build

opt-O2:
	$(MAKE) clean
	$(MAKE) CFLAGS="-std=c11 -Wall -Wextra -Wpedantic -O2" build

opt-O3:
	$(MAKE) clean
	$(MAKE) CFLAGS="-std=c11 -Wall -Wextra -Wpedantic -O3" build

performance:
	$(MAKE) clean
	$(MAKE) CFLAGS="-std=c11 -Wall -Wextra -Wpedantic -O3 -march=native" build

clean:
	rm -rf $(OUT_DIR) gmon.out profil.txt
