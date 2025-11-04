module imm_gen(
  input  wire [31:0] instr,
  output logic [31:0] imm
);
  wire [6:0] op = instr[6:0];
  wire [31:0] immI = {{20{instr[31]}}, instr[31:20]};
  wire [31:0] immS = {{20{instr[31]}}, instr[31:25], instr[11:7]};
  wire [31:0] immB = {{19{instr[31]}}, instr[31], instr[7],
                      instr[30:25], instr[11:8], 1'b0};
  always_comb begin
    unique case (op)
      7'b0010011, 7'b0000011: imm = immI; // ADDI / LW
      7'b0100011:             imm = immS; // SW
      7'b1100011:             imm = immB; // BEQ
      default:                imm = 32'b0;
    endcase
  end
endmodule
