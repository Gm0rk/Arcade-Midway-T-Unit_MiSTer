// ============================================================================
//  pw_eq.sv - the protection-window decode of rtl/midway_tunit.sv before and
//  after Build 111, side by side with the same inputs (sim/pw_test)
//
//  Before: decoded from wa (b_addr, the CPU's address registered). After:
//  registered from the CPU's address on the clock b_addr takes it.
//
//  Copyright (C) 2026 Gm0rk - GPL-3.0-or-later
// ============================================================================
module pw_eq (
	input             clk,
	input      [27:0] mem_addr,
	input       [2:0] prot_id,
	input             mk_turbo,
	output      [9:0] o_pw, n_pw
);
localparam P_NONE = 3'd0, P_MK = 3'd1, P_NBAJAM = 3'd2, P_NBAJAMTE = 3'd3,
           P_JDREDD = 3'd4, P_MK2 = 3'd5;
reg [27:0] b_addr;
always @(posedge clk) b_addr <= mem_addr;
wire o_pw_mk = (prot_id == P_MK) && (b_addr[27:16] == 12'h01B) && (b_addr[15:12] <= 4'h6);  // 0x01B00000-0x01B6FFFF
wire o_pw_nba = (prot_id == P_NBAJAM) && (b_addr >= 28'h01B1402) && (b_addr <= 28'h01B2503);
wire o_pw_te1 = (prot_id == P_NBAJAMTE) && (b_addr >= 28'h01B15F4) && (b_addr <= 28'h01B37F5);
wire o_pw_te2 = (prot_id == P_NBAJAMTE) && (b_addr >= 28'h01B95F4) && (b_addr <= 28'h01BB7F5);
wire o_pw_jd = (prot_id == P_JDREDD) && (b_addr[27:16] == 12'h01B);                      // 0x01B00000-0x01BFFFFF
wire o_pw_mk2w = (prot_id == P_MK2) && ((b_addr[27:1] == 27'h0079063) || (b_addr[27:1] == 27'h007A141));
wire o_pw_mk2d = (prot_id == P_MK2) && ((b_addr[27:1] == 27'h00D0C87) || (b_addr[27:2] == 26'h0068F43));
wire o_pw_mk2s = (prot_id == P_MK2) && (b_addr[27:1] == 27'h00D0C8E);
wire o_pw_mk2c = (prot_id == P_MK2) && ((b_addr[27:1] == 27'h00ECE8F) || (b_addr[27:1] == 27'h00EF7C9));
wire o_pw_turbo = mk_turbo && (b_addr == 28'hFFFFF40);

reg pw_mk = 1'b0, pw_nba = 1'b0, pw_te1 = 1'b0, pw_te2 = 1'b0, pw_jd = 1'b0,
    pw_mk2w = 1'b0, pw_mk2d = 1'b0, pw_mk2s = 1'b0, pw_mk2c = 1'b0, pw_turbo = 1'b0;
always @(posedge clk) begin
	pw_mk    <= (prot_id == P_MK) && (mem_addr[27:16] == 12'h01B) && (mem_addr[15:12] <= 4'h6);  // 0x01B00000-0x01B6FFFF
	pw_nba   <= (prot_id == P_NBAJAM) && (mem_addr >= 28'h01B1402) && (mem_addr <= 28'h01B2503);
	pw_te1   <= (prot_id == P_NBAJAMTE) && (mem_addr >= 28'h01B15F4) && (mem_addr <= 28'h01B37F5);
	pw_te2   <= (prot_id == P_NBAJAMTE) && (mem_addr >= 28'h01B95F4) && (mem_addr <= 28'h01BB7F5);
	pw_jd    <= (prot_id == P_JDREDD) && (mem_addr[27:16] == 12'h01B);                      // 0x01B00000-0x01BFFFFF
	pw_mk2w  <= (prot_id == P_MK2) && ((mem_addr[27:1] == 27'h0079063) || (mem_addr[27:1] == 27'h007A141));
	pw_mk2d  <= (prot_id == P_MK2) && ((mem_addr[27:1] == 27'h00D0C87) || (mem_addr[27:2] == 26'h0068F43));
	pw_mk2s  <= (prot_id == P_MK2) && (mem_addr[27:1] == 27'h00D0C8E);
	pw_mk2c  <= (prot_id == P_MK2) && ((mem_addr[27:1] == 27'h00ECE8F) || (mem_addr[27:1] == 27'h00EF7C9));
	pw_turbo <= mk_turbo && (mem_addr == 28'hFFFFF40);
end

assign o_pw = {o_pw_mk, o_pw_nba, o_pw_te1, o_pw_te2, o_pw_jd, o_pw_mk2w, o_pw_mk2d, o_pw_mk2s, o_pw_mk2c, o_pw_turbo};
assign n_pw = {pw_mk, pw_nba, pw_te1, pw_te2, pw_jd, pw_mk2w, pw_mk2d, pw_mk2s, pw_mk2c, pw_turbo};
endmodule
