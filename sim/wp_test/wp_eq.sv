// ============================================================================
//  wp_eq.sv - the write patches of rtl/midway_tunit.sv before and after
//  Build 110, side by side with the same inputs (sim/wp_test)
//
//  Before: the hit and the value registered from the CPU's address (16
//  compares, any-of-16 into the value's enable). After: each entry's match
//  registered (wp_m), the hit and the value (the last matching entry) formed
//  from it after the clock. Both give the data of a main RAM write as the
//  board does: the patched value on a hit, else the registered write data.
//
//  Copyright (C) 2026 Gm0rk - GPL-3.0-or-later
// ============================================================================
module wp_eq (
	input             clk,
	input      [27:0] mem_addr,
	input             st21,
	input      [15:0] b_wdata,
	input      [15:0] pt_store, pt_en,
	input      [447:0] pt_addr,
	input      [255:0] pt_data,
	output     [15:0] old_wdata, new_wdata,
	output            old_hit, new_hit
);
reg         o_hit;
reg  [15:0] o_q;
integer     i;
always @(posedge clk) begin
	o_hit <= 1'b0;
	for (i = 0; i < 16; i = i + 1)
		if (pt_store[i] && pt_en[i] && mem_addr == pt_addr[28 * i +: 28] &&
		    ((mem_addr[27:18] != 10'h004) || st21)) begin
			o_hit <= 1'b1;
			o_q   <= pt_data[16 * i +: 16];
		end
end
reg  [15:0] wp_m;
integer     wp_i, wp_j;
always @(posedge clk)
	for (wp_i = 0; wp_i < 16; wp_i = wp_i + 1)
		wp_m[wp_i] <= pt_store[wp_i] && pt_en[wp_i] && mem_addr == pt_addr[28 * wp_i +: 28] &&
		              ((pt_addr[28 * wp_i + 18 +: 10] != 10'h004) || st21);
wire        n_hit = |wp_m;
reg  [15:0] n_q;
always @(*) begin
	n_q = 16'd0;
	for (wp_j = 0; wp_j < 16; wp_j = wp_j + 1)
		if (wp_m[wp_j])
			n_q = pt_data[16 * wp_j +: 16];
end
// b_wdata registered as in the board (b_wdata <= mem_wdata)
reg [15:0] bw;
always @(posedge clk) bw <= b_wdata;
assign old_wdata = o_hit ? o_q : bw;
assign new_wdata = n_hit ? n_q : bw;
assign old_hit = o_hit;
assign new_hit = n_hit;
endmodule
