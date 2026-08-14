`timescale 1ns / 1ps

module tw_roms_wrapper
#(
    parameter LOGQ       = 0,
    parameter LOGN       = 0,
    parameter IS_Q_FIXED = 0,
    parameter Q          = 0,
    parameter DELAY_ADD  = 0,
    parameter DELAY_SUB  = 0,
    parameter DELAY_MUL  = 0,
    parameter   DSP_W    = 0,
    parameter   DSP_H    = 0,
    parameter DELAY_RED  = 0,
    parameter   TYPE_RED = 0,
    parameter   W        = 0,
    parameter   L        = 0,
    parameter   MULLAT   = 0,
    parameter   ADDPIP   = 0,
    parameter   R_w      = 0,
    parameter DELAY_DIV2 = 0,
    parameter DELAY_BRAM = 0,
    parameter DELAY_BROM = 0,
    parameter DELAY_FIFO = 0,
    parameter BTF_GS     = 0,
    // specific
    parameter STAGE      = 0
)(
    input               clk,
    input               intt,
    input  [LOGQ-1:0]   q,
    //input  [LOGN-1:0]   raddr_0,raddr_1,raddr_2,raddr_3,
    input  [LOGN-1:0]   raddr [0:LOGN-1],  
    output [LOGQ-1:0]   dout [0:LOGN-1]
);

    wire [LOGQ-1:0] data_itw [0:LOGN-1];

    wire [LOGQ-1:0] data_tw [0:LOGN-1];
    
    reg [LOGQ-1:0] data_out [0:LOGN-1];
    
    reg rst = 1'b0;
    
////    generate begin
//            tw_rom_15_intt_nwc #(LOGN, LOGQ, DELAY_BROM, 15) itw15  (clk, raddr[15], data_itw[15]);
 
//            tw_rom_14_intt_nwc #(LOGN, LOGQ, DELAY_BROM, 14) itw14  (clk, raddr[14], data_itw[14]);
 
//            tw_rom_13_intt_nwc #(LOGN, LOGQ, DELAY_BROM, 13) itw13  (clk, raddr[13], data_itw[13]);
 
//            tw_rom_12_intt_nwc #(LOGN, LOGQ, DELAY_BROM, 12) itw12  (clk, raddr[12], data_itw[12]);
 
//            tw_rom_11_intt_nwc #(LOGN, LOGQ, DELAY_BROM, 11) itw11  (clk, raddr[11], data_itw[11]);

//            tw_rom_10_intt_nwc #(LOGN, LOGQ, DELAY_BROM, 10) itw10  (clk, raddr[10], data_itw[10]);
            
//            tw_rom_9_intt_nwc #(LOGN, LOGQ, DELAY_BROM, 9) itw9  (clk, raddr[9], data_itw[9]);
             
//            tw_rom_8_intt_nwc #(LOGN, LOGQ, DELAY_BROM, 8) itw8  (clk, raddr[8], data_itw[8]);

//            tw_rom_7_intt_nwc #(LOGN, LOGQ, DELAY_BROM, 7) itw7  (clk, raddr[7], data_itw[7]);
             
//            tw_rom_6_intt_nwc #(LOGN, LOGQ, DELAY_BROM, 6) itw6  (clk, raddr[6], data_itw[6]);
             
//            tw_rom_5_intt_nwc #(LOGN, LOGQ, DELAY_BROM, 5) itw5  (clk, raddr[5], data_itw[5]);

//            tw_rom_4_intt_nwc #(LOGN, LOGQ, DELAY_BROM, 4) itw4  (clk, raddr[4], data_itw[4]);
            
//            tw_rom_3_intt_nwc #(LOGN, LOGQ, DELAY_BROM, 3) itw3  (clk, raddr[3], data_itw[3]);

//            tw_rom_2_intt_nwc #(LOGN, LOGQ, DELAY_BROM, 2) itw2  (clk, raddr[2], data_itw[2]);

//            tw_rom_1_intt_nwc #(LOGN, LOGQ, DELAY_BROM, 1) itw1  (clk, raddr[1], data_itw[1]);

//            tw_rom_0_intt_nwc #(LOGN, LOGQ, DELAY_BROM, 0) itw0  (clk, raddr[0], data_itw[0]);
            
//            // assign data_tw = 1;
            
//            tw_rom_15_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, 15) tw15  (clk, raddr[15], data_tw[15]);
              
//            tw_rom_14_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, 14) tw14  (clk, raddr[14], data_tw[14]);
                        
//            tw_rom_13_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, 13) tw13  (clk, raddr[13], data_tw[13]);
                    
//            tw_rom_12_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, 12) tw12  (clk, raddr[12], data_tw[12]);
                        
//            tw_rom_11_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, 11) tw11  (clk, raddr[11], data_tw[11]);
            
//            tw_rom_10_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, 10) tw10  (clk, raddr[10], data_tw[10]);
            
//            tw_rom_9_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, 9) tw9  (clk, raddr[9], data_tw[9]);
             
//            tw_rom_8_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, 8) tw8  (clk, raddr[8], data_tw[8]);

//            tw_rom_7_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, 7) tw7  (clk, raddr[7], data_tw[7]);
             
//            tw_rom_6_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, 6) tw6  (clk, raddr[6], data_tw[6]);

//            tw_rom_5_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, 5) tw5  (clk, raddr[5], data_tw[5]);
            
//            tw_rom_4_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, 4) tw4  (clk, raddr[4], data_tw[4]);
            
//            tw_rom_3_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, 3) tw3  (clk, raddr[3], data_tw[3]);

//            tw_rom_2_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, 2) tw2  (clk, raddr[2], data_tw[2]);

//            tw_rom_1_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, 1) tw1  (clk, raddr[1], data_tw[1]);

//            tw_rom_0_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, 0) tw0  (clk, raddr[0], data_tw[0]);

    
     tf_gen_merg #(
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
        ) tf_gen_test (
            clk,
            rst,
            intt,         // FOR INTT SUPPORT
            raddr,
            q,
            data_tw
        );

      

////ONLY FOR TW_ROM: inverse NTT twiddle factor optimization to reduce twiddle rom usage
//    always @(posedge clk) begin
//        data_out <= (intt) ? data_itw : data_tw;
//        end

// For tf_gen
     always @(posedge clk) begin
       data_out <= data_tw;
     end
    
      assign dout = data_out;

endmodule






//`timescale 1ns / 1ps

