`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.12.2026 19:04:22
// Design Name: 
// Module Name: tb_fifo_uart_packet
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



`timescale 1ns / 1ps

module tb_fifo_uart_packet;

    logic clk;
    logic reset;

    logic channel_valid;
    logic [7:0] channel_id;

    logic uart_tx;
    logic fifo_full;
    logic fifo_empty;

    logic [7:0] received_byte;

    localparam integer BIT_PERIOD = 8680;
    localparam integer HALF_BIT   = 4340;

    // DUT
    fifo_uart_packet_top dut (
        .clk(clk),
        .reset(reset),
        .channel_valid(channel_valid),
        .channel_id(channel_id),
        .uart_tx(uart_tx),
        .fifo_full(fifo_full),
        .fifo_empty(fifo_empty)
    );

    // 100 MHz clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // UART receiver task
    task automatic receive_byte(output logic [7:0] data);
        integer i;
        begin
            @(negedge uart_tx);

            // Check start bit
            #HALF_BIT;

            if (uart_tx !== 1'b0)
                $fatal(1, "Invalid start bit");

            // Receive 8 data bits, LSB first
            for (i = 0; i < 8; i = i + 1) begin
                #BIT_PERIOD;
                data[i] = uart_tx;
            end

            // Check stop bit
            #BIT_PERIOD;

            if (uart_tx !== 1'b1)
                $fatal(1, "Invalid stop bit");

            $display("Received byte = %h", data);
        end
    endtask

    // Test sequence
    initial begin

        reset        = 1;
        channel_valid = 0;
        channel_id    = 8'h25;

        repeat (10) @(posedge clk);
        reset = 0;

        // Write Channel ID into FIFO
        @(negedge clk);
        channel_valid = 1;

        @(negedge clk);
        channel_valid = 0;

        // Receive start byte
        receive_byte(received_byte);

        if (received_byte !== 8'hAA)
            $fatal(1, "ERROR: Start byte mismatch");

        // Receive Channel ID
        receive_byte(received_byte);

        if (received_byte !== 8'h25)
            $fatal(1, "ERROR: Channel ID mismatch");

        $display("--------------------------------");
        $display("PASS: Packet transmitted correctly");
        $display("Packet = AA 25");
        $display("--------------------------------");

        #1000;
        $finish;
    end

    // Simulation timeout
    initial begin
        #500000;
        $fatal(1, "ERROR: Simulation timeout");
    end

endmodule

