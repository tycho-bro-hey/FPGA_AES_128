//-----------------------------------------------------------------------------
// Module:      aes_shift_rows
// 
// Description: AES ShiftRows transformation.
//              Cyclically shifts bytes in each row of the state matrix.
//              This is purely combinational - just wire rearrangement.
//
// Operation:   Row 0: No shift      (bytes stay in place)
//              Row 1: Shift left 1  (bytes rotate left by 1 position)
//              Row 2: Shift left 2  (bytes rotate left by 2 positions)
//              Row 3: Shift left 3  (bytes rotate left by 3 positions)
//
// References:  FIPS 197, Section 5.1.2
//-----------------------------------------------------------------------------

module aes_shift_rows (
    input  wire [127:0] state_in,   // 128-bit input state (16 bytes)
    output wire [127:0] state_out   // 128-bit output state (shifted)
);

    // BYTE EXTRACTION
    
    // Column 0 (bytes 0-3)
    wire [7:0] s0  = state_in[127:120];  // Row 0, Col 0
    wire [7:0] s1  = state_in[119:112];  // Row 1, Col 0
    wire [7:0] s2  = state_in[111:104];  // Row 2, Col 0
    wire [7:0] s3  = state_in[103:96];   // Row 3, Col 0
    
    // Column 1 (bytes 4-7)
    wire [7:0] s4  = state_in[95:88];    // Row 0, Col 1
    wire [7:0] s5  = state_in[87:80];    // Row 1, Col 1
    wire [7:0] s6  = state_in[79:72];    // Row 2, Col 1
    wire [7:0] s7  = state_in[71:64];    // Row 3, Col 1
    
    // Column 2 (bytes 8-11)
    wire [7:0] s8  = state_in[63:56];    // Row 0, Col 2
    wire [7:0] s9  = state_in[55:48];    // Row 1, Col 2
    wire [7:0] s10 = state_in[47:40];    // Row 2, Col 2
    wire [7:0] s11 = state_in[39:32];    // Row 3, Col 2
    
    // Column 3 (bytes 12-15)
    wire [7:0] s12 = state_in[31:24];    // Row 0, Col 3
    wire [7:0] s13 = state_in[23:16];    // Row 1, Col 3
    wire [7:0] s14 = state_in[15:8];     // Row 2, Col 3
    wire [7:0] s15 = state_in[7:0];      // Row 3, Col 3

    // SHIFTROWS TRANSFORMATION
    // Now we rearrange the bytes according to the ShiftRows operation.
    
    assign state_out = {
        // Column 0 (bits 127:96)
        s0,     // [127:120] Row 0 - no shift
        s5,     // [119:112] Row 1 - shifted from column 1
        s10,    // [111:104] Row 2 - shifted from column 2
        s15,    // [103:96]  Row 3 - shifted from column 3
        
        // Column 1 (bits 95:64)
        s4,     // [95:88]   Row 0 - no shift
        s9,     // [87:80]   Row 1 - shifted from column 2
        s14,    // [79:72]   Row 2 - shifted from column 3
        s3,     // [71:64]   Row 3 - wrapped from column 0
        
        // Column 2 (bits 63:32)
        s8,     // [63:56]   Row 0 - no shift
        s13,    // [55:48]   Row 1 - shifted from column 3
        s2,     // [47:40]   Row 2 - wrapped from column 0
        s7,     // [39:32]   Row 3 - wrapped from column 1
        
        // Column 3 (bits 31:0)
        s12,    // [31:24]   Row 0 - no shift
        s1,     // [23:16]   Row 1 - wrapped from column 0
        s6,     // [15:8]    Row 2 - wrapped from column 1
        s11     // [7:0]     Row 3 - wrapped from column 2
    };

endmodule
