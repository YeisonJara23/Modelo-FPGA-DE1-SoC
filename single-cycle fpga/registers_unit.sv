// ========================================================
// REGFILE (x0..x31)
// - Dos puertos de lectura (rs1, rs2)
// - Un puerto de escritura (rd) cuando reg_write=1
// - Reset: llena los registros con su índice (0,1,2,...) para debug
// ========================================================
module registers_unit(
    input  logic        clk,         // reloj
    input  logic        rst_n,       // reset activo en bajo
    input  logic [4:0]  rs1,         // índice de lectura 1
    input  logic [4:0]  rs2,         // índice de lectura 2
    input  logic [4:0]  rd,          // índice de escritura
    input  logic [31:0] write_data,  // dato a escribir
    input  logic        reg_write,   // habilitar escritura
    output logic [31:0] read_data1,  // dato leído de rs1
    output logic [31:0] read_data2   // dato leído de rs2
);

    logic [31:0] regs [0:31];        // 32 registros de 32 bits
    integer i;

    // Reset asíncrono en bajo y escritura síncrona
    always_ff @(negedge rst_n or posedge clk) begin
        if (!rst_n)
            for (i = 0; i < 32; i++)
                regs[i] <= i;        // Inicialización "amigable" para ver algo en debug
        else if (reg_write && rd != 0)
            regs[rd] <= write_data;  // Escribe si está habilitado y rd != x0
    end

    // Lecturas combinacionales (x0 siempre 0 por convención RISC-V si lo deseas)
    assign read_data1 = regs[rs1];
    assign read_data2 = regs[rs2];

endmodule
