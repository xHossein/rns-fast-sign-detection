`timescale 1ns / 1ps

// Top-level Fast Sign Detection module for the RNS moduli set:
//   {m1, m2, m3} = {2^(n+1) - 1, 2^n - 1, 2^n}, for n >= 2.
//
// Output sign_bit:
//   0 -> X in [0, M/2)   (non-negative)
//   1 -> X in [M/2, M)   (negative, representing X - M in [-M/2, 0))
module sign_detection_top #(
    parameter n = 4
) (
    input  [n:0]   x1,       // residue mod (2^(n+1) - 1)
    input  [n-1:0] x2,       // residue mod (2^n - 1)
    input  [n-1:0] x3,       // residue mod 2^n
    output         sign_bit
);
    wire [n-1:0] csa_in_a;
    wire [n-1:0] S_from_csa;
    wire [n-2:0] C_from_csa;

    wire p_group_n_minus_2_out;
    wire g_group_n_minus_2_out;
    wire p_initial_n_minus_1_out;

    wire [n-1:0] x1_prime = x1[n-1:0];
    wire         x1_n     = x1[n];
    wire         p_comp_final;
    wire         g_comp_final;
    wire         W;

    assign csa_in_a = ~{x1[n-2:0], x1_n};

    csa_mod2n #(
        .n(n)
    ) csa_inst (
        .a(csa_in_a),
        .b(x2),
        .c(x3),
        .sum(S_from_csa),
        .carry(C_from_csa)
    );

    carry_generation #(
        .n(n)
    ) carry_gen_inst (
        .S(S_from_csa),
        .C(C_from_csa),
        .p_group_n_minus_2(p_group_n_minus_2_out),
        .g_group_n_minus_2(g_group_n_minus_2_out),
        .p_initial_n_minus_1(p_initial_n_minus_1_out)
    );

    comparator_unit #(
        .n(n)
    ) comp_inst (
        .x2(x2),
        .x1_prime(x1_prime),
        .p_final_group(p_comp_final),
        .g_final_group(g_comp_final)
    );

    assign W = g_comp_final | (p_comp_final & ~x1_n);

    post_processing post_proc_inst (
        .p_group_n_minus_2(p_group_n_minus_2_out),
        .g_group_n_minus_2(g_group_n_minus_2_out),
        .p_initial_n_minus_1(p_initial_n_minus_1_out),
        .w(W),
        .sign_bit(sign_bit)
    );
endmodule
