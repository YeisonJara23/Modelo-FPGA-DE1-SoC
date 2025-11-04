module alu(
  input  wire [31:0] a, b,
  input  wire [3:0]  sel,
  output logic [31:0] y,
  output logic        zero
);
  always_comb begin
    unique case (sel)
      4'b0000: y = a + b;
      4'b0001: y = a - b;
      4'b0010: y = a & b;
      4'b0011: y = a | b;
      4'b0100: y = a ^ b;
      default: y = 32'b0;
    endcase
  end
  assign zero = (y == 32'b0);
endmodule
