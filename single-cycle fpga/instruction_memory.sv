// ========================================================
// INSTRUCTION MEMORY - RISC-V
// Carga las instrucciones desde program.hex (texto)
// El PC llega en bytes; se indexa por palabras usando addr[9:2].
// ========================================================

module instruction_memory (
    input  logic [31:0] addr,    // Dirección del PC en bytes
    output logic [31:0] instr    // Palabra de 32 bits entregada al core/top
);

    // ROM de 256 palabras (1 KB)
    logic [31:0] mem [0:255];

    // Carga del archivo "program.hex" al iniciar (simulación / inicialización)
    initial begin
        $display("📥 Cargando instrucciones desde program.hex ...");
        $readmemh("program.hex", mem); // Cada línea = 32 bits en hex (8 dígitos)
        $display("✅ Instrucciones cargadas correctamente.");
    end

    // Selección de palabra: como PC crece de 4 en 4, usamos [9:2]
    assign instr = mem[addr[9:2]];

endmodule
