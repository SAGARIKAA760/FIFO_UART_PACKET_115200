`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.12.2026 19:00:35
// Design Name: 
// Module Name: fifo_uart_controller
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



module fifo_uart_controller (
    input  logic       clk,
    input  logic       reset,

    input  logic [7:0] fifo_dout,
    input  logic       fifo_empty,
    output logic       fifo_rd_en,

    output logic       tx_start,
    output logic [7:0] tx_data,
    input  logic       tx_busy,
    input  logic       tx_done
);

    typedef enum logic [3:0] {
        IDLE,
        READ_FIFO,
        LATCH_DATA,
        WAIT_START,
        SEND_START,
        WAIT_START_DONE,
        WAIT_CHANNEL,
        SEND_CHANNEL,
        WAIT_CHANNEL_DONE
    } state_t;

    state_t state;

    logic [7:0] channel_reg;

    always_comb begin

        fifo_rd_en = 1'b0;
        tx_start   = 1'b0;
        tx_data    = 8'h00;

        case (state)

            READ_FIFO: begin
                fifo_rd_en = 1'b1;
            end

            SEND_START: begin
                tx_start = 1'b1;
                tx_data  = 8'hAA;
            end

            SEND_CHANNEL: begin
                tx_start = 1'b1;
                tx_data  = channel_reg;
            end

            default: begin
                fifo_rd_en = 1'b0;
                tx_start   = 1'b0;
                tx_data    = 8'h00;
            end

        endcase
    end

    always_ff @(posedge clk) begin

        if (reset) begin
            state       <= IDLE;
            channel_reg <= 8'h00;
        end

        else begin

            case (state)

                IDLE: begin
                    if (!fifo_empty)
                        state <= READ_FIFO;
                end

                READ_FIFO: begin
                    state <= LATCH_DATA;
                end

                LATCH_DATA: begin
                    channel_reg <= fifo_dout;
                    state <= WAIT_START;
                end

                WAIT_START: begin
                    if (!tx_busy)
                        state <= SEND_START;
                end

                SEND_START: begin
                    state <= WAIT_START_DONE;
                end

                WAIT_START_DONE: begin
                    if (tx_done)
                        state <= WAIT_CHANNEL;
                end

                WAIT_CHANNEL: begin
                    if (!tx_busy)
                        state <= SEND_CHANNEL;
                end

                SEND_CHANNEL: begin
                    state <= WAIT_CHANNEL_DONE;
                end

                WAIT_CHANNEL_DONE: begin
                    if (tx_done)
                        state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                end

            endcase
        end
    end

endmodule

