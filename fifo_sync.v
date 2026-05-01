module fifo_sync
    #( parameter FIFO_DEPTH = 8,
       parameter DATA_WIDTH = 32)

    (input clk,
     input rst_n,
     input cs,
     input wr_en,
     input rd_en,
     input [DATA_WIDTH-1:0] data_in,
     output reg [DATA_WIDTH-1:0] data_out,
     output empty,
     output full);

localparam FIFO_DEPTH_LOG = $clog2(FIFO_DEPTH);

// FIFO memory
reg [DATA_WIDTH-1:0] fifo [0:FIFO_DEPTH-1];

// pointers (extra bit for full detection)
reg [FIFO_DEPTH_LOG:0] write_pointer;
reg [FIFO_DEPTH_LOG:0] read_pointer;

// WRITE LOGIC
always @(posedge clk or negedge rst_n)
begin
    if(!rst_n)
        write_pointer <= 0;
    else if (cs && wr_en && !full) begin
        fifo[write_pointer[FIFO_DEPTH_LOG-1:0]] <= data_in;
        write_pointer <= write_pointer + 1'b1;
    end
end

// READ LOGIC
always @(posedge clk or negedge rst_n)
begin
    if(!rst_n) begin
        read_pointer <= 0;
        data_out <= 0;
    end
    else if (cs && rd_en && !empty) begin
        data_out <= fifo[read_pointer[FIFO_DEPTH_LOG-1:0]];
        read_pointer <= read_pointer + 1'b1;
    end
end

// STATUS LOGIC
assign empty = (read_pointer == write_pointer);

// full condition (MSB different, rest same)
assign full = (read_pointer[FIFO_DEPTH_LOG] != write_pointer[FIFO_DEPTH_LOG]) &&
              (read_pointer[FIFO_DEPTH_LOG-1:0] == write_pointer[FIFO_DEPTH_LOG-1:0]);

endmodule