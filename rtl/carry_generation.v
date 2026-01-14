`timescale 1ns / 1ps

module carry_generation #(
    parameter n = 4
) (
    input  [n-1:0] S,
    input  [n-2:0] C,
    output         p_group_n_minus_2,
    output         g_group_n_minus_2,
    output         p_initial_n_minus_1
);
    localparam integer SUB_TREE_WIDTH = n - 1;

    wire [n-1:0] p_initial;
    wire [n-1:0] g_initial;
    wire [n-1:0] internal_c = {C, 1'b0};

    genvar i;
    generate
        for (i = 0; i < n; i = i + 1) begin : initial_pg_gen
            initial_block pg_inst (
                .a(S[i]),
                .b(internal_c[i]),
                .p(p_initial[i]),
                .g(g_initial[i])
            );
        end
    endgenerate

    prefix_tree #(
        .WIDTH(SUB_TREE_WIDTH)
    ) sub_tree_inst (
        .p_in(p_initial[SUB_TREE_WIDTH-1:0]),
        .g_in(g_initial[SUB_TREE_WIDTH-1:0]),
        .p_group(p_group_n_minus_2),
        .g_group(g_group_n_minus_2)
    );

    assign p_initial_n_minus_1 = p_initial[n-1];
endmodule
