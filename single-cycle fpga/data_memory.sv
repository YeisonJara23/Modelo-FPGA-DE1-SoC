// ========================================================
// DATA MEMORY (byte-addressable)
// - 1 KB = 1024 bytes (mem[0..1023])
// - Escritura síncrona en flanco (si mem_write=1)
// - Lectura combinacional (si mem_read=1) ensamblando 4 bytes (little-endian)
// ========================================================
module data_memory (
    input  logic        clk,          // reloj
    input  logic        mem_write,    // 1: store
    input  logic        mem_read,     // 1: load
    input  logic [31:0] addr,         // dirección byte a byte
    input  logic [31:0] write_data,   // dato a escribir
    output logic [31:0] read_data     // dato leído
);

    // 1024 bytes de RAM
    logic [7:0] mem [0:1023];
    integer i;

    // Inicialización (valores de ejemplo)
    initial begin
        for (i = 0; i < 1024; i++) begin
            mem[i] = 8'h00;
        end
        mem[0]  = 8'hAA;  // Ejemplos para ver lecturas
        mem[1]  = 8'hBB;
        mem[2]  = 8'hCC;
        mem[3]  = 8'hDD;
    end

    // Escritura en flanco de reloj (store de 32 bits, little-endian)
    always_ff @(posedge clk) begin
        if (mem_write) begin
            mem[addr     ] <= write_data[7:0];
            mem[addr + 1 ] <= write_data[15:8];
            mem[addr + 2 ] <= write_data[23:16];
            mem[addr + 3 ] <= write_data[31:24];
        end
    end

    // Lectura combinacional (load de 32 bits, little-endian)
    always_comb begin
        if (mem_read) begin
            read_data = { mem[addr + 3],
                          mem[addr + 2],
                          mem[addr + 1],
                          mem[addr + 0] };
        end else begin
            read_data = 32'h00000000;
        end
    end

endmodule
