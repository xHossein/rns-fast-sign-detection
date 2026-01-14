`timescale 1ns / 1ps

module csa_mod2n #(
    parameter n = 4
) (
    input  [n-1:0] a,
    input  [n-1:0] b,
    input  [n-1:0] c,
    output [n-1:0] sum,
    output [n-2:0] carry
);
    wire [n-1:0] carry_internal;

    genvar i;
    generate
        for (i = 0; i < n; i = i + 1) begin : fa_instance_loop
            full_adder fa_inst (
                .a(a[i]),
                .b(b[i]),
                .cin(c[i]),
                .sum(sum[i]),
                .cout(carry_internal[i])
            );
        end
    endgenerate

    assign carry = carry_internal[n-2:0];
endmodule
