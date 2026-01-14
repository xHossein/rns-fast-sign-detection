`timescale 1ns / 1ps

module post_processing (
    input  p_group_n_minus_2,
    input  g_group_n_minus_2,
    input  p_initial_n_minus_1,
    input  w,
    output sign_bit
);
    wire carry_into_msb;

    assign carry_into_msb = g_group_n_minus_2 | (p_group_n_minus_2 & w);
    assign sign_bit       = carry_into_msb ^ p_initial_n_minus_1;
endmodule
