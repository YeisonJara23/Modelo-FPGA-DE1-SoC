module branch_unit(
  input  wire [6:0] opcode,
  input  wire [2:0] funct3,
  input  wire       zero,
  output logic      take
);
  // Solo BEQ (B-type, funct3=000)
  always_comb take = (opcode==7'b1100011 && funct3==3'b000) ? zero : 1'b0;
endmodule
