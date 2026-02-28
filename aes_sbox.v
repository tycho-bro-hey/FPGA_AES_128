//-----------------------------------------------------------------------------
// Module:      aes_sbox
// 
// Description: AES S-box (Substitution Box) implementation using a lookup table.
//              This is a purely COMBINATIONAL module - no clock required.
//              Given an 8-bit input byte, outputs the corresponding S-box value.
//
// Application: Used in AES encryption (SubBytes transformation).
//              For AES-128, we instantiate 16 of these in parallel.
//
// References:  FIPS 197, Section 5.1.1
//              https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.197.pdf
//
// Author:      [Your Name]
// Date:        [Current Date]
// Target:      Arty A7-100T (Xilinx Artix-7 XC7A100T)
//-----------------------------------------------------------------------------

module aes_sbox (
    input  wire [7:0] in_byte,   // 8-bit input: byte to be substituted (0x00 to 0xFF)
    output wire [7:0] out_byte   // 8-bit output: substituted byte from S-box lookup
);

    reg [7:0] sbox [0:255];

    // NOTE: sbox.hex path is relative to the simulation/synthesis working directory.
    initial begin
        $readmemh("sbox.hex", sbox);
    end

    assign out_byte = sbox[in_byte];


endmodule
