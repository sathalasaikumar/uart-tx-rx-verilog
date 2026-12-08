// UART receiver: 8N1, LSB first. Samples every bit in the middle of its period.
// rx_done pulses for 1 clock when a byte with a valid stop bit has been received.
module uart_rx #(
    parameter CLKS_PER_BIT = 434
) (
    input  wire       clk,
    input  wire       rst,        // asynchronous, active high
    input  wire       rx,
    output reg  [7:0] rx_data,
    output reg        rx_done
);

    localparam IDLE  = 2'd0,
               START = 2'd1,
               DATA  = 2'd2,
               STOP  = 2'd3;

    reg [1:0]  state;
    reg [15:0] clk_count;
    reg [2:0]  bit_index;
    reg [7:0]  rx_shift_reg;

    // Two-flop synchroniser for the asynchronous rx input
    reg rx_meta, rx_sync;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rx_meta <= 1'b1;
            rx_sync <= 1'b1;
        end else begin
            rx_meta <= rx;
            rx_sync <= rx_meta;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state        <= IDLE;
            clk_count    <= 16'd0;
            bit_index    <= 3'd0;
            rx_shift_reg <= 8'd0;
            rx_data      <= 8'd0;
            rx_done      <= 1'b0;
        end else begin
            rx_done <= 1'b0;
            case (state)
                IDLE: begin
                    clk_count <= 16'd0;
                    bit_index <= 3'd0;
                    if (!rx_sync) state <= START;            // falling edge: start bit
                end

                START: begin                                  // wait to the middle of the start bit
                    if (clk_count == (CLKS_PER_BIT / 2) - 1) begin
                        clk_count <= 16'd0;
                        state     <= rx_sync ? IDLE : DATA;   // glitch -> back to idle
                    end else
                        clk_count <= clk_count + 16'd1;
                end

                DATA: begin                                   // sample each data bit mid-period
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count               <= 16'd0;
                        rx_shift_reg[bit_index] <= rx_sync;
                        if (bit_index == 3'd7) begin
                            bit_index <= 3'd0;
                            state     <= STOP;
                        end else
                            bit_index <= bit_index + 3'd1;
                    end else
                        clk_count <= clk_count + 16'd1;
                end

                STOP: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 16'd0;
                        rx_data   <= rx_shift_reg;
                        rx_done   <= rx_sync;                 // only valid if stop bit is 1
                        state     <= IDLE;
                    end else
                        clk_count <= clk_count + 16'd1;
                end
            endcase
        end
    end

endmodule