//module tw_roms_wrapper
//#(
//    parameter LOGQ       = 0,
//    parameter LOGN       = 0,
//    parameter IS_Q_FIXED = 0,
//    parameter Q          = 0,
//    parameter DELAY_ADD  = 0,
//    parameter DELAY_SUB  = 0,
//    parameter DELAY_MUL  = 0,
//    parameter   DSP_W    = 0,
//    parameter   DSP_H    = 0,
//    parameter DELAY_RED  = 0,
//    parameter   TYPE_RED = 0,
//    parameter   W        = 0,
//    parameter   L        = 0,
//    parameter   MULLAT   = 0,
//    parameter   ADDPIP   = 0,
//    parameter   R_w      = 0,
//    parameter DELAY_DIV2 = 0,
//    parameter DELAY_BRAM = 0,
//    parameter DELAY_BROM = 0,
//    parameter DELAY_FIFO = 0,
//    parameter BTF_GS     = 0,
//    // specific
//    parameter STAGE      = 0
//)(
//    input               clk,
//    input               intt,
//    input  [LOGQ-1:0]   q,
//    input  [LOGN-1:0]   raddr, 
//    output [LOGQ-1:0]   dout
//);

//    wire [LOGQ-1:0] data_tw, data_itw;

//    reg [LOGQ-1:0] data_out;
    
