//-----------------------------------------------------------------------------
// Module:      aes_add_round_key
// 
// Description: AES AddRoundKey transformation.
//              XORs the state with the round key.
//              This is the only operation that uses the secret key.
//
// Operation:   state_out[i] = state_in[i] XOR round_key[i] for all bits
//
// Properties:  - Self-inverse: AddRoundKey(AddRoundKey(x, k), k) = x
//              - Used in both encryption and decryption (identical operation)
//              - Appears 11 times in AES-128 (initial + 10 rounds)
//
// References:  FIPS 197, Section 5.1.4
//-----------------------------------------------------------------------------

`timescale 1ns / 1ps

module aes_add_round_key (
    input  wire [127:0] state_in,    // 128-bit input state
    input  wire [127:0] round_key,   // 128-bit round key
    output wire [127:0] state_out    // 128-bit output state
);

    // THE ENTIRE OPERATION
    // 128-bit XOR of state and round key.
    
    assign state_out = state_in ^ round_key;

endmodule
