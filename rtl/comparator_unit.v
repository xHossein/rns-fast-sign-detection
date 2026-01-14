`timescale 1ns / 1ps

module comparator_unit #(
    parameter n = 4
) (
    input  [n-1:0] x2,
    input  [n-1:0] x1_prime,
    output         p_final_group,
    output         g_final_group
);
    wire [n-1:0] p_initial;
    wire [n-1:0] g_initial;
    wire [n-1:0] x1_prime_inv = ~x1_prime;

    genvar i;
    generate
        for (i = 0; i < n; i = i + 1) begin : initial_pg_gen
            initial_block pg_inst (
                .a(x2[i]),
                .b(x1_prime_inv[i]),
                .p(p_initial[i]),
                .g(g_initial[i])
            );
        end
    endgenerate

    prefix_tree #(
        .WIDTH(n)
    ) comp_tree_inst (
        .p_in(p_initial),
        .g_in(g_initial),
        .p_group(p_final_group),
        .g_group(g_final_group)
    );
endmodule
