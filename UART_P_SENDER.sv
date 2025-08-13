module SENDER#(
parameter DATA_BITS,
parameter STOP_BITS,
parameter PARITY_TYPE
)(
input logic clk,
input logic baud_tick,
input logic reset,
input logic tx_start,
input logic [DATA_BITS-1:0]tx_data,
output logic tx_busy,
output logic tx_done,
output logic tx);

logic [2:0]state;
parameter IDLE=0,START=1,DATA=2,PARITY=3,STOP=4;

logic [DATA_BITS-1:0]data_shift;
logic [3:0]data_counter;
logic [1:0]stop_counter;


always_ff @(posedge clk or posedge reset)
begin

if(reset)
begin
tx<=1;
tx_busy<=0;
tx_done<=0;
state<=IDLE;
data_shift<=0;
data_counter<=0;
end

else
begin

case(state)

IDLE:
begin

data_counter<=0;
stop_counter<=0;
tx_done<=0;
data_shift<=tx_data;

if(tx_start)
begin
state<=START;
tx<=0;
tx_busy<=1;
end

else
begin
state<=IDLE;
tx<=1;
tx_busy<=0;
end

end

START:
begin

if(baud_tick)
begin

data_shift<={0,data_shift[DATA_BITS-1:1]};
tx<=data_shift[0];
state<=DATA;

end
end

DATA:
begin

if(baud_tick)
begin

data_counter<=data_counter+1;

if(data_counter==DATA_BITS-1)
begin

case(PARITY_TYPE)

"NONE":
begin
state<=STOP;
tx<=1;
end

"ODD":
begin
state<=PARITY;
tx<=~^tx_data;
end

"EVEN":
begin
state<=PARITY;
tx<=^tx_data;
end

endcase

end

else
begin

data_shift<={0,data_shift[DATA_BITS-1:1]};
tx<=data_shift[0];

end

end
end

PARITY:
begin

if(baud_tick)
begin

tx<=1;
state<=STOP;

end
end

STOP:
begin

if(baud_tick)
begin

stop_counter<=stop_counter+1;

if(stop_counter==STOP_BITS-1)
begin

tx<=1;
tx_done<=1;
tx_busy<=0;
state<=IDLE;

end

else
begin

tx<=1;
state<=STOP;

end
end


end

endcase

end

end

endmodule
