//-----------------------------------------------------------------------------
// Module:      aes_mix_columns
// 
// Description: AES MixColumns transformation.
//              Mixes bytes within each column using GF(2^8) matrix multiplication.
//              Processes all 4 columns in parallel (combinational).
//
// Operation:   Each column [a0, a1, a2, a3] is transformed to [b0, b1, b2, b3]:
//              b0 = (02 × a0) + (03 × a1) + (01 × a2) + (01 × a3)
//              b1 = (01 × a0) + (02 × a1) + (03 × a2) + (01 × a3)
//              b2 = (01 × a0) + (01 × a1) + (02 × a2) + (03 × a3)
//              b3 = (03 × a0) + (01 × a1) + (01 × a2) + (02 × a3)
//
//              Where + is XOR and × is GF(2^8) multiplication.
//
// References:  FIPS 197, Section 5.1.3
//-----------------------------------------------------------------------------

module aes_mix_columns (
    input  wire [127:0] state_in,   // 128-bit input state
    output wire [127:0] state_out   // 128-bit output state
);

    // BYTE EXTRACTION
    // Extract all 16 bytes for clarity (same mapping as ShiftRows)
    
    // Column 0 (bytes 0-3)
    wire [7:0] s0  = state_in[127:120];
    wire [7:0] s1  = state_in[119:112];
    wire [7:0] s2  = state_in[111:104];
    wire [7:0] s3  = state_in[103:96];
    
    // Column 1 (bytes 4-7)
    wire [7:0] s4  = state_in[95:88];
    wire [7:0] s5  = state_in[87:80];
    wire [7:0] s6  = state_in[79:72];
    wire [7:0] s7  = state_in[71:64];
    
    // Column 2 (bytes 8-11)
    wire [7:0] s8  = state_in[63:56];
    wire [7:0] s9  = state_in[55:48];
    wire [7:0] s10 = state_in[47:40];
    wire [7:0] s11 = state_in[39:32];
    
    // Column 3 (bytes 12-15)
    wire [7:0] s12 = state_in[31:24];
    wire [7:0] s13 = state_in[23:16];
    wire [7:0] s14 = state_in[15:8];
    wire [7:0] s15 = state_in[7:0];

    // GF(2^8) MULTIPLICATION RESULTS
    // We need ×2 and ×3 for each of the 16 bytes.
    // ×1 is just the original byte (no computation needed).
    
    // Column 0: ×2 results
    wire [7:0] s0_x2, s1_x2, s2_x2, s3_x2;
    // Column 0: ×3 results  
    wire [7:0] s0_x3, s1_x3, s2_x3, s3_x3;
    
    // Column 1: ×2 results
    wire [7:0] s4_x2, s5_x2, s6_x2, s7_x2;
    // Column 1: ×3 results
    wire [7:0] s4_x3, s5_x3, s6_x3, s7_x3;
    
    // Column 2: ×2 results
    wire [7:0] s8_x2, s9_x2, s10_x2, s11_x2;
    // Column 2: ×3 results
    wire [7:0] s8_x3, s9_x3, s10_x3, s11_x3;
    
    // Column 3: ×2 results
    wire [7:0] s12_x2, s13_x2, s14_x2, s15_x2;
    // Column 3: ×3 results
    wire [7:0] s12_x3, s13_x3, s14_x3, s15_x3;

    // INSTANTIATE GF MULTIPLIERS
    // Column 0 multipliers
    gf_mult_2 u_mult2_s0  (.in_byte(s0),  .out_byte(s0_x2));
    gf_mult_2 u_mult2_s1  (.in_byte(s1),  .out_byte(s1_x2));
    gf_mult_2 u_mult2_s2  (.in_byte(s2),  .out_byte(s2_x2));
    gf_mult_2 u_mult2_s3  (.in_byte(s3),  .out_byte(s3_x2));
    
    gf_mult_3 u_mult3_s0  (.in_byte(s0),  .out_byte(s0_x3));
    gf_mult_3 u_mult3_s1  (.in_byte(s1),  .out_byte(s1_x3));
    gf_mult_3 u_mult3_s2  (.in_byte(s2),  .out_byte(s2_x3));
    gf_mult_3 u_mult3_s3  (.in_byte(s3),  .out_byte(s3_x3));
    
    // Column 1 multipliers
    gf_mult_2 u_mult2_s4  (.in_byte(s4),  .out_byte(s4_x2));
    gf_mult_2 u_mult2_s5  (.in_byte(s5),  .out_byte(s5_x2));
    gf_mult_2 u_mult2_s6  (.in_byte(s6),  .out_byte(s6_x2));
    gf_mult_2 u_mult2_s7  (.in_byte(s7),  .out_byte(s7_x2));
    
    gf_mult_3 u_mult3_s4  (.in_byte(s4),  .out_byte(s4_x3));
    gf_mult_3 u_mult3_s5  (.in_byte(s5),  .out_byte(s5_x3));
    gf_mult_3 u_mult3_s6  (.in_byte(s6),  .out_byte(s6_x3));
    gf_mult_3 u_mult3_s7  (.in_byte(s7),  .out_byte(s7_x3));
    
    // Column 2 multipliers
    gf_mult_2 u_mult2_s8  (.in_byte(s8),  .out_byte(s8_x2));
    gf_mult_2 u_mult2_s9  (.in_byte(s9),  .out_byte(s9_x2));
    gf_mult_2 u_mult2_s10 (.in_byte(s10), .out_byte(s10_x2));
    gf_mult_2 u_mult2_s11 (.in_byte(s11), .out_byte(s11_x2));
    
    gf_mult_3 u_mult3_s8  (.in_byte(s8),  .out_byte(s8_x3));
    gf_mult_3 u_mult3_s9  (.in_byte(s9),  .out_byte(s9_x3));
    gf_mult_3 u_mult3_s10 (.in_byte(s10), .out_byte(s10_x3));
    gf_mult_3 u_mult3_s11 (.in_byte(s11), .out_byte(s11_x3));
    
    // Column 3 multipliers
    gf_mult_2 u_mult2_s12 (.in_byte(s12), .out_byte(s12_x2));
    gf_mult_2 u_mult2_s13 (.in_byte(s13), .out_byte(s13_x2));
    gf_mult_2 u_mult2_s14 (.in_byte(s14), .out_byte(s14_x2));
    gf_mult_2 u_mult2_s15 (.in_byte(s15), .out_byte(s15_x2));
    
    gf_mult_3 u_mult3_s12 (.in_byte(s12), .out_byte(s12_x3));
    gf_mult_3 u_mult3_s13 (.in_byte(s13), .out_byte(s13_x3));
    gf_mult_3 u_mult3_s14 (.in_byte(s14), .out_byte(s14_x3));
    gf_mult_3 u_mult3_s15 (.in_byte(s15), .out_byte(s15_x3));

    // MIXCOLUMNS MATRIX MULTIPLICATION
    
    // Output bytes for each column
    wire [7:0] out0, out1, out2, out3;     // Column 0 output
    wire [7:0] out4, out5, out6, out7;     // Column 1 output
    wire [7:0] out8, out9, out10, out11;   // Column 2 output
    wire [7:0] out12, out13, out14, out15; // Column 3 output
    
    // Column 0 transformation
    assign out0 = s0_x2 ^ s1_x3 ^ s2    ^ s3;      // 02×s0 + 03×s1 + 01×s2 + 01×s3
    assign out1 = s0    ^ s1_x2 ^ s2_x3 ^ s3;      // 01×s0 + 02×s1 + 03×s2 + 01×s3
    assign out2 = s0    ^ s1    ^ s2_x2 ^ s3_x3;   // 01×s0 + 01×s1 + 02×s2 + 03×s3
    assign out3 = s0_x3 ^ s1    ^ s2    ^ s3_x2;   // 03×s0 + 01×s1 + 01×s2 + 02×s3
    
    // Column 1 transformation
    assign out4 = s4_x2 ^ s5_x3 ^ s6    ^ s7;
    assign out5 = s4    ^ s5_x2 ^ s6_x3 ^ s7;
    assign out6 = s4    ^ s5    ^ s6_x2 ^ s7_x3;
    assign out7 = s4_x3 ^ s5    ^ s6    ^ s7_x2;
    
    // Column 2 transformation
    assign out8  = s8_x2  ^ s9_x3  ^ s10    ^ s11;
    assign out9  = s8     ^ s9_x2  ^ s10_x3 ^ s11;
    assign out10 = s8     ^ s9     ^ s10_x2 ^ s11_x3;
    assign out11 = s8_x3  ^ s9     ^ s10    ^ s11_x2;
    
    // Column 3 transformation
    assign out12 = s12_x2 ^ s13_x3 ^ s14    ^ s15;
    assign out13 = s12    ^ s13_x2 ^ s14_x3 ^ s15;
    assign out14 = s12    ^ s13    ^ s14_x2 ^ s15_x3;
    assign out15 = s12_x3 ^ s13    ^ s14    ^ s15_x2;

    // ASSEMBLE OUTPUT STATE
    assign state_out = {
        out0,  out1,  out2,  out3,   // Column 0 (bits 127:96)
        out4,  out5,  out6,  out7,   // Column 1 (bits 95:64)
        out8,  out9,  out10, out11,  // Column 2 (bits 63:32)
        out12, out13, out14, out15   // Column 3 (bits 31:0)
    };

endmodule
