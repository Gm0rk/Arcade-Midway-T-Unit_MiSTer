# Protection-window decode, Build 111 against Build 110: pw_eq.sv on its own.
#   make && ./obj_dir/Vpw_eq

all: obj_dir/Vpw_eq

obj_dir/Vpw_eq: tb_pw.cpp pw_eq.sv
	verilator --cc --exe --build -j 2 -O3 -Wno-fatal --top-module pw_eq pw_eq.sv tb_pw.cpp \
		-CFLAGS "-O2 -std=c++17" -o Vpw_eq

clean:
	rm -rf obj_dir
