// ============================================================================
//  tb_wp.cpp - test bench for wp_eq.sv: the Build 110 write patches against
//  Build 109's, clock by clock
//
//  2,000,000 clocks: random CPU addresses (most of them an entry's address),
//  interrupt enable and write data; every 1,000 clocks a new list of 16
//  entries (main RAM words, other words, entries that repeat an earlier
//  entry's address; random store and enable bits; random values). The clock
//  after a new list is skipped (the old logic took the value on the match
//  clock, the new one a clock later). Checks the hit and the written value.
//
//  Usage: make && ./obj_dir/Vwp_eq    (exit code 0: no difference)
//
//  Copyright (C) 2026 Gm0rk - GPL-3.0-or-later
// ============================================================================

#include "Vwp_eq.h"
#include "verilated.h"
#include <cstdio>
#include <cstdint>
#include <random>
int main(int argc, char **argv) {
	Verilated::commandArgs(argc, argv);
	Vwp_eq *m = new Vwp_eq;
	std::mt19937_64 r(12345);
	uint32_t addr[16]; uint16_t data[16];
	long checks = 0, fails = 0, hits = 0, multi = 0;
	auto load = [&]() {
		for (int i = 0; i < 16; i++) {
			uint32_t a = r() & 0xFFFFFFF;
			switch (r() % 4) {               // main RAM words, other words, duplicates
			case 0: a = (0x004u << 18) | (r() & 0x3FFFF); break;
			case 1: a = (0x004u << 18) | (r() & 0xF); break;
			case 2: if (i) a = addr[r() % i]; break;
			default: break;
			}
			addr[i] = a; data[i] = (uint16_t)r();
			for (int w = 0; w < 28; w++) {
				int bit = 28 * i + w;
				uint32_t &word = m->pt_addr[bit / 32];
				if ((a >> w) & 1) word |= 1u << (bit % 32); else word &= ~(1u << (bit % 32));
			}
			int bit = 16 * i;
			uint32_t &dw = m->pt_data[bit / 32];
			dw = (dw & ~(0xFFFFu << (bit % 32))) | ((uint32_t)data[i] << (bit % 32));
		}
		m->pt_store = (uint16_t)r(); m->pt_en = (uint16_t)r();
	};
	load();
	for (long t = 0; t < 2000000; t++) {
		if (t % 1000 == 0) load();                       // a new cheat list; held while the patches run
		uint32_t a = (r() % 3) ? addr[r() % 16] : ((r() % 2) ? ((0x004u << 18) | (r() & 0xF)) : (uint32_t)(r() & 0xFFFFFFF));
		m->mem_addr = a; m->st21 = r() & 1; m->b_wdata = (uint16_t)r();
		m->clk = 0; m->eval(); m->clk = 1; m->eval();
		if (t % 1000 == 0) continue;                     // the first clock after a new list: data may differ by design
		checks++;
		if (m->old_hit) hits++;
		if (m->old_hit != m->new_hit || m->old_wdata != m->new_wdata) {
			if (++fails <= 10) printf("FAIL t=%ld hit %d/%d wdata %04X/%04X\n", t, m->old_hit, m->new_hit, m->old_wdata, m->new_wdata);
		}
	}
	printf("%ld checks, %ld hits, %ld fails\n", checks, hits, fails);
	delete m;
	return fails ? 1 : 0;
}
