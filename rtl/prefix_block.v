`timescale 1ns / 1ps

module prefix_block (
    input  p_in_L,
    input  g_in_L,
    input  p_in_R,
    input  g_in_R,
    output p_out,
    output g_out
);
    assign p_out = p_in_L & p_in_R;
    assign g_out = g_in_L | (p_in_L & g_in_R);
endmodule
