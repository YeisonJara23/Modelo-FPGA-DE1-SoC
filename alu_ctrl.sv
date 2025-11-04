module alu_ctrl(
  input  wire [1:0]  alu_op,
  input  wire [6:0]  funct7,
  input  wire [2:0]  funct3,
  output logic [3:0] alu_sel
);
  always_comb begin
    unique case (alu_op)
      2'b00: alu_sel = 4'b0000; // ADD (I/L/S)
      2'b01: alu_sel = 4'b0001; // SUB (para BEQ)
      2'b10: begin
        unique case ({funct7[5],funct3})
          4'b0_000: alu_sel = 4'b0000; // ADD
          4'b1_000: alu_sel = 4'b0001; // SUB
          4'b0_111: alu_sel = 4'b0010; // AND
          4'b0_110: alu_sel = 4'b0011; // OR
          4'b0_100: alu_sel = 4'b0100; // XOR
          default:  alu_sel = 4'b0000;
        endcase
      end
      default: alu_sel = 4'b0000;
    endcase
  end
endmodule
