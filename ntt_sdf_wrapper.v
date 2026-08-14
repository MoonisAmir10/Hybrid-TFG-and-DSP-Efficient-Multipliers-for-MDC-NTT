`timescale 1ns / 1ps

module ntt_mdc_wrapper
#(
   parameter LOGQ       = 64,
    parameter LOGN       = 4,
    parameter IS_Q_FIXED = 1,
    parameter Q          = 64'd922337203685530009,
    parameter DELAY_ADD  = 2,
    parameter DELAY_SUB  = 2,
    parameter DELAY_MUL  = 2,
    parameter   DSP_W    = 24,
    parameter   DSP_H    = 17,
    parameter DELAY_RED  = TOTAL_LATENCY,
    parameter   TYPE_RED = 1,
    parameter   W        = 16,
    parameter   L        = 4,
    parameter   MULLAT   = 1,
    parameter   ADDPIP   = 0,
    parameter   R_w      = 64'd9223372036854251519,
    parameter DELAY_DIV2 = 1,
    parameter DELAY_BRAM = 1,
    parameter DELAY_BROM = 1,
    parameter DELAY_FIFO = 1,
    parameter BTF_GS     = 0
)(
    input               clk,
    input               rst,
    input               start,
    input               intt,
    input               btf_gs,
    
    input  [LOGQ-1:0]   ntt_in_0,
    input  [LOGQ-1:0]   ntt_in_1,
    input  [LOGQ-1:0]   q,
    
    output              finish,
    output [LOGQ-1:0]   ntt_out_0,
    output [LOGQ-1:0]   ntt_out_1,
    input               pre_start         // Test for TF
);

localparam TOTAL_LATENCY = L*MULLAT + ((LOGQ-W <= 24) ? (((2*LOGQ-47)/W)*(ADDPIP+1)) : (L*(ADDPIP+1))) + (ADDPIP+1);

wire            tf_start      [0:LOGN-1];
wire            stage_start   [0:LOGN-1];
wire [LOGQ-1:0] stage_din_0   [0:LOGN-1];
wire [LOGQ-1:0] stage_din_1   [0:LOGN-1];

wire            stage_finish  [0:LOGN-1];
wire [LOGQ-1:0] stage_dout_0  [0:LOGN-1];
wire [LOGQ-1:0] stage_dout_1  [0:LOGN-1];

wire [LOGN-1:0] stage_tw_addr [0:LOGN-1];
wire [LOGQ-1:0] stage_tw_data [0:LOGN-1];

// minimize fan out
(* dont_touch = "yes" *) reg intt_reg, btf_gs_reg;

reg [LOGN:0] mycount;
reg [LOGN:0] invc;

always @(posedge clk) begin
    intt_reg <= intt;
    btf_gs_reg <= btf_gs;
    
    if (rst) begin
     mycount <= 0;
     invc <= 0;
    end
    else if (start) begin
     mycount <= mycount + 1'b1;
     invc <= invc + 1'b1;
     end
end

// stage composition

generate
    for(genvar g=0; g<LOGN; g=g+1) begin
        if (g==0) begin
            assign stage_start[g] = (intt_reg) ? stage_finish[g+1] : start;
            assign stage_din_0[g] = (intt_reg) ? stage_dout_0[g+1] : ntt_in_0;
            assign stage_din_1[g] = (intt_reg) ? stage_dout_1[g+1] : ntt_in_1;
        end
        else if (g==LOGN-1) begin
            assign stage_start[g] = (intt_reg) ? start    : stage_finish[g-1];
            assign stage_din_0[g] = (intt_reg) ? ntt_in_0 : stage_dout_0[g-1];
            assign stage_din_1[g] = (intt_reg) ? ntt_in_1 : stage_dout_1[g-1];
        end
        else begin
            assign stage_start[g] = (intt_reg) ? stage_finish[g+1] : stage_finish[g-1];
            assign stage_din_0[g] = (intt_reg) ? stage_dout_0[g+1] : stage_dout_0[g-1];
            assign stage_din_1[g] = (intt_reg) ? stage_dout_1[g+1] : stage_dout_1[g-1];
        end
    end
endgenerate

//   For LOGN = 4
//// assign tf_start[0] = (intt_reg) ? stage_finish[1] : start;
//// assign tf_start[1] = (intt_reg) ? ((stage_start[3]) ? ((invc >= 5'd22) ? 1'b1:0):0) : ((stage_start[0]) ? ((mycount >= 6'd8) ? 1'b1:0):0);
//// assign tf_start[2] = (intt_reg) ? ((stage_start[3]) ? ((invc >= 5'd5) ? 1'b1:0):0) : ((stage_start[0]) ? ((mycount >= 6'd25) ? 1'b1:0):0);
//// assign tf_start[3] = (intt_reg) ? pre_start: ((stage_start[0]) ? ((mycount >= 6'd41) ? 1'b1:0):0);

////   For LOGN = 5
// assign tf_start[0] = (intt_reg) ? stage_finish[1] : start;
// assign tf_start[1] = (intt_reg) ? ((stage_start[4]) ? ((invc >= 5'd24) ? 1'b1:0):0) : ((stage_start[0]) ? ((mycount >= 7'd12) ? 1'b1:0):0);
// assign tf_start[2] = (intt_reg) ? ((stage_start[4]) ? ((invc >= 5'd6) ? 1'b1:0):0) : ((stage_start[0]) ? ((mycount >= 7'd31) ? 1'b1:0):0);
// assign tf_start[3] = (intt_reg) ? ((stage_start[4]) ? ((invc >= 5'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 7'd48) ? 1'b1:0):0);
// assign tf_start[4] = (intt_reg) ? pre_start: ((stage_start[0]) ? ((mycount >= 7'd64) ? 1'b1:0):0);

////   For LOGN = 6
// assign tf_start[0] = (intt_reg) ? stage_finish[1] : start;
// assign tf_start[1] = (intt_reg) ? ((stage_start[5]) ? ((invc >= 7'd60) ? 1'b1:0):0) : ((stage_start[0]) ? ((mycount >= 7'd20) ? 1'b1:0):0);
// assign tf_start[2] = (intt_reg) ? ((stage_start[5]) ? ((invc >= 7'd40) ? 1'b1:0):0) : ((stage_start[0]) ? ((mycount >= 7'd43) ? 1'b1:0):0);
// assign tf_start[3] = (intt_reg) ? ((stage_start[5]) ? ((invc >= 7'd22) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 7'd62) ? 1'b1:0):0);
// assign tf_start[4] = (intt_reg) ? ((stage_start[5]) ? ((invc >= 7'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 7'd79) ? 1'b1:0):0);
// assign tf_start[5] = (intt_reg) ? pre_start: ((stage_start[0]) ? ((mycount >= 7'd95) ? 1'b1:0):0);
 
////   For LOGN = 12 (with correction for first 4 stages)
// assign tf_start[0] = (intt_reg) ? stage_finish[1] : start;
// assign tf_start[1] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd671) ? 1'b1:0):0) : ((stage_start[0]) ? ((mycount >= 12'd1039) ? 1'b1:0):0);
// assign tf_start[2] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd399) ? 1'b1:0):0) : ((stage_start[0]) ? ((mycount >= 12'd1566) ? 1'b1:0):0);
// assign tf_start[3] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd255) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 12'd1837) ? 1'b1:0):0);
// assign tf_start[4] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd164) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 12'd1969) ? 1'b1:0):0);
// assign tf_start[5] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd116) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 12'd2048) ? 1'b1:0):0);
// assign tf_start[6] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd84) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 12'd2095) ? 1'b1:0):0);
// assign tf_start[7] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd60) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 12'd2126) ? 1'b1:0):0);
// assign tf_start[8] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd40) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 12'd2149) ? 1'b1:0):0);
// assign tf_start[9] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd22) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 12'd2168) ? 1'b1:0):0);
// assign tf_start[10] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 12'd2185) ? 1'b1:0):0);
// assign tf_start[11] = (intt_reg) ? pre_start: ((stage_start[0]) ? ((mycount >= 12'd2201) ? 1'b1:0):0);
 
//// For LOGN = 15 with correction
// assign tf_start[0] = (intt_reg) ? stage_finish[1] : start;
// assign tf_start[1] = (intt_reg) ? ((stage_start[14]) ? ((invc >= 15'd671) ? 1'b1:0):0) : ((stage_start[0]) ? ((mycount >= 15'd8207) ? 1'b1:0):0);
// assign tf_start[2] = (intt_reg) ? ((stage_start[14]) ? ((invc >= 15'd399) ? 1'b1:0):0) : ((stage_start[0]) ? ((mycount >= 15'd12318) ? 1'b1:0):0);
// assign tf_start[3] = (intt_reg) ? ((stage_start[14]) ? ((invc >= 15'd255) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 15'd14381) ? 1'b1:0):0);
// assign tf_start[4] = (intt_reg) ? ((stage_start[14]) ? ((invc >= 15'd660) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 15'd15409) ? 1'b1:0):0);
// assign tf_start[5] = (intt_reg) ? ((stage_start[14]) ? ((invc >= 15'd388) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 15'd15936) ? 1'b1:0):0);
// assign tf_start[6] = (intt_reg) ? ((stage_start[14]) ? ((invc >= 15'd244) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 15'd16207) ? 1'b1:0):0);
// assign tf_start[7] = (intt_reg) ? ((stage_start[14]) ? ((invc >= 15'd164) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 15'd16350) ? 1'b1:0):0);
// assign tf_start[8] = (intt_reg) ? ((stage_start[14]) ? ((invc >= 15'd116) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 15'd16429) ? 1'b1:0):0);
// assign tf_start[9] = (intt_reg) ? ((stage_start[14]) ? ((invc >= 15'd84) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 15'd16476) ? 1'b1:0):0);
//  assign tf_start[10] = (intt_reg) ? ((stage_start[14]) ? ((invc >= 15'd60) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 15'd16507) ? 1'b1:0):0);
// assign tf_start[11] = (intt_reg) ? ((stage_start[14]) ? ((invc >= 15'd40) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 15'd16530) ? 1'b1:0):0);
// assign tf_start[12] = (intt_reg) ? ((stage_start[14]) ? ((invc >= 15'd22) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 15'd16549) ? 1'b1:0):0);
// assign tf_start[13] = (intt_reg) ? ((stage_start[14]) ? ((invc >= 15'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 15'd16566) ? 1'b1:0):0);
// assign tf_start[14] = (intt_reg) ? pre_start: ((stage_start[0]) ? ((mycount >= 15'd16582) ? 1'b1:0):0);
 
 
// //   For LOGN = 12  without correction for first 4 TF stages
// assign tf_start[0] = (intt_reg) ? stage_finish[1] : start;
// assign tf_start[1] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd660) ? 1'b1:0):0) : ((stage_start[0]) ? ((mycount >= 12'd1028) ? 1'b1:0):0);
// assign tf_start[2] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd388) ? 1'b1:0):0) : ((stage_start[0]) ? ((mycount >= 12'd1555) ? 1'b1:0):0);
// assign tf_start[3] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd244) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 12'd1826) ? 1'b1:0):0);
// assign tf_start[4] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd164) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 12'd1969) ? 1'b1:0):0);
// assign tf_start[5] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd116) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 12'd2048) ? 1'b1:0):0);
// assign tf_start[6] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd84) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 12'd2095) ? 1'b1:0):0);
// assign tf_start[7] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd60) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 12'd2126) ? 1'b1:0):0);
// assign tf_start[8] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd40) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 12'd2149) ? 1'b1:0):0);
// assign tf_start[9] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd22) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 12'd2168) ? 1'b1:0):0);
// assign tf_start[10] = (intt_reg) ? ((stage_start[11]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 12'd2185) ? 1'b1:0):0);
// assign tf_start[11] = (intt_reg) ? pre_start: ((stage_start[0]) ? ((mycount >= 12'd2201) ? 1'b1:0):0);

//   For LOGN = 16
//   NOTE THAT INTT CONTROL SIGNALS ARE INCORRECT
 assign tf_start[0] = (intt_reg) ? stage_finish[1] : start;
 assign tf_start[1] = (intt_reg) ? ((stage_start[15]) ? ((invc >= 12'd60) ? 1'b1:0):0) : ((stage_start[0]) ? ((mycount >= 17'd16388) ? 1'b1:0):0);
 assign tf_start[2] = (intt_reg) ? ((stage_start[15]) ? ((invc >= 12'd40) ? 1'b1:0):0) : ((stage_start[0]) ? ((mycount >= 17'd24595) ? 1'b1:0):0);
 assign tf_start[3] = (intt_reg) ? ((stage_start[15]) ? ((invc >= 12'd22) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd28706) ? 1'b1:0):0);
 assign tf_start[4] = (intt_reg) ? ((stage_start[15]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd30769) ? 1'b1:0):0);
 assign tf_start[5] = (intt_reg) ? ((stage_start[15]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd31808) ? 1'b1:0):0);
 assign tf_start[6] = (intt_reg) ? ((stage_start[15]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32335) ? 1'b1:0):0);
 assign tf_start[7] = (intt_reg) ? ((stage_start[15]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32606) ? 1'b1:0):0);
 assign tf_start[8] = (intt_reg) ? ((stage_start[15]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32749) ? 1'b1:0):0);
 assign tf_start[9] = (intt_reg) ? ((stage_start[15]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32828) ? 1'b1:0):0);
 assign tf_start[10] = (intt_reg) ? ((stage_start[15]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32875) ? 1'b1:0):0);
 assign tf_start[11] = (intt_reg) ? ((stage_start[15]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32906) ? 1'b1:0):0);
 assign tf_start[12] = (intt_reg) ? ((stage_start[15]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32929) ? 1'b1:0):0);
 assign tf_start[13] = (intt_reg) ? ((stage_start[15]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32948) ? 1'b1:0):0);
 assign tf_start[14] = (intt_reg) ? ((stage_start[15]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32965) ? 1'b1:0):0);
 assign tf_start[15] = (intt_reg) ? pre_start: ((stage_start[0]) ? ((mycount >= 17'd32981) ? 1'b1:0):0);

////   For LOGN = 17
//   NOTE THAT INTT CONTROL SIGNALS ARE INCORRECT
// assign tf_start[0] = (intt_reg) ? stage_finish[1] : start;
// assign tf_start[1] = (intt_reg) ? ((stage_start[16]) ? ((invc >= 12'd60) ? 1'b1:0):0) : ((stage_start[0]) ? ((mycount >= 17'd16388) ? 1'b1:0):0);
// assign tf_start[2] = (intt_reg) ? ((stage_start[16]) ? ((invc >= 12'd40) ? 1'b1:0):0) : ((stage_start[0]) ? ((mycount >= 17'd24595) ? 1'b1:0):0);
// assign tf_start[3] = (intt_reg) ? ((stage_start[16]) ? ((invc >= 12'd22) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd28706) ? 1'b1:0):0);
// assign tf_start[4] = (intt_reg) ? ((stage_start[16]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd30769) ? 1'b1:0):0);
// assign tf_start[5] = (intt_reg) ? ((stage_start[16]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd31808) ? 1'b1:0):0);
// assign tf_start[6] = (intt_reg) ? ((stage_start[16]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32335) ? 1'b1:0):0);
// assign tf_start[7] = (intt_reg) ? ((stage_start[16]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32606) ? 1'b1:0):0);
// assign tf_start[8] = (intt_reg) ? ((stage_start[16]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32749) ? 1'b1:0):0);
// assign tf_start[9] = (intt_reg) ? ((stage_start[16]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32828) ? 1'b1:0):0);
// assign tf_start[10] = (intt_reg) ? ((stage_start[16]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32875) ? 1'b1:0):0);
// assign tf_start[11] = (intt_reg) ? ((stage_start[16]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32906) ? 1'b1:0):0);
// assign tf_start[12] = (intt_reg) ? ((stage_start[16]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32929) ? 1'b1:0):0);
// assign tf_start[13] = (intt_reg) ? ((stage_start[16]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32948) ? 1'b1:0):0);
// assign tf_start[14] = (intt_reg) ? ((stage_start[16]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32965) ? 1'b1:0):0);
// assign tf_start[15] = (intt_reg) ? ((stage_start[16]) ? ((invc >= 12'd5) ? 1'b1:0):0): ((stage_start[0]) ? ((mycount >= 17'd32965) ? 1'b1:0):0);
// assign tf_start[16] = (intt_reg) ? pre_start: ((stage_start[0]) ? ((mycount >= 17'd32981) ? 1'b1:0):0);


//   FOR MY TFG
//        (* keep_hierarchy = "yes" *) 
        tw_roms_wrapper #(
            .LOGQ(LOGQ),      
            .LOGN(LOGN),
            .IS_Q_FIXED(IS_Q_FIXED),
            .Q(Q),
            .DELAY_ADD(DELAY_ADD),   
            .DELAY_SUB(DELAY_SUB),   
            .DELAY_MUL(DELAY_MUL),  
            .DSP_W(DSP_W),
            .DSP_H(DSP_H),
            .DELAY_RED(DELAY_RED),
            .TYPE_RED(TYPE_RED),
            .W(W),
            .L(L),
            .MULLAT(MULLAT),
            .ADDPIP(ADDPIP),
            .R_w(R_w),
            .DELAY_DIV2(DELAY_DIV2),
            .DELAY_BRAM(DELAY_BRAM),
            .DELAY_BROM(DELAY_BROM),
            .DELAY_FIFO(DELAY_FIFO),
            .BTF_GS(BTF_GS)
            // specific
            // .STAGE((BTF_GS) ? LOGN-STAGE-1 : STAGE)
        ) TW_GEN (
            clk,
            intt_reg,
            q,
//            stage_tw_addr[0],stage_tw_addr[1],stage_tw_addr[2],stage_tw_addr[3],
            stage_tw_addr,
//            (btf_gs_reg == intt_reg) ? stage_tw_addr[0] : stage_tw_addr[3],
//            (btf_gs_reg == intt_reg) ? stage_tw_addr[1] : stage_tw_addr[2],
//            (btf_gs_reg == intt_reg) ? stage_tw_addr[2] : stage_tw_addr[1],
//            (btf_gs_reg == intt_reg) ? stage_tw_addr[3] : stage_tw_addr[0],

//            stage_tw_data[0],stage_tw_data[1],stage_tw_data[2],stage_tw_data[3]
            stage_tw_data
        );


////// FOR TW_ROM
//generate
//    for(genvar STAGE=0; STAGE<LOGN; STAGE=STAGE+1) begin
////        (* keep_hierarchy = "yes" *) 
//        tw_roms_wrapper #(
//            .LOGQ(LOGQ),      
//            .LOGN(LOGN),
//            .IS_Q_FIXED(IS_Q_FIXED),
//            .Q(Q),
//            .DELAY_ADD(DELAY_ADD),   
//            .DELAY_SUB(DELAY_SUB),   
//            .DELAY_MUL(DELAY_MUL),  
//            .DSP_W(DSP_W),
//            .DSP_H(DSP_H),
//            .DELAY_RED(DELAY_RED),
//            .TYPE_RED(TYPE_RED),
//            .W(W),
//            .L(L),
//            .MULLAT(MULLAT),
//            .ADDPIP(ADDPIP),
//            .R_w(R_w),
//            .DELAY_DIV2(DELAY_DIV2),
//            .DELAY_BRAM(DELAY_BRAM),
//            .DELAY_BROM(DELAY_BROM),
//            .DELAY_FIFO(DELAY_FIFO),
//            .BTF_GS(BTF_GS),
//            // specific
//            // .STAGE((BTF_GS) ? LOGN-STAGE-1 : STAGE)
//            .STAGE(STAGE)
//        ) TW_ROM (
//            clk,
//            intt_reg,
//            q,
//            // (intt) ? stage_tw_addr[LOGN-STAGE-1] : stage_tw_addr[STAGE],
//            // (btf_gs_reg) ? ( (intt_reg) ? stage_tw_addr[STAGE] : stage_tw_addr[LOGN-STAGE-1] )
//            //              : ( (intt_reg) ? stage_tw_addr[LOGN-STAGE-1] : stage_tw_addr[STAGE] ),
//            (btf_gs_reg == intt_reg) ? stage_tw_addr[STAGE] : stage_tw_addr[LOGN-STAGE-1],
//            stage_tw_data[STAGE]
//        );
//end        
//endgenerate        
        
generate
    for(genvar STAGE=0; STAGE<LOGN; STAGE=STAGE+1) begin
//        (* keep_hierarchy = "yes" *) 
        ntt_mdc_stage #(
            .LOGQ(LOGQ),      
            .LOGN(LOGN),
            .IS_Q_FIXED(IS_Q_FIXED),
            .Q(Q),
            .DELAY_ADD(DELAY_ADD),   
            .DELAY_SUB(DELAY_SUB),   
            .DELAY_MUL(DELAY_MUL),  
            .DSP_W(DSP_W),
            .DSP_H(DSP_H),
            .DELAY_RED(DELAY_RED),
            .TYPE_RED(TYPE_RED),
            .W(W),
            .L(L),
            .MULLAT(MULLAT),
            .ADDPIP(ADDPIP),
            .R_w(R_w),
            .DELAY_DIV2(DELAY_DIV2),
            .DELAY_BRAM(DELAY_BRAM),
            .DELAY_BROM(DELAY_BROM),
            .DELAY_FIFO(DELAY_FIFO),
            .BTF_GS(BTF_GS),
            // specific
            .STAGE(STAGE)
        ) NTT_MDC_STAGE (
            clk,
            rst,
            stage_start[STAGE],
   /*my addition*/         tf_start[STAGE],
            intt_reg,
            btf_gs_reg,
            stage_din_0[STAGE],
            stage_din_1[STAGE],
            q,
            stage_finish[STAGE],
            stage_dout_0[STAGE],
            stage_dout_1[STAGE],
            stage_tw_addr[STAGE],
            // (intt) ? stage_tw_data[LOGN-STAGE-1] : stage_tw_data[STAGE]
            // (btf_gs_reg) ? ( (intt_reg) ? stage_tw_data[STAGE] : stage_tw_data[LOGN-STAGE-1] )
            //              : ( (intt_reg) ? stage_tw_data[LOGN-STAGE-1] : stage_tw_data[STAGE] )
            (btf_gs_reg == intt_reg) ? stage_tw_data[STAGE] : stage_tw_data[LOGN-STAGE-1]
        );
    end
endgenerate

// output 
assign finish    = (intt_reg) ? stage_finish[0] : stage_finish[LOGN-1];
assign ntt_out_0 = (intt_reg) ? stage_dout_0[0] : stage_dout_0[LOGN-1];
assign ntt_out_1 = (intt_reg) ? stage_dout_1[0] : stage_dout_1[LOGN-1];

endmodule