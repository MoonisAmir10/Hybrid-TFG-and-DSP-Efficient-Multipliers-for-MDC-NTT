import math as M

LOGN = 17
LOGQ = 60

# User-defined configuration for stages to store
STORED_STAGES = 13  # Number of stages to store in memory
assert STORED_STAGES <= LOGN, "STORED_STAGES cannot exceed LOGN."

n = 2**LOGN
psi_table = [1]*n
psi_inv_table = [1]*n

R_w = 9223372036854251519
q = 9223372036855300097

# # For logn = 12 and logq = 64
# psi = 7000248747822997178
# psi_inv = 4159809411629470058

# # For logn = 15 and logq = 64
# psi = 8227115022667265641
# psi_inv = 6698012826912859238

# # For logn = 16 and logq = 64
# psi = 4447484609337983692
# psi_inv = 1403645228515708217

# # # For logn = 16 and logq = 60
# psi=6843743738688749101
# psi_inv=6294016469989839778

# # For logn = 16 and logq = 52
# psi = 4402779579127005718
# psi_inv = 8186390651841331235

# # For logn = 17 and logq = 64
# psi = 7897177185495269299
# psi_inv = 4544297192990278384

# For logn = 17 and logq = 60
psi=1195006529786889436
psi_inv=5659904662123604398


def minimize_sum_factors(N):
    a = int(N**0.5)  # Start from the largest potential square root
    while a > 0:
        if N % a == 0:  # Check divisibility
            b = N // a
            return (a, b)  # Return the pair
        a -= 1  # Decrement and continue search
    return None


def bit_reverse(i, n):
    return int(format(i, '0%db' % n)[::-1], 2)


# Generate PSI and PSI_INV tables
for i in range(1, n):
    psi_table[i] = (psi_table[i-1] * psi) % q
    psi_inv_table[i] = (psi_inv_table[i-1] * psi_inv) % q

psi_table = [(_ * R_w) % q for _ in psi_table]
psi_inv_table = [(_ * R_w) % q for _ in psi_inv_table]

glbl = 0
glbl_inv = 0
total_fact_fntt = 0

