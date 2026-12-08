`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.12.2026 18:54:14
// Design Name: 
// Module Name: uart_tx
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


module uart_tx (
    input  logic       clk,
    input  logic       reset,

    input  logic       baud_tick,
    input  logic       tx_start,
    input  logic [7:0] tx_data,

    output logic       tx,
    output logic       tx_busy,
    output logic       tx_done
);

    typedef enum logic [1:0] {
        IDLE,
        START,
        DATA,
        STOP
    } state_t;

    state_t state;

    logic [7:0] shift_reg;
    logic [2:0] bit_count;

    always_ff @(posedge clk) begin

        if (reset) begin
            state     <= IDLE;
            shift_reg <= 8'b0;
            bit_count <= 3'b0;

            tx        <= 1'b1;
            tx_busy   <= 1'b0;
            tx_done   <= 1'b0;
        end

        else begin

            tx_done <= 1'b0;

            case (state)

                IDLE: begin
                    tx      <= 1'b1;
                    tx_busy <= 1'b0;

                    if (tx_start) begin
                        shift_reg <= tx_data;
                        bit_count <= 3'b0;

                        tx_busy <= 1'b1;
                        state   <= START;
                    end
                end

                START: begin
                    if (baud_tick) begin
                        tx    <= 1'b0;
                        state <= DATA;
                    end
                end

                DATA: begin
                    if (baud_tick) begin

                        tx <= shift_reg[0];

                        shift_reg <= {
                            1'b0,
                            shift_reg[7:1]
                        };

                        if (bit_count == 3'd7) begin
                            state <= STOP;
                        end
                        else begin
                            bit_count <= bit_count + 1'b1;
                        end

                    end
                end

                STOP: begin
                    if (baud_tick) begin
                        tx      <= 1'b1;
                        tx_done <= 1'b1;
                        tx_busy <= 1'b0;

                        state <= IDLE;
                    end
                end

                default: begin
                    state <= IDLE;
                    tx    <= 1'b1;
                end

            endcase
        end
    end

endmodule

