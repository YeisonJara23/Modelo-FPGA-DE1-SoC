// Núcleo mínimo: PC + Fetch + JAL x0,imm (salto relativo)
// Lee instrucción desde ROM (instr_mem) usando PC[9:2].
module cpu_core(
  input  wire        clk,
  input  wire        rst_n,
  output logic [31:0] pc,
  output logic [31:0] instr_pc
);

  logic [31:0] next_pc;

  // PC
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) pc <= 32'd0;
    else        pc <= next_pc;
  end

  // Fetch para el core (ROM independiente del visor)
  wire [31:0] imem_word;
  instr_mem #(.DEPTH(256)) u_imem_cpu (
    .addr(pc[9:2]),        // palabra = PC[9:2]
    .data(imem_word)
  );
  assign instr_pc = imem_word;

  // Soporte básico para JAL x0,imm (opcode 1101111 y rd=0)
  wire is_jal    = (imem_word[6:0] == 7'b1101111);
  wire rd_is_x0  = (imem_word[11:7] == 5'd0);
  wire jal_x0    = is_jal & rd_is_x0;

  // imm J-type: [20|10:1|11|19:12] << 1  (sign-extend)
  wire [31:0] jal_imm = {{12{imem_word[31]}},
                         imem_word[19:12],
                         imem_word[20],
                         imem_word[30:21],
                         1'b0};

  assign next_pc = jal_x0 ? (pc + jal_imm) : (pc + 32'd4);

endmodule
