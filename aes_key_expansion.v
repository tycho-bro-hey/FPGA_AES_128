//-----------------------------------------------------------------------------
// Module:      aes_key_expansion
// 
// Description: AES-128 Key Expansion module.
//              Generates round keys on-the-fly for the iterative AES architecture.
//              Given the current round key and round number, produces the next round key.
//
// Operation:   Takes current 128-bit round key and round number (1-10)
//              Outputs the next 128-bit round key
//
// Design:      On-the-fly computation (not pre-expanded)
//              - Saves registers (no need to store all 11 keys)
//              - Suitable for low-resource applications like LoRaWAN
//              - One round key computed per clock cycle
//
// References:  FIPS 197, Section 5.2
//-----------------------------------------------------------------------------

`timescale 1ns / 1ps

module aes_key_expansion (
    input  wire [127:0] key_in,      // Current round key (128 bits = 4 words)
    input  wire [3:0]   round_num,   // Round number (1 to 10)
    output wire [127:0] key_out      // Next round key
);

    // WORD EXTRACTION
    // The 128-bit key is divided into four 32-bit words.
    // Using the same bit ordering as our state:
    //   key[127:96]  = W[0] (bytes 0-3)
    //   key[95:64]   = W[1] (bytes 4-7)
    //   key[63:32]   = W[2] (bytes 8-11)
    //   key[31:0]    = W[3] (bytes 12-15)
    
    wire [31:0] w0 = key_in[127:96];   // Word 0
    wire [31:0] w1 = key_in[95:64];    // Word 1
    wire [31:0] w2 = key_in[63:32];    // Word 2
    wire [31:0] w3 = key_in[31:0];     // Word 3

    // STEP 1: RotWord
    // Rotate word W[3] left by one byte position.
    // 
    // If W[3] = [a0, a1, a2, a3], then RotWord(W[3]) = [a1, a2, a3, a0]
    //
    // In terms of bits:
    //   w3 = [31:24, 23:16, 15:8, 7:0]
    //   rot = [23:16, 15:8, 7:0, 31:24]
    
    wire [31:0] rot_word = {w3[23:16], w3[15:8], w3[7:0], w3[31:24]};

    // STEP 2: SubWord
    // Apply the S-box to each byte of the rotated word.
    // We need 4 S-box instances, one for each byte.
    
    wire [7:0] sub_byte_0, sub_byte_1, sub_byte_2, sub_byte_3;
    
    aes_sbox u_sbox_0 (.in_byte(rot_word[31:24]), .out_byte(sub_byte_0));
    aes_sbox u_sbox_1 (.in_byte(rot_word[23:16]), .out_byte(sub_byte_1));
    aes_sbox u_sbox_2 (.in_byte(rot_word[15:8]),  .out_byte(sub_byte_2));
    aes_sbox u_sbox_3 (.in_byte(rot_word[7:0]),   .out_byte(sub_byte_3));
    
    wire [31:0] sub_word = {sub_byte_0, sub_byte_1, sub_byte_2, sub_byte_3};

    // STEP 3: Round Constant (Rcon)
    // The round constant is different for each round.
    // Only the first byte is non-zero.
    //
    // Rcon values follow xtime pattern in GF(2^8):
    //   Round 1:  0x01 (initial)
    //   Round 2:  0x02 (01 × 2)
    //   Round 3:  0x04 (02 × 2)
    //   Round 4:  0x08 (04 × 2)
    //   Round 5:  0x10 (08 × 2)
    //   Round 6:  0x20 (10 × 2)
    //   Round 7:  0x40 (20 × 2)
    //   Round 8:  0x80 (40 × 2)
    //   Round 9:  0x1B (80 × 2, with reduction by 0x1B since MSB was 1)
    //   Round 10: 0x36 (1B × 2)
    //
    // We use a case statement to select the appropriate Rcon.
    
    reg [7:0] rcon_byte;

    always @(*) begin
        case (round_num)
            4'd1:    rcon_byte = 8'h01;
            4'd2:    rcon_byte = 8'h02;
            4'd3:    rcon_byte = 8'h04;
            4'd4:    rcon_byte = 8'h08;
            4'd5:    rcon_byte = 8'h10;
            4'd6:    rcon_byte = 8'h20;
            4'd7:    rcon_byte = 8'h40;
            4'd8:    rcon_byte = 8'h80;
            4'd9:    rcon_byte = 8'h1b;
            4'd10:   rcon_byte = 8'h36;
            default: rcon_byte = 8'h00;  // Should never happen in normal operation
        endcase
    end
    
    // Full Rcon word (only first byte is non-zero)
    wire [31:0] rcon = {rcon_byte, 24'h000000};

    // STEP 4: Generate New Words
    // The key schedule generates 4 new words:
    //
    // new_w0 = w0 XOR SubWord(RotWord(w3)) XOR Rcon
    // new_w1 = w1 XOR new_w0
    // new_w2 = w2 XOR new_w1
    // new_w3 = w3 XOR new_w2
    //
    // Note the dependency chain: each word depends on the previous.
    // This creates a small combinational delay but is acceptable.
    
    wire [31:0] new_w0 = w0 ^ sub_word ^ rcon;
    wire [31:0] new_w1 = w1 ^ new_w0;
    wire [31:0] new_w2 = w2 ^ new_w1;
    wire [31:0] new_w3 = w3 ^ new_w2;

    // OUTPUT ASSEMBLY
    assign key_out = {new_w0, new_w1, new_w2, new_w3};

    // HARDWARE IMPLICATIONS
    // This module contains:
    //   - 4 S-box lookups (4 × 256-entry ROM)
    //   - 1 multiplexer for Rcon (10:1 mux, 8 bits wide)
    //   - Multiple XOR gates for word generation
    //
    // Resources (approximate):
    //   - 4 S-boxes: ~256 LUTs (can share with SubBytes)
    //   - Rcon mux: ~4 LUTs
    //   - XOR logic: ~64 LUTs
    //   - Total: ~324 LUTs if S-boxes are dedicated
    //
    // Note: In a complete AES design, the S-boxes can potentially be
    // shared between SubBytes and KeyExpansion if we're willing to
    // time-multiplex (costs extra cycles but saves area).

endmodule
