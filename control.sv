module control(
  input  wire [6:0] opcode,
  output logic      mem_to_reg, mem_read, mem_write,
  output logic      branch, alu_src, reg_write,
  output logic [1:0] alu_op
);
  always_comb begin
    mem_to_reg=0; mem_read=0; mem_write=0;
    branch=0; alu_src=0; reg_write=0; alu_op=2'b00;
    unique case(opcode)
      7'b0110011: begin reg_write=1; alu_op=2'b10; end              // R
      7'b0010011: begin reg_write=1; alu_src=1; alu_op=2'b00; end   // ADDI
      7'b0000011: begin reg_write=1; alu_src=1; mem_to_reg=1; mem_read=1; alu_op=2'b00; end // LW
      7'b0100011: begin alu_src=1; mem_write=1; alu_op=2'b00; end   // SW
      7'b1100011: begin branch=1;  alu_op=2'b01; end                // BEQ
      default: ;
    endcase
  end
endmodule
