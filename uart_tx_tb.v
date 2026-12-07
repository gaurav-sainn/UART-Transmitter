`timescale 1ns/1ps

module uart_tx_tb;

    reg clk;
    reg rst_n;

    reg [7:0] tx_data;
    reg tx_start;

    wire tx;
    wire tx_busy;

    uart_tx
    #(
        .CLK_FREQ (50000000),
        .BAUD_RATE(9600)
    )
    dut
    (
        .clk(clk),
        .rst_n(rst_n),
        .tx_data(tx_data),
        .tx_start(tx_start),
        .tx(tx),
        .tx_busy(tx_busy)
    );

    //----------------------------------
    // Clock
    //----------------------------------
    initial
    begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    //----------------------------------
    // Stimulus
    //----------------------------------
    initial
    begin

        rst_n = 0;
        tx_start = 0;
        tx_data = 8'h00;

        #50;
        rst_n = 1;

        //----------------------------------
        // Send A5
        //----------------------------------
        #20;

        tx_data = 8'hA5;

        tx_start = 1;
        #10;
        tx_start = 0;

        wait(tx_busy == 0);

        //----------------------------------
        // Send 3C
        //----------------------------------
        #100;

        tx_data = 8'h3C;

        tx_start = 1;
        #10;
        tx_start = 0;

        wait(tx_busy == 0);

        #200;

        $stop;

    end

endmodule