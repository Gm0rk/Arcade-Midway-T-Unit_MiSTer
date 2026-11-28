// ============================================================================
//  tb_pw.cpp - test bench for pw_eq.sv: the Build 111 protection-window
//  decode against Build 110's, clock by clock
//
//  4,000,000 clocks of CPU addresses: each window's first and last word and
//  the words on either side, random words in 0x01B00000-0x01BFFFFF, the
//  single words of Mortal Kombat II and the Turbo Ninja counter, and random
//  addresses. The protection type (0-7) and the Turbo flag change every
//  10,000 clocks; the clock after a change is skipped. All ten window
//  signals are compared.
//
//  Usage: make && ./obj_dir/Vpw_eq    (exit code 0: no difference)
//
//  Copyright (C) 2026 Gm0rk - GPL-3.0-or-later
// ============================================================================

#include "Vpw_eq.h"
#include "verilated.h"
#include <cstdio>
#include <cstdint>
#include <random>

int main(int argc, char **argv)
{
	Verilated::commandArgs(argc, argv);
	Vpw_eq *m = new Vpw_eq;
	std::mt19937_64 r(2026);
	const uint32_t edge[] = { 0x01B00000, 0x01B6FFFF, 0x01B70000, 0x01BFFFFF, 0x01C00000, 0x01AFFFFF,
	                          0x01B1402, 0x01B2503, 0x01B15F4, 0x01B37F5, 0x01B95F4, 0x01BB7F5,
	                          0x00F20C6, 0x00F4282, 0x01A190E, 0x01A3D0C, 0x01A191C, 0x01D9D1E, 0x01DEF92,
	                          0xFFFFF40 };
	const int ne = sizeof(edge) / sizeof(edge[0]);
	long checks = 0, fails = 0, ones = 0;
	for (long t = 0; t < 4000000; t++) {
		bool skip = false;
		if (t % 10000 == 0) { m->prot_id = r() & 7; m->mk_turbo = r() & 1; skip = true; }
		uint32_t a;
		switch (r() % 4) {
		case 0: a = edge[r() % ne] + (int)(r() % 5) - 2; break;
		case 1: a = 0x01B00000 | (r() & 0xFFFF); break;
		case 2: a = 0x01B0000 | (r() & 0xFFFF); break;
		default: a = (uint32_t)r(); break;
		}
		m->mem_addr = a & 0xFFFFFFF;
		m->clk = 0; m->eval(); m->clk = 1; m->eval();
		if (skip || (t % 10000) == 1) continue;
		checks++;
		if (m->o_pw) ones++;
		if (m->o_pw != m->n_pw && ++fails <= 10)
			printf("FAIL t=%ld prot %d addr %07X old %03X new %03X\n", t, m->prot_id, a & 0xFFFFFFF, m->o_pw, m->n_pw);
	}
	printf("%ld checks, %ld in a window, %ld fails\n", checks, ones, fails);
	delete m;
	return fails ? 1 : 0;
}