//    generate
//        if (STAGE==15) begin
//            tw_rom_15_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) tw15 (clk, raddr, data_tw);
//        end
//        if (STAGE==14) begin
//            tw_rom_14_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) tw14 (clk, raddr, data_tw);
//        end
//        if (STAGE==13) begin
//            tw_rom_13_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) tw13 (clk, raddr, data_tw);
//        end
//        if (STAGE==12) begin
//            tw_rom_12_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) tw12 (clk, raddr, data_tw);
//        end
//        if (STAGE==11) begin
//            tw_rom_11_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) tw11 (clk, raddr, data_tw);
//        end
//        if (STAGE==10) begin
//            tw_rom_10_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) tw10 (clk, raddr, data_tw);
//        end
//        if (STAGE==9) begin
//            tw_rom_9_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) tw9  (clk, raddr, data_tw);
//        end
//        if (STAGE==8) begin
//            tw_rom_8_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) tw8  (clk, raddr, data_tw);
//        end
//        if (STAGE==7) begin
//            tw_rom_7_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) tw7  (clk, raddr, data_tw);
//        end
//        if (STAGE==6) begin
//            tw_rom_6_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) tw6  (clk, raddr, data_tw);
//        end
//        if (STAGE==5) begin
//            tw_rom_5_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) tw5  (clk, raddr, data_tw);
//        end
//        if (STAGE==4) begin
//            tw_rom_4_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) tw4  (clk, raddr, data_tw);
//        end
//        if (STAGE==3) begin
//            tw_rom_3_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) tw3  (clk, raddr, data_tw);
//        end
//        if (STAGE==2) begin
//            tw_rom_2_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) tw2  (clk, raddr, data_tw);
//        end
//        if (STAGE==1) begin
//            tw_rom_1_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) tw1  (clk, raddr, data_tw);
//        end
//        if (STAGE==0) begin
//            tw_rom_0_ntt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) tw0  (clk, raddr, data_tw);
//            // assign data_tw = 1;
//        end
//    endgenerate
    
//    generate
//        if (STAGE==15) begin
//            tw_rom_15_intt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) itw15 (clk, raddr, data_itw);
//        end
//        if (STAGE==14) begin
//            tw_rom_14_intt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) itw14 (clk, raddr, data_itw);
//        end
//        if (STAGE==13) begin
//            tw_rom_13_intt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) itw13 (clk, raddr, data_itw);
//        end
//        if (STAGE==12) begin
//            tw_rom_12_intt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) itw12 (clk, raddr, data_itw);
//        end
//        if (STAGE==11) begin
//            tw_rom_11_intt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) itw11 (clk, raddr, data_itw);
//        end
//        if (STAGE==10) begin
//            tw_rom_10_intt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) itw10 (clk, raddr, data_itw);
//        end
//        if (STAGE==9) begin
//            tw_rom_9_intt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) itw9  (clk, raddr, data_itw);
//        end
//        if (STAGE==8) begin
//            tw_rom_8_intt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) itw8  (clk, raddr, data_itw);
//        end
//        if (STAGE==7) begin
//            tw_rom_7_intt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) itw7  (clk, raddr, data_itw);
//        end
//        if (STAGE==6) begin
//            tw_rom_6_intt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) itw6  (clk, raddr, data_itw);
//        end
//        if (STAGE==5) begin
//            tw_rom_5_intt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) itw5  (clk, raddr, data_itw);
//        end
//        if (STAGE==4) begin
//            tw_rom_4_intt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) itw4  (clk, raddr, data_itw);
//        end
//        if (STAGE==3) begin
//            tw_rom_3_intt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) itw3  (clk, raddr, data_itw);
//        end
//        if (STAGE==2) begin
//            tw_rom_2_intt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) itw2  (clk, raddr, data_itw);
//        end
//        if (STAGE==1) begin
//            tw_rom_1_intt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) itw1  (clk, raddr, data_itw);
//        end
//        if (STAGE==0) begin
//            tw_rom_0_intt_nwc #(LOGN, LOGQ, DELAY_BROM, STAGE) itw0  (clk, raddr, data_itw);
//            // assign data_tw = 1;
//        end
//    endgenerate
      
//    // inverse NTT tiddle factor optimization to reduce twiddle rom usage
//    always @(posedge clk) begin
//        data_out = (intt) ? data_itw : data_tw;
//    end
    
//    assign dout = data_out; 
    
//endmodule