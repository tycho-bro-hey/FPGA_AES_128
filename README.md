# AES-128 Verilog Benchmark

A reference AES-128 encryption core written in Verilog, intended as a benchmark
and worked example for an LLM-agent-driven workflow that **formally verifies
cryptographic Verilog implementations against NIST specifications** using
[Cryptol](https://cryptol.net/), [SAW](https://saw.galois.com/), and
[Yosys](https://yosyshq.net/yosys/).

The design implements the full AES-128 cipher from FIPS 197 with an iterative
architecture (one round per clock cycle, 12-cycle latency) targeting the Arty
A7-100T (Xilinx Artix-7). It is intentionally small, modular, and heavily
commented so that each transformation can be lifted, abstracted, and proven
equivalent to the corresponding Cryptol specification of FIPS 197.

## Intended workflow

The repository is meant to be consumed by an agent pipeline that:

1. **Parses the Verilog** with Yosys, flattening modules and emitting a netlist
   (e.g. `write_btor` / `write_aiger` / `write_smt2`) suitable for symbolic
   reasoning.
2. **Writes / loads a Cryptol specification** of the same NIST primitive
   (AES-128 from FIPS 197).
3. **Drives SAW** to prove functional equivalence between the Yosys-produced
   model and the Cryptol reference, both at the level of individual
   transformations (SubBytes, ShiftRows, MixColumns, AddRoundKey, KeyExpansion)
   and at the top-level cipher.
4. **Reports** any divergence from the NIST specification.

The Verilog here is deliberately structured to make those steps tractable: each
FIPS 197 transformation lives in its own module with a pure combinational
interface, which maps cleanly onto a Cryptol function signature.

## Repository contents

| File | Purpose |
|------|---------|
| `aes_cipher.v` | Top-level AES-128 core. FSM that drives the initial AddRoundKey, 10 rounds, and final round (no MixColumns). |
| `aes_sbox.v` | Combinational S-box using a 256-entry ROM loaded from `sbox.hex` (FIPS 197 §5.1.1). |
| `aes_shift_rows.v` | ShiftRows transformation as pure wire rearrangement (FIPS 197 §5.1.2). |
| `aes_mix_columns.v` | MixColumns matrix multiplication over GF(2^8), built from `gf_mult_2` / `gf_mult_3` (FIPS 197 §5.1.3). |
| `aes_add_round_key.v` | AddRoundKey: 128-bit XOR of state and round key (FIPS 197 §5.1.4). |
| `aes_key_expansion.v` | On-the-fly AES-128 key schedule: RotWord, SubWord, Rcon, and the new-word chain (FIPS 197 §5.2). |
| `gf_mult_2.v` | GF(2^8) multiplication by `0x02` (`xtime`), with conditional reduction by `0x1B`. |
| `gf_mult_3.v` | GF(2^8) multiplication by `0x03`, implemented as `xtime(b) XOR b`. |
| `sbox.hex` | Hex memory image for the AES forward S-box, loaded via `$readmemh`. |
| `tb_aes_cipher.v` | Self-checking testbench using FIPS 197 Appendix B and Appendix C.1 test vectors, plus all-zero, all-one, and back-to-back encryptions. |

## Module hierarchy

```
aes_cipher
├── aes_sbox          (×16, SubBytes)
├── aes_shift_rows
├── aes_mix_columns
│   ├── gf_mult_2     (×16)
│   └── gf_mult_3     (×16)
├── aes_add_round_key
└── aes_key_expansion
    └── aes_sbox      (×4, SubWord)
```

## Interface

`aes_cipher` exposes a simple synchronous interface:

| Signal | Dir | Width | Notes |
|--------|-----|-------|-------|
| `clk` | in  | 1   | System clock |
| `rst` | in  | 1   | Synchronous, active-high reset |
| `start` | in | 1  | Pulse high to begin encryption |
| `plaintext` | in | 128 | Block to encrypt |
| `key` | in | 128 | Cipher key |
| `busy` | out | 1 | High while encryption is in progress |
| `done` | out | 1 | High for one cycle when `ciphertext` is valid |
| `ciphertext` | out | 128 | Result block |

Latency is 12 clock cycles from `start` to `done`.

## Running the testbench

Any standard Verilog simulator works. With Icarus Verilog:

```sh
iverilog -o aes_sim tb_aes_cipher.v aes_cipher.v aes_sbox.v \
    aes_shift_rows.v aes_mix_columns.v aes_add_round_key.v \
    aes_key_expansion.v gf_mult_2.v gf_mult_3.v
vvp aes_sim
```

The testbench loads `sbox.hex` at elaboration time, so run the simulator from
the repository root (or copy `sbox.hex` into the simulation working directory).

## References

- NIST FIPS 197, *Advanced Encryption Standard (AES)* — <https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.197.pdf>
- Cryptol — <https://cryptol.net/>
- SAW (Software Analysis Workbench) — <https://saw.galois.com/>
- Yosys — <https://yosyshq.net/yosys/>
