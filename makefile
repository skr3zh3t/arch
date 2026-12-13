CC      := gcc
CFLAGS  := -g -O0 -std=c17 -Wall
ASFLAGS := -g
SRC_DIR := src
BIN_DIR := bin

PART1 := $(BIN_DIR)/part1
PART2 := $(BIN_DIR)/part2

PART2_SRCS := $(SRC_DIR)/part2.c $(SRC_DIR)/part2_intel.S
PART2_OBJ  := $(patsubst $(SRC_DIR)/%.c,$(BIN_DIR)/%.o,$(filter %.c,$(PART2_SRCS))) \
              $(patsubst $(SRC_DIR)/%.S,$(BIN_DIR)/%.o,$(filter %.S,$(PART2_SRCS)))

all: $(PART1) $(PART2)

$(PART1): $(SRC_DIR)/part1_intel.S | $(BIN_DIR)
	$(CC) $(ASFLAGS) -nostdlib -static -no-pie $< -o $@

$(PART2): $(PART2_OBJ)
	$(CC) $(CFLAGS) $(PART2_OBJ) -o $@

FLAGSTAMP := $(BIN_DIR)/cflags.stamp

$(BIN_DIR)/%.o: $(SRC_DIR)/%.c $(FLAGSTAMP)
	$(CC) $(CFLAGS) -MMD -c $< -o $@

$(BIN_DIR)/%.o: $(SRC_DIR)/%.S
	$(CC) $(ASFLAGS) -c $< -o $@

$(BIN_DIR):
	mkdir -p $(BIN_DIR)

.PHONY: FORCE
FORCE:

$(FLAGSTAMP): FORCE
	@mkdir -p $(BIN_DIR)
	@echo "$(CFLAGS)" > $(FLAGSTAMP).tmp
	@if cmp -s $(FLAGSTAMP).tmp $(FLAGSTAMP); then \
	    rm -f $(FLAGSTAMP).tmp; \
	else \
	    mv $(FLAGSTAMP).tmp $(FLAGSTAMP); \
	fi

-include $(wildcard $(BIN_DIR)/*.d)

clean:
	rm -rf $(BIN_DIR)

ifeq ($(LOG),1)
CFLAGS += -DLOG_ENABLED
endif
ifeq ($(INPUT),console)
CFLAGS += -DINPUT_CONSOLE
endif

.PHONY: all clean
