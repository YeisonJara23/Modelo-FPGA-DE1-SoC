module regfile(
  input  wire        clk,
  input  wire        we,
  input  wire [4:0]  rs1, rs2, rd,
  input  wire [31:0] wdata,
  output logic [31:0] rdata1, rdata2
);
  logic [31:0] x[31:0];
  assign rdata1 = (rs1==5'd0) ? 32'b0 : x[rs1];
  assign rdata2 = (rs2==5'd0) ? 32'b0 : x[rs2];
  always_ff @(posedge clk) if (we && rd!=5'd0) x[rd] <= wdata;
endmodule
