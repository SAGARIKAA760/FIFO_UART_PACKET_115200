`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.12.2026 19:01:38
// Design Name: 
// Module Name: fifo_uart_packet_top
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



module fifo_uart_packet_top (

    input  logic       clk,
    input  logic       reset,

    input  logic       channel_valid,
    input  logic [7:0] channel_id,

    output logic       uart_tx,

    output logic       fifo_full,
    output logic       fifo_empty
);

    // FIFO signals
    logic [7:0] fifo_dout;
    logic [4:0] fifo_count;
    logic fifo_wr_en;
    logic fifo_rd_en;

    // Baud generator signal
    logic baud_tick;

    // UART signals
    logic tx_start;
    logic [7:0] tx_data;
    logic tx_busy;
    logic tx_done;

    // FIFO write enable
    assign fifo_wr_en = channel_valid;

    // FIFO instance
    event_fifo fifo_inst (
        .clk(clk),
        .reset(reset),

        .wr_en(fifo_wr_en),
        .din(channel_id),

        .rd_en(fifo_rd_en),
        .dout(fifo_dout),

        .full(fifo_full),
        .empty(fifo_empty),
        .count(fifo_count)
    );

    // Baud generator instance
    baud_generator #(
        .CLK_FREQ(100_000_000),
        .BAUD_RATE(115_200)
    ) baud_inst (
        .clk(clk),
        .reset(reset),
        .baud_tick(baud_tick)
    );

    // FIFO UART controller instance
    fifo_uart_controller controller_inst (
        .clk(clk),
        .reset(reset),

        .fifo_dout(fifo_dout),
        .fifo_empty(fifo_empty),
        .fifo_rd_en(fifo_rd_en),

        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    // UART transmitter instance
    uart_tx uart_inst (
        .clk(clk),
        .reset(reset),

        .baud_tick(baud_tick),
        .tx_start(tx_start),
        .tx_data(tx_data),

        .tx(uart_tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

endmodule

