SRC = rtl/uart_tx.v rtl/uart_rx.v
TB  = tb/uart_tb.v

.PHONY: all sim wave clean

all: sim

build/sim.vvp: $(SRC) $(TB)
	mkdir -p build
	iverilog -g2012 -o $@ $(SRC) $(TB)

sim: build/sim.vvp
	vvp build/sim.vvp

wave: sim
	gtkwave uart.vcd &

clean:
	rm -rf build *.vcd
