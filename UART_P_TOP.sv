module UART_P_TOP#(
parameter CLK_FREQ,
parameter BIT_RATE,
parameter DATA_BITS,
parameter STOP_BITS,
parameter SAMPLE_RATE,
parameter PARITY_TYPE
)(
input logic clk,
output logic baud_tick,
output logic baud_sample,
input logic reset,

input logic tx_start,
input logic [DATA_BITS-1:0]tx_data,
output logic tx_busy,
output logic tx_done,
output logic tx,

input logic rx,
output logic rx_ready,
output logic rx_error,
output logic [DATA_BITS-1:0]rx_data);

FREDIVIDER #(
.CLK_FREQ(CLK_FREQ),
.BIT_RATE(BIT_RATE),
.SAMPLE_RATE(SAMPLE_RATE)
)instance0
(.clk(clk), .reset(reset), .baud_tick(baud_tick), .baud_sample(baud_sample));

SENDER #(
.DATA_BITS(DATA_BITS),
.STOP_BITS(STOP_BITS),
.PARITY_TYPE(PARITY_TYPE)
)instance1
(.clk(clk), .baud_tick(baud_tick), .reset(reset), .tx_start(tx_start), .tx_data(tx_data), .tx_done(tx_done), .tx_busy(tx_busy), .tx(tx));

RECEIVER #(
.DATA_BITS(DATA_BITS),
.STOP_BITS(STOP_BITS),
.PARITY_TYPE(PARITY_TYPE),
.SAMPLE_RATE(SAMPLE_RATE)
)instance2
(.clk(clk), .baud_tick(baud_tick), .baud_sample(baud_sample), .reset(reset), .rx(rx), .rx_ready(rx_ready), .rx_error(rx_error), .rx_data(rx_data));

endmodule