with open("new_tf_gen_flex.txt", "w") as file:
    file.write(f"`timescale 1ns / 1ps\n")
    file.write(f"//-------------------------------------------------------------------------------------------------\n\n")
    file.write(f"module tf_gen_merg\n")
    file.write(f"#(\n")
    file.write(f"   parameter LOGN  = {LOGN},\n")
    file.write(f"   parameter LOGQ  = {LOGQ},\n")
    file.write(f"   parameter DELAY = 1,\n")
    file.write(f"   parameter IS_Q_FIXED = 1,\n")
    file.write(f"   parameter Q          = 64'd9223372036855300097,\n")
    file.write(f"   parameter DELAY_ADD  = 2,\n")
    file.write(f"   parameter DELAY_SUB  = 2,\n")
    file.write(f"   parameter DELAY_MUL  = 2,\n")
    file.write(f"   parameter   DSP_W    = 24,\n")
    file.write(f"   parameter   DSP_H    = 17,\n")
    file.write(f"   parameter DELAY_RED  = TOTAL_LATENCY,\n")
    file.write(f"   parameter   TYPE_RED = 1,\n")
    file.write(f"   parameter   W        = 16,    // 16 for 64bit Q, 12 for 32bit Q\n")
    file.write(f"   parameter   L        = 4,  // $ceil(LOGQ/W)\n")
    file.write(f"   parameter   MULLAT   = 1,\n")
    file.write(f"   parameter   ADDPIP   = 0,\n")
    file.write(f"   parameter   R_w      = 64'd9223372036854251519,\n")
    file.write(f"   parameter DELAY_DIV2 = 1,\n")
    file.write(f"   parameter DELAY_BRAM = 1,\n")
    file.write(f"   parameter DELAY_BROM = 1,\n")
    file.write(f"   parameter DELAY_FIFO = 1,\n")
    file.write(f"   parameter BTF_GS     = 0\n")
    file.write(f")(\n")
    file.write(f"    input            clk,\n")
    file.write(f"    input            rst,\n")
    file.write(f"    input            intt,\n")
    file.write(f"    input [LOGN-1:0] raddr [0:LOGN-1],\n")
    file.write(f"    input [LOGQ-1:0] q,\n")
    file.write(f"    output [LOGQ-1:0] out_tf [0:LOGN-1]\n")
    file.write(f");\n\n")
    file.write(f"localparam DELAY_TOTAL = DELAY_ADD + DELAY_MUL + DELAY_RED;\n")
    file.write(f"localparam TOTAL_LATENCY = L*MULLAT + ((LOGQ-W <= 24) ? (((2*LOGQ-47)/W)*(ADDPIP+1)) : (L*(ADDPIP+1))) + (ADDPIP+1);\n\n")
    file.write(f"localparam STORED_STAGES = {STORED_STAGES};         // SET BY USER IN PYTHON TOOL\n")
    file.write(f"                                      // HOW MANY TF STAGES TO BE STORED, REST ARE GENERATED ON THE FLY\n\n")
    file.write(f"wire [LOGQ-1:0] out_mm [0:LOGN-2-(STORED_STAGES-1)];\n\n")
    file.write(f"reg [LOGQ-1:0] out_st[0:(STORED_STAGES-1)];\n\n")
    file.write(f"(* rom_style = \"distributed\" *)\n")
    file.write(f"reg [LOGQ-1:0] out_st_fntt [0:(STORED_STAGES-1)];\n")
    file.write(f"(* rom_style = \"distributed\" *)\n")
    file.write(f"reg [LOGQ-1:0] out_st_intt [0:(STORED_STAGES-1)];\n\n")
    file.write(f"reg [LOGQ-1:0] inp_1_mm [0:LOGN-2-(STORED_STAGES-1)];\n")
    file.write(f"reg [LOGQ-1:0] inp_2_mm [0:LOGN-2-(STORED_STAGES-1)];\n\n")
    file.write(f"(* rom_style = \"distributed\" *)\n")
    file.write(f"reg [LOGQ-1:0] inp_1_mm_intt [0:LOGN-2-(STORED_STAGES-1)];\n")
    file.write(f"(* rom_style = \"distributed\" *)\n")
    file.write(f"reg [LOGQ-1:0] inp_1_mm_fntt [0:LOGN-2-(STORED_STAGES-1)];\n\n")
    file.write(f"(* rom_style = \"distributed\" *)\n")
    file.write(f"reg [LOGQ-1:0] inp_2_mm_intt [0:LOGN-2-(STORED_STAGES-1)];\n")
    file.write(f"(* rom_style = \"distributed\" *)\n")
    file.write(f"reg [LOGQ-1:0] inp_2_mm_fntt [0:LOGN-2-(STORED_STAGES-1)];\n\n")
    file.write(f"generate if (DELAY_BROM == 1) begin\n")
    file.write(f"            for (genvar i = 0; i < LOGN; i++) begin\n")
    file.write(f"              if (i < STORED_STAGES)\n")
    file.write(f"                assign out_tf[i] = out_st[i];\n")
    file.write(f"              else\n")
    file.write(f"                assign out_tf[i] = out_mm[i-STORED_STAGES];\n")
    file.write(f"            end\n")
    file.write(f"      end\n")
    file.write(f"endgenerate\n\n")
    file.write(f"integer i;\n")
    file.write(f"always @(*)\n")
    file.write(f"begin\n")
    file.write(f"  if (intt) begin\n")
    file.write(f"    for (i=0; i<(LOGN-STORED_STAGES); i=i+1) begin\n")
    file.write(f"      inp_1_mm[i] = inp_1_mm_intt[i];\n")
    file.write(f"      inp_2_mm[i] = inp_2_mm_intt[i];\n")
    file.write(f"      end\n")
    file.write(f"  end\n")
    file.write(f"  else begin\n")
    file.write(f"    for (i=0; i<(LOGN-STORED_STAGES); i=i+1) begin\n")
    file.write(f"      inp_1_mm[i] = inp_1_mm_fntt[i];\n")
    file.write(f"      inp_2_mm[i] = inp_2_mm_fntt[i];\n")
    file.write(f"      end\n")
    file.write(f"  end\n")
    file.write(f"end\n\n")
    file.write(f"always @(*)\n")
    file.write(f"begin\n")
    file.write(f"  if (intt) begin\n")
    file.write(f"    for (i=0; i<STORED_STAGES; i=i+1)\n")
    file.write(f"      out_st[i] = out_st_intt[i];\n")
    file.write(f"  end\n")
    file.write(f"  else begin\n")
    file.write(f"    for (i=0; i<STORED_STAGES; i=i+1)\n")
    file.write(f"      out_st[i] = out_st_fntt[i];\n")
    file.write(f"  end\n")
    file.write(f"end\n\n")
    file.write(f"generate\n")
    file.write(f"for (genvar i = 0; i <(LOGN-1-(STORED_STAGES-1)); i++) begin\n")
    file.write(f"  modmul #(\n")
    file.write(f"      .LOGQ(LOGQ),\n")
    file.write(f"      .LOGN(LOGN),\n")
    file.write(f"        .IS_Q_FIXED(IS_Q_FIXED),\n")
    file.write(f"        .Q(Q),\n")
    file.write(f"        .DELAY_ADD(DELAY_ADD),   \n")
    file.write(f"        .DELAY_SUB(DELAY_SUB),   \n")
    file.write(f"        .DELAY_MUL(DELAY_MUL),  \n")
    file.write(f"        .DSP_W(DSP_W),\n")
    file.write(f"        .DSP_H(DSP_H),\n")
    file.write(f"        .DELAY_RED(DELAY_RED),\n")
    file.write(f"        .TYPE_RED(TYPE_RED),\n")
    file.write(f"        .W(W),\n")
    file.write(f"        .L(L),\n")
    file.write(f"        .MULLAT(MULLAT),\n")
    file.write(f"        .ADDPIP(ADDPIP),\n")
    file.write(f"        .DELAY_DIV2(DELAY_DIV2),\n")
    file.write(f"        .DELAY_BRAM(DELAY_BRAM),\n")
    file.write(f"        .DELAY_BROM(DELAY_BROM),\n")
    file.write(f"        .DELAY_FIFO(DELAY_FIFO),\n")
    file.write(f"        .BTF_GS(BTF_GS)\n")
    file.write(f"  ) mm (\n")
    file.write(f"        .clk(clk),\n")
    file.write(f"        .rst(rst),\n")
    file.write(f"        .in_a(inp_1_mm[i]),\n")
    file.write(f"        .in_b(inp_2_mm[i]),\n")
    file.write(f"        .q(q),\n")
    file.write(f"        .out_c(out_mm[i])\n")
    file.write(f"  );\n")
    file.write(f"end\n")
    file.write(f"endgenerate\n\n")

    # NTT Twiddle Factors
    file.write("////////////// NTT Twiddle Factors ////////////////\n")
    for stage in range(STORED_STAGES):
        file.write(f"////////////// Stage {stage} ////////////////\n")
        file.write("always@(posedge clk)\n")
        file.write("begin\n")
        file.write(f"  case(raddr[{stage}][{stage-1 if stage != 0 else 0}:0])\n")
        
        num_entries = 2**stage
        for i in range(num_entries):
            bit_reversed = bit_reverse(glbl+1, LOGN)
            bri = bit_reverse(i, (stage if stage != 0 else 1))
            file.write(f"  {stage if stage != 0 else 1}'d{bri}: out_st_fntt[{stage}] <= {LOGQ}'d{psi_table[bit_reversed]};   // tf_{bit_reversed}\n")
            glbl = glbl + 1
        
        file.write(f"  default: out_st_fntt[{stage}] <= R_w;\n")
        file.write("  endcase\n")
        file.write("end\n\n")

    for stage in range(STORED_STAGES, LOGN):
        file.write(f"////////////// Stage {stage} ////////////////\n")
        min_fact = minimize_sum_factors(2**stage)
        sel_inp1 = M.ceil(M.log2(min_fact[0]))
        sel_inp2 = M.ceil(M.log2(min_fact[1]))
        
        total_fact_fntt = total_fact_fntt + min_fact[0] + min_fact[1]

        # Input Memory 1
        file.write(f"/////////// Inp 1 ///////////\n")
        file.write("always@(posedge clk)\n")
        file.write("begin\n")
        file.write(f"  case(raddr[{stage}][{stage-1}:{sel_inp2}])\n")
        for i in range(min_fact[0]):
            bit_reversed = bit_reverse(i, LOGN)
            bri_ind = bit_reverse(i,sel_inp1)
            file.write(f"  {sel_inp1}'d{bri_ind}: inp_1_mm_fntt[{stage - STORED_STAGES}] <= {LOGQ}'d{psi_table[bit_reversed]};  // tf_{bit_reversed}\n")
        file.write(f"  default: inp_1_mm_fntt[{stage - STORED_STAGES}] <= R_w;\n")
        file.write("  endcase\n")
        file.write("end\n\n")
        
        bits_inp2 = M.log2(bit_reverse(i+1,LOGN)) + 1

        # Input Memory 2
        file.write(f"/////////// Inp 2 ///////////\n")
        file.write("always@(posedge clk)\n")
        file.write("begin\n")
        file.write(f"  case(raddr[{stage}][{sel_inp2-1}:0])\n")
        for i in range(min_fact[1]):
            bit_reversed = bit_reverse(i, sel_inp2)
            bri = bit_reverse(i,sel_inp2)
            shifted_index = bit_reverse(i, bits_inp2) + (2**(LOGN - 1 - stage))
            file.write(f"  {sel_inp2}'d{bri}: inp_2_mm_fntt[{stage - STORED_STAGES}] <= {LOGQ}'d{psi_table[shifted_index]};  // tf_{shifted_index}\n")
        file.write(f"  default: inp_2_mm_fntt[{stage - STORED_STAGES}] <= R_w;\n")
        file.write("  endcase\n")
        file.write("end\n\n")

    # INTT Twiddle Factors
    file.write("////////////// INTT Twiddle Factors ////////////////\n")
    for stage in range(STORED_STAGES):
        file.write(f"////////////// Stage {stage} ////////////////\n")
        file.write("always@(posedge clk)\n")
        file.write("begin\n")
        file.write(f"  case(raddr[{stage}][{stage-1 if stage != 0 else 0}:0])\n")
        
        num_entries = 2**stage
        for i in range(num_entries):
            bit_reversed = bit_reverse(glbl_inv+1, LOGN)
            file.write(f"  {stage if stage != 0 else 1}'d{i}: out_st_intt[{stage}] <= {LOGQ}'d{psi_inv_table[bit_reversed]};   // tf_{bit_reversed}i\n")
            glbl_inv = glbl_inv + 1
        
        file.write(f"  default: out_st_intt[{stage}] <= R_w;\n")
        file.write("  endcase\n")
        file.write("end\n\n")

    for stage in range(STORED_STAGES, LOGN):
        file.write(f"////////////// Stage {stage} ////////////////\n")
        min_fact = minimize_sum_factors(2**stage)
        sel_inp1 = M.ceil(M.log2(min_fact[0]))
        sel_inp2 = M.ceil(M.log2(min_fact[1]))

        # Input Memory 1
        file.write(f"/////////// Inp 1 ///////////\n")
        file.write("always@(posedge clk)\n")
        file.write("begin\n")
        file.write(f"  case(raddr[{stage}][{sel_inp1-1}:0])\n")
        for i in range(min_fact[0]):
            bit_reversed = bit_reverse(i, LOGN)
            file.write(f"  {sel_inp1}'d{i}: inp_1_mm_intt[{stage - STORED_STAGES}] <= {LOGQ}'d{psi_inv_table[bit_reversed]};  // tf_{bit_reversed}i\n")
        file.write(f"  default: inp_1_mm_intt[{stage - STORED_STAGES}] <= R_w;\n")
        file.write("  endcase\n")
        file.write("end\n\n")
        
        bits_inp2 = M.log2(bit_reverse(i+1,LOGN)) + 1

        # Input Memory 2
        file.write(f"/////////// Inp 2 ///////////\n")
        file.write("always@(posedge clk)\n")
        file.write("begin\n")
        file.write(f"  case(raddr[{stage}][{stage-1}:{sel_inp1}])\n")
        for i in range(min_fact[1]):
            bit_reversed = bit_reverse(i, sel_inp2)
            shifted_index = bit_reverse(i, bits_inp2) + (2**(LOGN - 1 - stage))
            file.write(f"  {sel_inp2}'d{i}: inp_2_mm_intt[{stage - STORED_STAGES}] <= {LOGQ}'d{psi_inv_table[shifted_index]};  // tf_{shifted_index}i\n")
        file.write(f"  default: inp_2_mm_intt[{stage - STORED_STAGES}] <= R_w;\n")
        file.write("  endcase\n")
        file.write("end\n\n")
    
    file.write("endmodule")

print("NTT and INTT twiddle factor generation complete!")
print(f"Number of stored TFs for MNTT = {2*total_fact_fntt + glbl + glbl_inv}")
print(f"Number of stored TFs for just stored stages = {glbl + glbl_inv}")
print(f"Number of stored TFs for just OTFG stages = {2*total_fact_fntt}")
