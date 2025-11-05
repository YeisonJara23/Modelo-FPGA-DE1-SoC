// ======================================================
// TOP LEVEL - RISC-V simple para DE1-SoC
// Muestra las instrucciones (32 bits) del archivo program.hex
// Usa SW[0] para alternar entre la parte baja y alta de la instrucción
// Usa SW[1] para mostrar registros en lugar de la instrucción
// ======================================================

module top_level (
    input  wire       clk,            // Reloj del sistema
    input  wire       rst_n,          // Reset activo en bajo
    input  wire [9:0] SW,             // Interruptores físicos de la DE1-SoC
    output wire [6:0] display,        // Salida a HEX0 (7 segmentos)
    output wire [6:0] display1,       // Salida a HEX1
    output wire [6:0] display2,       // Salida a HEX2
    output wire [6:0] display3,       // Salida a HEX3
    output wire [6:0] display4,       // Salida a HEX4
    output wire [6:0] display5,       // Salida a HEX5
    output wire [9:0] LEDR            // LEDs para ver el PC (debug)
);

    // ----------------------------------
    // Señales internas
    // ----------------------------------
    logic [31:0] pc;                   // Contador de programa
    logic [31:0] instr;                // Instrucción leída de memoria
    logic [31:0] read_data1, read_data2; // Lecturas de la unidad de registros
    logic [4:0]  rs1, rs2, rd;         // Índices de registros rs1, rs2, rd

    // ----------------------------------
    // PC: suma de 4 en 4
    // ----------------------------------
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            pc <= 32'b0;               // Reset: PC = 0
        else
            pc <= pc + 4;              // Avanza a la siguiente instrucción
    end

    // ----------------------------------
    // Memoria de instrucciones
    // ----------------------------------
    instruction_memory imem (
        .addr (pc),                    // Dirección en bytes (PC)
        .instr(instr)                  // Palabra de 32 bits leída
    );

    // ----------------------------------
    // Unidad de registros (solo lectura)
    // Se obtienen los índices de la instrucción tipo R/I/S
    // ----------------------------------
    assign rs1 = instr[19:15];         // Campo rs1
    assign rs2 = instr[24:20];         // Campo rs2
    assign rd  = instr[11:7];          // Campo rd

    registers_unit reg_unit (
        .clk       (clk),
        .rst_n     (rst_n),
        .rs1       (rs1),
        .rs2       (rs2),
        .rd        (rd),
        .write_data(32'b0),            // No se escribe (0)
        .reg_write (1'b0),             // Escritura deshabilitada
        .read_data1(read_data1),       // Lectura puerto 1
        .read_data2(read_data2)        // Lectura puerto 2
    );

    // ----------------------------------
    // Selección de lo que se muestra
    // SW[1]=0 -> instrucción (program.hex)
    //   SW[0]=0 -> 24 bits bajos de la instrucción
    //   SW[0]=1 -> solo byte alto (bits 31..24) en los dos dígitos de la izquierda
    // SW[1]=1 -> registros
    //   SW[0]=0 -> read_data1 (24 bits bajos)
    //   SW[0]=1 -> read_data2 (24 bits bajos)
    // ----------------------------------
    logic [23:0] disp_val;             // Valor de 6 dígitos (6 nibbles)

    always_comb begin
        case (SW[1])
            1'b0: begin // mostrar instrucción
                if (SW[0] == 1'b0)
                    disp_val = instr[23:0];            // 6 nibbles bajos
                else
                    disp_val = {16'b0, instr[31:24]};  // solo el byte alto
            end
            1'b1: begin // mostrar registros
                if (SW[0] == 1'b0)
                    disp_val = read_data1[23:0];
                else
                    disp_val = read_data2[23:0];
            end
            default: disp_val = 24'h000000;
        endcase
    end

    // ----------------------------------
    // 6 displays HEX (cada uno muestra 4 bits de disp_val)
    // ----------------------------------
    hex7seg h0 (.val(disp_val[3:0]),    .display(display));   // nibble 0
    hex7seg h1 (.val(disp_val[7:4]),    .display(display1));  // nibble 1
    hex7seg h2 (.val(disp_val[11:8]),   .display(display2));  // nibble 2
    hex7seg h3 (.val(disp_val[15:12]),  .display(display3));  // nibble 3
    hex7seg h4 (.val(disp_val[19:16]),  .display(display4));  // nibble 4
    hex7seg h5 (.val(disp_val[23:20]),  .display(display5));  // nibble 5

    // ----------------------------------
    // LEDs: se muestran los bits [11:2] del PC (para debug)
    // ----------------------------------
    assign LEDR = pc[11:2];

endmodule
