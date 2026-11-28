# Write patches, Build 110 against Build 109: wp_eq.sv on its own.
#   make && ./obj_dir/Vwp_eq

all: obj_dir/Vwp_eq

obj_dir/Vwp_eq: tb_wp.cpp wp_eq.sv
	verilator --cc --exe --build -j 2 -O3 -Wno-fatal --top-module wp_eq wp_eq.sv tb_wp.cpp \
		-CFLAGS "-O2 -std=c++17" -o Vwp_eq

clean:
	rm -rf obj_dir
