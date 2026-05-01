`timescale 1ns/1ns

module tb_fifo_sync();

parameter FIFO_DEPTH = 8;
parameter DATA_WIDTH = 32;

reg clk = 0;
reg rst_n;
reg cs;
reg wr_en;
reg rd_en;
reg [DATA_WIDTH-1:0] data_in;
wire [DATA_WIDTH-1:0] data_out;
wire empty;
wire full;

integer i;

// DUT
fifo_sync #(.FIFO_DEPTH(FIFO_DEPTH),
             .DATA_WIDTH(DATA_WIDTH))
dut (
    .clk(clk),
    .rst_n(rst_n),
    .cs(cs),
    .wr_en(wr_en),
    .rd_en(rd_en),
    .data_in(data_in),
    .data_out(data_out),
    .empty(empty),
    .full(full)
);

// CLOCK
always #5 clk = ~clk;

// WRITE TASK
task write_data(input [DATA_WIDTH-1:0] d_in);
begin 
    @(posedge clk);
    cs = 1; wr_en = 1; rd_en = 0;
    data_in = d_in;
    $display ($time, " WRITE: %0d", data_in);

    @(posedge clk);
    wr_en = 0; cs = 0;
end
endtask

// READ TASK
task read_data();
begin 
    @(posedge clk);
    cs = 1; rd_en = 1; wr_en = 0;

    @(posedge clk);
    $display ($time, " READ: %0d", data_out);

    rd_en = 0; cs = 0;
end
endtask

// TEST
initial begin 
    rst_n = 0; cs = 0; rd_en = 0; wr_en = 0; data_in = 0;

    @(posedge clk);
    rst_n = 1;

    $display ("\n SCENARIO 1");
    write_data(1);
    write_data(10);
    write_data(100);
    read_data();
    read_data();
    read_data();

    $display ("\n SCENARIO 2");
    for (i=0; i<FIFO_DEPTH; i=i+1) begin
        write_data(2**i);
        read_data();
    end 

    $display ("\n SCENARIO 3 (FULL TEST)");
    for (i=0; i<=FIFO_DEPTH; i=i+1) begin
        write_data(i);
    end 

    $display ("\n SCENARIO 4 (EMPTY TEST)");
    for (i=0; i<FIFO_DEPTH; i=i+1) begin
        read_data();
    end 

    #40 $finish;
end

// waveform
initial begin 
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_fifo_sync);
end

endmodule