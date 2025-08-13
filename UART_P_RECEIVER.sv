module RECEIVER#(
parameter SAMPLE_RATE,
parameter PARITY_TYPE,
parameter DATA_BITS,
parameter STOP_BITS
)(
input logic clk,
input logic baud_tick,
input logic baud_sample,
input logic reset,
input logic rx,
output logic rx_ready,
output logic rx_error,
output logic [DATA_BITS-1:0]rx_data);

localparam SAMPLE_POS=SAMPLE_RATE/2;

logic [2:0]state;
parameter IDLE=0,START=1,DATA=2,PARITY=3,STOP=4;

logic [1:0]rx_sync;

logic rx_falling;
assign rx_falling=(rx_sync==2'b10);

logic [3:0]sample_counter;
logic [3:0]data_counter;
logic [1:0]stop_counter;

logic [DATA_BITS-1:0]data_shift;

always_ff @(posedge clk or posedge reset)
begin

if(reset)
begin
rx_sync<=2'b11;
end

else
begin
rx_sync<={rx_sync[0],rx};
end

end

always_ff @(posedge clk or posedge reset)
begin

if(reset)
begin

data_shift<=0;
rx_data<=0;
rx_ready<=0;
rx_error<=0;
sample_counter<=0;
data_counter<=0;
stop_counter<=0;
state<=IDLE;

end

else
begin


case(state)

IDLE:
begin

sample_counter<=0;
data_counter<=0;
stop_counter<=0;
data_shift<=0;
rx_ready<=0;
rx_error<=0;

if(rx_falling)
begin
state<=START;
end

else
begin
state<=IDLE;
end

end

START:
begin

if(baud_sample)
begin

sample_counter<=sample_counter+1;

if(sample_counter==SAMPLE_POS)
begin

if(rx_sync[0]==0)
begin
state<=DATA;
end

else
begin
state<=IDLE;
end

end

else
begin
state<=START;
end

end

else
begin
state<=START;
end

end

DATA:
begin

if(baud_sample)
begin

sample_counter<=sample_counter+1;

if(sample_counter==SAMPLE_POS)
begin

if(data_counter==DATA_BITS-1)
begin
state<=(PARITY_TYPE=="NONE")?STOP:PARITY;
data_shift<={rx_sync[0],data_shift[DATA_BITS-1:1]};
end

else
begin
data_shift<={rx_sync[0],data_shift[DATA_BITS-1:1]};
data_counter<=data_counter+1;
state<=DATA;
end

end

else
begin
state<=DATA;
end

end

else
begin
state<=DATA;
end

end

PARITY:
begin

if(baud_sample)
begin

sample_counter<=sample_counter+1;

if(sample_counter==SAMPLE_POS)
begin

case(PARITY_TYPE)

"ODD":
begin

if(^data_shift^rx_sync[0]==1)
begin
state<=STOP;
end

else
begin
state<=IDLE;
rx_error<=1;
end

end

"EVEN":
begin

if(^data_shift^rx_sync[0]==0)
begin
state<=STOP;
end

else
begin
state<=IDLE;
rx_error<=1;
end

end

endcase

end

else
begin
state<=PARITY;
end

end

else
begin
state<=PARITY;
end

end

STOP:
begin

if(baud_sample)
begin

sample_counter<=sample_counter+1;

if(sample_counter==SAMPLE_POS)
begin

if(stop_counter==STOP_BITS-1)
begin

if(rx_sync[0]==1)
begin
rx_ready<=1;
rx_data<=data_shift;
state<=IDLE;
end

else
begin
rx_error<=1;
state<=IDLE;
end

end

else
begin

stop_counter<=stop_counter+1;

if(rx_sync[0]==1)
begin
state<=STOP;
end

else
begin
state<=IDLE;
rx_error<=1;
end

end


end

else
begin
state<=STOP;
end

end

else
begin
state<=STOP;
end

end

endcase

end

end

endmodule
