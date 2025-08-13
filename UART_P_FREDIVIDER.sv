module FREDIVIDER#(
parameter CLK_FREQ,
parameter BIT_RATE,
parameter SAMPLE_RATE
)(
input logic clk,
input logic reset,
output logic baud_tick,
output logic baud_sample);

localparam baud_tick_N=CLK_FREQ/BIT_RATE;
localparam baud_sample_N=CLK_FREQ/(BIT_RATE*SAMPLE_RATE);

logic [20:0]baud_tick_counter;
logic [20:0]baud_sample_counter;

always_ff @(posedge clk or posedge reset)
begin

if(reset)
begin
baud_tick_counter<=0;
baud_tick<=0;
end

else
begin

if(baud_tick_counter==baud_tick_N-1)
begin
baud_tick<=1;
baud_tick_counter<=0;
end

else
begin
baud_tick=0;
baud_tick_counter<=baud_tick_counter+1;
end

end

end

always_ff @(posedge clk or posedge reset)
begin

if(reset)
begin
baud_sample_counter<=0;
baud_sample<=0;
end

else
begin

if(baud_sample_counter==baud_sample_N-1)
begin
baud_sample<=1;
baud_sample_counter<=0;
end

else
begin
baud_sample<=0;
baud_sample_counter<=baud_sample_counter+1;
end

end

end

endmodule
