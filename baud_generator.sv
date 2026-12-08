`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.12.2026 18:53:07
// Design Name: 
// Module Name: baud_generator
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////



module baud_generator #(
    parameter CLK_FREQ = 100_000_000,
    parameter BAUD_RATE = 115_200
)(
    input  logic clk,
    input  logic reset,
    output logic baud_tick
);

    localparam integer DIVISOR =
        (CLK_FREQ + BAUD_RATE/2) / BAUD_RATE;

    localparam integer COUNT_WIDTH = $clog2(DIVISOR);

    logic [COUNT_WIDTH-1:0] count;

    always_ff @(posedge clk) begin
        if (reset) begin
            count     <= 0;
            baud_tick <= 0;
        end
        else begin
            if (count == DIVISOR - 1) begin
                count     <= 0;
                baud_tick <= 1;
            end
            else begin
                count     <= count + 1'b1;
                baud_tick <= 0;
            end
        end
    end

endmodule

