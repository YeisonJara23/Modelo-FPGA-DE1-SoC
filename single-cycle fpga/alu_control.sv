// ========================================================
// ALU CONTROL
// - Decodifica opcode/funct3/funct7 para escoger alu_ctrl.
// - Señales de control básicas para I/S (lw/sw) y R.
// - result_src está previsto para multiplexar origen del writeback (si se usa).
// ========================================================
module alu_control(
    input  logic [6:0] opcode,     // opcode de la instrucción
    input  logic [2:0] funct3,     // funct3
    input  logic [6:0] funct7,     // funct7 (bit 30 relevante para add/sub y srl/sra)
    output logic [3:0] alu_ctrl,   // selección hacia la ALU
    output logic       alu_src,    // 1 -> usa inmediato como B; 0 -> usa rs2
    output logic       mem_write,  // 1 -> escribir a memoria (store)
    output logic       mem_read,   // 1 -> leer de memoria (load)
    output logic       reg_write,  // 1 -> escribir en registro rd
    output logic [1:0] result_src  // 00->ALU, 01->Mem, ... (si se conectara)
);
    always_comb begin
        // Valores por defecto (NOP de control)
        alu_ctrl   = 4'b0000;
        alu_src    = 1'b0;
        mem_write  = 1'b0;
        mem_read   = 1'b0;
        reg_write  = 1'b0;
        result_src = 2'b00;

        case (opcode)
            7'b0110011: begin          // Tipo R
                reg_write = 1'b1;       // escribe en rd
                // Tabla corta usando funct7|funct3 para distinguir
                case ({funct7, funct3})
                    10'b0000000_000: alu_ctrl = 4'b0010; // ADD
                    10'b0100000_000: alu_ctrl = 4'b0110; // SUB
                    10'b0000000_111: alu_ctrl = 4'b0000; // AND
                    10'b0000000_110: alu_ctrl = 4'b0001; // OR
                    10'b0000000_100: alu_ctrl = 4'b0011; // XOR
                    10'b0000000_001: alu_ctrl = 4'b0100; // SLL
                    10'b0000000_101: alu_ctrl = 4'b0101; // SRL
                    10'b0100000_101: alu_ctrl = 4'b0111; // SRA
                    10'b0000000_010: alu_ctrl = 4'b1000; // SLT
                    10'b0000000_011: alu_ctrl = 4'b1001; // SLTU
                    default: alu_ctrl = 4'b0000;
                endcase
            end

            7'b0010011: begin          // Tipo I (ej. ADDI)
                alu_ctrl   = 4'b0010;   // suma
                alu_src    = 1'b1;      // usa inmediato
                reg_write  = 1'b1;      // escribe en rd
            end

            7'b0000011: begin          // LW
                alu_ctrl   = 4'b0010;   // base + offset
                alu_src    = 1'b1;      // inmediato como B
                mem_read   = 1'b1;      // leer memoria
                reg_write  = 1'b1;      // escribir dato leído en rd
                result_src = 2'b01;     // seleccionaría dato de memoria (si se multiplexa)
            end

            7'b0100011: begin          // SW
                alu_ctrl   = 4'b0010;   // base + offset
                alu_src    = 1'b1;      // inmediato como B
                mem_write  = 1'b1;      // escribir memoria
            end
        endcase
    end
endmodule
