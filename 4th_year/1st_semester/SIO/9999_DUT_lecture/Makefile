# fan_ctrl: simulation and documentation
RTL = rtl/fan_pkg.sv rtl/fan_regs.sv rtl/fan_fsm.sv rtl/fan_speed_calc.sv rtl/fan_ctrl.sv
TB  = tb/tb_fan_ctrl.sv

# strictest checks: every warning stops the build
WARN = -Wall -Wpedantic --timescale 1ns/1ns
# unknown and uninitialised values get random values, to catch missing resets
SIMFLAGS = --binary --timing --assert --x-assign unique --x-initial unique

# use clang++ (LLVM) if installed, otherwise the default compiler
ifneq ($(shell command -v clang++),)
  COMPILER = --compiler clang -MAKEFLAGS CXX=clang++ -MAKEFLAGS LINK=clang++
  # clang needs C++20 for coroutines, even if Verilator was installed for g++
  COMPILER += -MAKEFLAGS CFG_CXXFLAGS_COROUTINES=-std=gnu++20
endif

.PHONY: all lint sim gtkwave figures docs clean

# first target, so plain "make" runs it
all: lint sim docs

lint:
	verilator --lint-only $(WARN) $(RTL) --top-module fan_ctrl
	verilator --lint-only $(WARN) --timing --assert $(RTL) $(TB) --top-module tb_fan_ctrl
	verilator --lint-only $(WARN) --timing $(RTL) tb/tb_waves.sv --top-module tb_waves

sim:
	mkdir -p build
	verilator $(SIMFLAGS) $(WARN) --trace-fst $(COMPILER) -j 0 \
	  --Mdir build/obj --top-module tb_fan_ctrl $(RTL) $(TB)
	./build/obj/Vtb_fan_ctrl +verilator+rand+reset+2

# opens the simulation signals in GTKWave
gtkwave: sim
	gtkwave --rcvar 'splash_disable on' build/fan.fst

# waveform figures of the document, made from a simulation
figures:
	mkdir -p build
	verilator $(SIMFLAGS) $(WARN) $(COMPILER) -j 0 \
	  --Mdir build/obj_waves --top-module tb_waves $(RTL) tb/tb_waves.sv
	./build/obj_waves/Vtb_waves > build/waves.txt
	sh tb/waves.sh build/waves.txt docs/waves

docs: figures
	cd docs && latexmk -lualatex -interaction=nonstopmode -halt-on-error -outdir=outputs -auxdir=outputs proiect.tex

clean:
	rm -rf build docs/outputs
