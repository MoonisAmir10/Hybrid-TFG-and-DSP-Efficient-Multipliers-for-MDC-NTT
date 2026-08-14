# Hybrid-TFG-and-DSP-Efficient-Multipliers-for-MDC-NTT

Twiddle factor generator (TFG) for radix-2 MDC NTT/INTT architectures.
DSP-efficient multipliers using non-standard tiling.

Guide:
1. Download the Proteus-NTT vivado project.
2. Replace the MDC.v file with the one from this repo.
3. Run new_tf_gen_flex.py to generate the TFG verilog. Configure the parameters (LOGN, LOGQ, STORED_STAGES, psi, psi_inv) to match that in top module of vivado projecct.
4. Copy generated verilog and replace the tf memories verilog with this one.
5. Replace mult verilog with the provived non-standard multiplier.
6. Now you can simulate and synthesize.
