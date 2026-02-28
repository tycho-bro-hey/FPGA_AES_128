//-----------------------------------------------------------------------------
// Module:      gf_mult_3
// 
// Description: Multiplication by 0x03 in GF(2^8).
//              Uses the identity: b × 0x03 = b × (0x02 + 0x01) = xtime(b) XOR b
//
// Mathematics: 0x03 = 0x02 + 0x01 in GF(2^8)
//              Since addition is XOR, and multiplication distributes:
//              b × 0x03 = b × 0x02 + b × 0x01 = xtime(b) XOR b
//
// Example:     0x57 × 0x03:
//              xtime(0x57) = 0xAE (from gf_mult_2)
//              0xAE XOR 0x57 = 0xF9
//              Result: 0xF9
//
// References:  FIPS 197, Section 4.2.1
//-----------------------------------------------------------------------------

module gf_mult_3 (
    input  wire [7:0] in_byte,   // Input byte
    output wire [7:0] out_byte   // Result of in_byte × 0x03 in GF(2^8)
);

    // Internal signal for xtime result
    wire [7:0] xtime_result;

    // Instantiate xtime (multiply by 2)
    gf_mult_2 u_xtime (
        .in_byte(in_byte),
        .out_byte(xtime_result)
    );

    // Multiply by 3 = xtime XOR original
    assign out_byte = xtime_result ^ in_byte;

endmodule
