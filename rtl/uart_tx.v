// UART transmitter: 8 data bits, no parity, 1 stop bit (8N1), LSB first.
// CLKS_PER_BIT = clock frequency / baud rate
//   e.g. 50 MHz / 115200 = 434 | 50 MHz / 9600 = 5208
module uart_tx #(
    parameter CLKS_PER_BIT = 434
) (
    input  wire       clk,
    input  wire       rst,        // asynchronous, active high
    input  wire       tx_start,   // pulse high for 1 clock to send tx_data
    input  wire [7:0] tx_data,
    output reg        tx,         // serial line, idles high
    output reg        tx_busy
);

    reg [15:0] clk_count;
    reg [3:0]  bit_index;         // 0 = start, 1..8 = data, 9 = stop
    reg [9:0]  tx_shift_reg;      // {stop, data[7:0], start}

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            tx           <= 1'b1;
            tx_busy      <= 1'b0;
            clk_count    <= 16'd0;
            bit_index    <= 4'd0;
            tx_shift_reg <= 10'h3FF;
        end else if (!tx_busy) begin
            if (tx_start) begin
                tx_shift_reg <= {1'b1, tx_data, 1'b0};
                tx_busy      <= 1'b1;
                clk_count    <= 16'd0;
                bit_index    <= 4'd0;
                tx           <= 1'b0;               // start bit
            end
        end else begin
            if (clk_count < CLKS_PER_BIT - 1) begin
                clk_count <= clk_count + 16'd1;
            end else begin
                clk_count <= 16'd0;
                if (bit_index < 4'd9) begin
                    bit_index <= bit_index + 4'd1;
                    tx        <= tx_shift_reg[bit_index + 1];  // next bit
                end else begin
                    tx_busy <= 1'b0;                // stop bit finished
                    tx      <= 1'b1;
                end
            end
        end
    end

endmodule
