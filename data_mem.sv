module data_mem #(parameter DEPTH=256)(
  input  wire                       clk,
  input  wire [$clog2(DEPTH)-1:0]   addr,
  input  wire                       we, re,
  input  wire [31:0]                wdata,
  output logic [31:0]               rdata
);
  logic [31:0] mem [0:DEPTH-1];
  always_ff @(posedge clk) begin
    if (we) mem[addr] <= wdata;
    if (re) rdata     <= mem[addr];   // lectura síncrona
  end
endmodule
