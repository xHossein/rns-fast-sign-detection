`timescale 1ns / 1ps

module prefix_tree #(
    parameter WIDTH = 4
) (
    input  [WIDTH-1:0] p_in,
    input  [WIDTH-1:0] g_in,
    output             p_group,
    output             g_group
);
    localparam integer LEVELS = (WIDTH > 1) ? $clog2(WIDTH) : 0;

    wire [WIDTH-1:0] p_level [0:LEVELS];
    wire [WIDTH-1:0] g_level [0:LEVELS];

    assign p_level[0] = p_in;
    assign g_level[0] = g_in;

    genvar level, j;
    generate
        if (LEVELS > 0) begin : gen_tree
            for (level = 0; level < LEVELS; level = level + 1) begin : reduction_levels
                localparam integer ITEMS_IN  = (WIDTH + (1 << level) - 1) >> level;
                localparam integer ITEMS_OUT = (ITEMS_IN + 1) >> 1;

                for (j = 0; j < ITEMS_OUT; j = j + 1) begin : nodes_in_level
                    if (2*j + 1 < ITEMS_IN) begin : merge
                        prefix_block pb_inst (
                            .p_in_L(p_level[level][2*j + 1]),
                            .g_in_L(g_level[level][2*j + 1]),
                            .p_in_R(p_level[level][2*j]),
                            .g_in_R(g_level[level][2*j]),
                            .p_out(p_level[level + 1][j]),
                            .g_out(g_level[level + 1][j])
                        );
                    end else begin : bypass
                        assign p_level[level + 1][j] = p_level[level][2*j];
                        assign g_level[level + 1][j] = g_level[level][2*j];
                    end
                end
            end
        end
    endgenerate

    assign p_group = p_level[LEVELS][0];
    assign g_group = g_level[LEVELS][0];
endmodule
