`timescale 1ns / 1ps

module initial_block (
    input  a,
    input  b,
    output p,
    output g
);
    assign p = a ^ b;
    assign g = a & b;
endmodule
