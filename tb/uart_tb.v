`timescale 1ns/1ps
// Loopback testbench: uart_tx -> uart_rx, several bytes, self-checking.
module uart_tb;
    parameter CPB = 434;                 // clocks per bit (50 MHz / 115200)

    reg        clk = 0, rst = 1, tx_start = 0;
    reg  [7:0] tx_data = 8'h00;
    wire       tx, tx_busy, rx_done;
    wire [7:0] rx_data;
    integer    errors = 0;

    uart_tx #(.CLKS_PER_BIT(CPB)) tx_unit (
        .clk(clk), .rst(rst), .tx_start(tx_start), .tx_data(tx_data),
        .tx(tx), .tx_busy(tx_busy));

    uart_rx #(.CLKS_PER_BIT(CPB)) rx_unit (
        .clk(clk), .rst(rst), .rx(tx), .rx_data(rx_data), .rx_done(rx_done));  // loopback

    always #10 clk = ~clk;               // 50 MHz

    task send_and_check(input [7:0] data);
        begin
            @(negedge clk); tx_data = data; tx_start = 1'b1;
            @(negedge clk); tx_start = 1'b0;
            @(posedge rx_done);
            if (rx_data === data)
                $display("PASS: sent %h received %h", data, rx_data);
            else begin
                errors = errors + 1;
                $display("FAIL: sent %h received %h", data, rx_data);
            end
            wait (!tx_busy);
            repeat (4) @(posedge clk);
        end
    endtask

    initial begin                        // watchdog
        #20_000_000;
        $display("TIMEOUT - no byte received");
        $finish;
    end

    initial begin
        $dumpfile("uart.vcd");
        $dumpvars(0, uart_tb);
        #100 rst = 0;
        #100;
        send_and_check(8'hA5);
        send_and_check(8'h3C);
        send_and_check(8'h00);
        send_and_check(8'hFF);
        send_and_check(8'h55);
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
