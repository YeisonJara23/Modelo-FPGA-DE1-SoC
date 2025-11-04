module instr_mem #(parameter DEPTH=256)(
  input  wire [$clog2(DEPTH)-1:0] addr,
  output logic [31:0]             data
);
  // ROM con contenido inicial desde prog.mif
  (* ram_init_file = "prog.mif" *)
  logic [31:0] mem [0:DEPTH-1];

  // (Opcional) Inicialización de simulación:
  // integer i; initial begin
  //   for (i=0;i<DEPTH;i++) mem[i] = 32'h00000013;
  // end

  assign data = mem[addr];
endmodule
