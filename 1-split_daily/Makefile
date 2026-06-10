CXX := g++

ROOT_CFLAGS := $(shell root-config --cflags)
ROOT_LIBS := $(shell root-config --libs)

# === B2MCのパス ===
B2MC_DIR := /home/nu/dhirata/wg_app/WagasciMC
B2MC_INC := $(B2MC_DIR)/include
B2MC_LIB := $(B2MC_DIR)/lib/wagasci/b2

# === コンパイルフラグ ===
CXXFLAGS := -O2 -Wall -Wextra -std=c++17 $(ROOT_CFLAGS) -I$(B2MC_INC)

# === リンクフラグ（ここが重要）===
LDFLAGS := -L$(B2MC_LIB) -Wl,-rpath,$(B2MC_LIB)

# === ライブラリ ===
LDLIBS := $(ROOT_LIBS) -lB2MC

TARGETS := split_daily split_at_time b2split_at_time

.PHONY: all clean

all: $(TARGETS)

split_daily: split_daily.o
	$(CXX) $(LDFLAGS) -o $@ $^ $(LDLIBS)

split_at_time: split_at_time.o
	$(CXX) $(LDFLAGS) -o $@ $^ $(LDLIBS)

b2split_at_time: b2split_at_time.o
	$(CXX) $(LDFLAGS) -o $@ $^ $(LDLIBS)

%.o: %.cpp
	$(CXX) $(CXXFLAGS) -c $< -o $@

clean:
	rm -f $(TARGETS) *.o