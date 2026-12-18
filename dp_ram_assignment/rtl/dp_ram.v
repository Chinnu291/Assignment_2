
module ram_dp #(
    parameter DataWidth  = 8,
    parameter DataDepth  = 1024,
    parameter AddrWidth  = 10,
    parameter MaskEnable = 0,
    parameter InitFile   = "",
    parameter InitValue  = 0,
    parameter InitCount  = 0,
    parameter VendorImpl = "",
    parameter VendorDebug = 0
) (
    // Port A
    input                       clk,
    input                       rst,
    input                       write_en,
    input  wire [AddrWidth-1:0] write_addr,
    input  wire [DataWidth-1:0] write_data,

    // Port B
    input  wire                 read_en,
    input  wire [AddrWidth-1:0] read_addr,
    output reg  [DataWidth-1:0] read_data
);

    // the memory
    reg [DataWidth-1:0] mem [0:DataDepth-1];

    // Port A
    always @(posedge clk) begin
        if (write_en)
            mem[write_addr] <= write_data;
    end

    // Port B
    always @(posedge clk) begin
        if (read_en)
            read_data <= mem[read_addr];
    end

endmodule