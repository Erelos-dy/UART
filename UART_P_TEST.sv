`timescale 1ns / 1ps

module tb_UART;

  // Parameters
parameter CLK_FREQ = 50000000;         // 50 MHz
parameter BIT_RATE = 115200;           // 115200 bps
parameter TIME = 1000000000 / CLK_FREQ; // in ns
parameter DATA_BITS=8;
parameter STOP_BITS=1;
parameter SAMPLE_RATE=16;
parameter PARITY_TYPE="ODD";

  // DUT Inputs
logic clk;
logic reset;
logic [7:0] tx_data;
logic tx_start;
logic rx;

  // DUT Outputs
logic tx_busy;
logic tx_done;
logic tx;
logic [7:0] rx_data;
logic rx_ready;
logic rx_error;
logic baud_tick;
logic baud_sample;

  // Instantiate DUT
UART_P_TOP #(
.CLK_FREQ(CLK_FREQ),
.BIT_RATE(BIT_RATE),
.DATA_BITS(DATA_BITS),
.STOP_BITS(STOP_BITS),
.SAMPLE_RATE(SAMPLE_RATE),
.PARITY_TYPE(PARITY_TYPE)
)uut(
.clk(clk),
.reset(reset),
.tx_data(tx_data),
.tx_start(tx_start),
.tx_busy(tx_busy),
.tx_done(tx_done),
.tx(tx),
.rx(rx),
.rx_data(rx_data),
.rx_ready(rx_ready),
.rx_error(rx_error),
.baud_tick(baud_tick),
.baud_sample(baud_sample));

assign rx=tx;

  // Clock generation

initial 
begin
clk=0;
forever #(TIME/2) clk = ~clk;
end

task send_byte(input logic [DATA_BITS-1:0]data);
begin
@(negedge tx_busy);
tx_start=1;
tx_data=data;
#TIME
#TIME
tx_start=0;
end
endtask


initial 
begin
reset=1;
tx_start=0;
#TIME
reset=0;
tx_data=8'ha5;
tx_start=1;
#TIME
tx_start=0;
send_byte(8'h77);
send_byte(8'h11);
send_byte(8'h57);
send_byte(8'h33);
send_byte(8'ha2);
send_byte(8'h99);
@(negedge tx_busy);
$stop;
end


endmodule

