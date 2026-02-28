//-----------------------------------------------------------------------------
// Module:      aes_cipher
// 
// Description: Complete AES-128 encryption core.
//              Iterative architecture: processes one round per clock cycle.
//              Total latency: 12 clock cycles (load + 10 rounds + output)
//
// Interface:   - Synchronous design with active-high reset
//              - Simple valid/ready handshaking protocol
//              - Input: 128-bit plaintext and 128-bit key
//              - Output: 128-bit ciphertext
//
// Operation:   1. Assert 'start' with valid plaintext and key
//              2. Wait for 'done' to be asserted
//              3. Read ciphertext when 'done' is high
//
// Resources:   Designed for Arty A7-100T (Xilinx Artix-7)
//              Estimated: ~2000 LUTs, ~256 flip-flops
//
// References:  FIPS 197
//-----------------------------------------------------------------------------

`timescale 1ns / 1ps

module aes_cipher (
    // Clock and Reset
    input  wire         clk,        // System clock
    input  wire         rst,        // Synchronous reset (active high)
    
    // Control Interface
    input  wire         start,      // Start encryption (pulse)
    output reg          done,       // Encryption complete (level)
    output reg          busy,       // Encryption in progress
    
    // Data Interface
    input  wire [127:0] plaintext,  // 128-bit input plaintext
    input  wire [127:0] key,        // 128-bit cipher key
    output reg  [127:0] ciphertext  // 128-bit output ciphertext
);

    // STATE MACHINE DEFINITION
    localparam STATE_IDLE    = 4'd0;   // Waiting for start
    localparam STATE_INIT    = 4'd1;   // Initial AddRoundKey
    localparam STATE_ROUND1  = 4'd2;   // Rounds 1-9
    localparam STATE_ROUND2  = 4'd3;
    localparam STATE_ROUND3  = 4'd4;
    localparam STATE_ROUND4  = 4'd5;
    localparam STATE_ROUND5  = 4'd6;
    localparam STATE_ROUND6  = 4'd7;
    localparam STATE_ROUND7  = 4'd8;
    localparam STATE_ROUND8  = 4'd9;
    localparam STATE_ROUND9  = 4'd10;
    localparam STATE_ROUND10 = 4'd11;  // Final round (no MixColumns)
    localparam STATE_DONE    = 4'd12;  // Output ready
    
    // INTERNAL REGISTERS
    reg [3:0]   state;          // Current state (FSM)
    reg [3:0]   round_num;      // Current round number (1-10)
    reg [127:0] state_reg;      // AES state (intermediate data)
    reg [127:0] round_key_reg;  // Current round key

    // COMBINATIONAL TRANSFORMATION OUTPUTS
    wire [127:0] sub_bytes_out;
    wire [127:0] shift_rows_out;
    wire [127:0] mix_columns_out;
    wire [127:0] add_round_key_out;
    wire [127:0] next_round_key;

    // SUBBYTES TRANSFORMATION
        wire [7:0] sb_out [0:15];
    
    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : gen_sbox
            aes_sbox u_sbox (
                .in_byte(state_reg[127 - i*8 -: 8]),
                .out_byte(sb_out[i])
            );
        end
    endgenerate
    
    // Assemble SubBytes output from individual S-box outputs
    assign sub_bytes_out = {
        sb_out[0],  sb_out[1],  sb_out[2],  sb_out[3],
        sb_out[4],  sb_out[5],  sb_out[6],  sb_out[7],
        sb_out[8],  sb_out[9],  sb_out[10], sb_out[11],
        sb_out[12], sb_out[13], sb_out[14], sb_out[15]
    };

    // SHIFTROWS TRANSFORMATION
    aes_shift_rows u_shift_rows (
        .state_in(sub_bytes_out),
        .state_out(shift_rows_out)
    );

    // MIXCOLUMNS TRANSFORMATION
    aes_mix_columns u_mix_columns (
        .state_in(shift_rows_out),
        .state_out(mix_columns_out)
    );

    // ADDROUNDKEY TRANSFORMATION
    wire [127:0] pre_add_key;
    assign pre_add_key = (state == STATE_ROUND10) ? shift_rows_out : mix_columns_out;
    
    aes_add_round_key u_add_round_key (
        .state_in(pre_add_key),
        .round_key(next_round_key),   // Use the newly computed round key
        .state_out(add_round_key_out)
    );

    // KEY EXPANSION
    aes_key_expansion u_key_exp (
        .key_in(round_key_reg),
        .round_num(round_num),
        .key_out(next_round_key)
    );

    // MAIN AES CORE STATE MACHINE 
    always @(posedge clk) begin
        if (rst) begin
            // RESET LOGIC
            state         <= STATE_IDLE;
            round_num     <= 4'd0;
            state_reg     <= 128'd0;
            round_key_reg <= 128'd0;
            ciphertext    <= 128'd0;
            done          <= 1'b0;
            busy          <= 1'b0;
            
        end else begin
            // NORMAL AES OPERATION
            case (state)
                
                STATE_IDLE: begin
                    done <= 1'b0;
                    if (start) begin
                        // Load plaintext and key, perform initial AddRoundKey
                        state_reg     <= plaintext ^ key;  // Initial AddRoundKey
                        round_key_reg <= key;
                        round_num     <= 4'd1;
                        state         <= STATE_ROUND1;
                        busy          <= 1'b1;
                    end
                end
                
                STATE_ROUND1: begin
                    // After combinational logic settles, capture results
                    state_reg     <= add_round_key_out;
                    round_key_reg <= next_round_key;
                    round_num     <= 4'd2;
                    state         <= STATE_ROUND2;
                end
                
                STATE_ROUND2: begin
                    state_reg     <= add_round_key_out;
                    round_key_reg <= next_round_key;
                    round_num     <= 4'd3;
                    state         <= STATE_ROUND3;
                end
                
                STATE_ROUND3: begin
                    state_reg     <= add_round_key_out;
                    round_key_reg <= next_round_key;
                    round_num     <= 4'd4;
                    state         <= STATE_ROUND4;
                end
                
                STATE_ROUND4: begin
                    state_reg     <= add_round_key_out;
                    round_key_reg <= next_round_key;
                    round_num     <= 4'd5;
                    state         <= STATE_ROUND5;
                end
                
                STATE_ROUND5: begin
                    state_reg     <= add_round_key_out;
                    round_key_reg <= next_round_key;
                    round_num     <= 4'd6;
                    state         <= STATE_ROUND6;
                end
                
                STATE_ROUND6: begin
                    state_reg     <= add_round_key_out;
                    round_key_reg <= next_round_key;
                    round_num     <= 4'd7;
                    state         <= STATE_ROUND7;
                end
                
                STATE_ROUND7: begin
                    state_reg     <= add_round_key_out;
                    round_key_reg <= next_round_key;
                    round_num     <= 4'd8;
                    state         <= STATE_ROUND8;
                end
                
                STATE_ROUND8: begin
                    state_reg     <= add_round_key_out;
                    round_key_reg <= next_round_key;
                    round_num     <= 4'd9;
                    state         <= STATE_ROUND9;
                end
                
                STATE_ROUND9: begin
                    state_reg     <= add_round_key_out;
                    round_key_reg <= next_round_key;
                    round_num     <= 4'd10;
                    state         <= STATE_ROUND10;
                end
                
                STATE_ROUND10: begin
                    // Final round - no MixColumns
                    // pre_add_key mux selects shift_rows_out for this state
                    state_reg     <= add_round_key_out;
                    state         <= STATE_DONE;
                end
                
                STATE_DONE: begin
                    ciphertext <= state_reg;
                    done       <= 1'b1;
                    busy       <= 1'b0;
                    state      <= STATE_IDLE;
                end
                
                default: begin
                    // Safety: return to idle if in unknown state
                    state <= STATE_IDLE;
                end
                
            endcase
        end
    end

endmodule
