module pc(
  input  wire        clk,
  input  wire        rst_n,
  input  wire [31:0] next,
  output logic [31:0] pc
);
  always_ff @(posedge clk) begin
    if (!rst_n) pc <= 32'b0; else pc <= next;
  end
endmodule
