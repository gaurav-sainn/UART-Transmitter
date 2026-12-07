`timescale 1ns/1ps

module uart_tx
#(
    parameter CLK_FREQ = 50000000,
    parameter BAUD_RATE = 9600
)
(
    input  wire       clk,
    input  wire       rst_n,

    input  wire [7:0] tx_data,
    input  wire       tx_start,

    output reg        tx,
    output reg        tx_busy
);

    localparam BAUD_COUNT = CLK_FREQ / BAUD_RATE;

    reg [12:0] baud_counter;
    reg [3:0]  bit_index;
    reg [7:0]  data_reg;

    reg [1:0] state;

    localparam IDLE  = 2'd0;
    localparam START = 2'd1;
    localparam DATA  = 2'd2;
    localparam STOP  = 2'd3;

    always @(posedge clk or negedge rst_n)
    begin
        if(!rst_n)
        begin
            tx           <= 1'b1;
            tx_busy      <= 1'b0;
            baud_counter <= 0;
            bit_index    <= 0;
            data_reg     <= 0;
            state        <= IDLE;
        end
        else
        begin

            case(state)

            //---------------------------------
            // IDLE
            //---------------------------------
            IDLE:
            begin
                tx <= 1'b1;
                tx_busy <= 1'b0;

                if(tx_start)
                begin
                    data_reg <= tx_data;
                    tx_busy  <= 1'b1;

                    baud_counter <= 0;
                    state <= START;
                end
            end

            //---------------------------------
            // START BIT
            //---------------------------------
            START:
            begin
                tx <= 1'b0;

                if(baud_counter == BAUD_COUNT-1)
                begin
                    baud_counter <= 0;
                    bit_index <= 0;
                    state <= DATA;
                end
                else
                    baud_counter <= baud_counter + 1;
            end

            //---------------------------------
            // DATA BITS
            //---------------------------------
            DATA:
            begin
                tx <= data_reg[bit_index];

                if(baud_counter == BAUD_COUNT-1)
                begin
                    baud_counter <= 0;

                    if(bit_index == 7)
                        state <= STOP;
                    else
                        bit_index <= bit_index + 1;
                end
                else
                    baud_counter <= baud_counter + 1;
            end

            //---------------------------------
            // STOP BIT
            //---------------------------------
            STOP:
            begin
                tx <= 1'b1;

                if(baud_counter == BAUD_COUNT-1)
                begin
                    baud_counter <= 0;
                    state <= IDLE;
                end
                else
                    baud_counter <= baud_counter + 1;
            end

            default:
                state <= IDLE;

            endcase

        end
    end

endmodule