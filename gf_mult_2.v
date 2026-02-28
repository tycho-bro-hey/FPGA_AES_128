//-----------------------------------------------------------------------------
// Module:      gf_mult_2
// 
// Description: Multiplication by 0x02 in GF(2^8), also known as "xtime".
//              This is the fundamental operation for GF(2^8) multiplication.
//
// Mathematics: In GF(2^8) with irreducible polynomial m(x) = x^8 + x^4 + x^3 + x + 1:
//              - Multiplication by 0x02 is equivalent to multiplying by x
//              - This is a left shift by 1 bit
//              - If the MSB was 1 (overflow), we reduce by XORing with 0x1B
//              - 0x1B = 0001_1011 represents x^4 + x^3 + x + 1 (lower bits of m(x))
//
// Example:     0x57 × 0x02:
//              0x57 = 0101_0111, MSB = 0
//              Shift left: 1010_1110 = 0xAE
//              No XOR needed (MSB was 0)
//              Result: 0xAE
//
// Example:     0xAE × 0x02:
//              0xAE = 1010_1110, MSB = 1
//              Shift left: 0101_1100 = 0x5C (bit 7 falls off)
//              XOR with 0x1B: 0x5C ^ 0x1B = 0x47
//              Result: 0x47
//
// References:  FIPS 197, Section 4.2.1
//-----------------------------------------------------------------------------

module gf_mult_2 (
    input  wire [7:0] in_byte,   // Input byte
    output wire [7:0] out_byte   // Result of in_byte × 0x02 in GF(2^8)
);

    //-------------------------------------------------------------------------
    // THE XTIME OPERATION
    //-------------------------------------------------------------------------
    // Step 1: Left shift by 1
    //         {in_byte[6:0], 1'b0} shifts left, inserting 0 at LSB
    //
    // Step 2: Conditionally XOR with 0x1B if overflow occurred
    //         Overflow means in_byte[7] was 1 (the bit that "falls off")
    //-------------------------------------------------------------------------

    wire [7:0] shifted = {in_byte[6:0], 1'b0};  // Left shift by 1

    // If MSB was 1, reduce by XORing with 0x1B; otherwise keep shifted value
    assign out_byte = in_byte[7] ? (shifted ^ 8'h1b) : shifted;


endmodule
