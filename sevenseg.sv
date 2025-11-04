// sevenseg parametrizable.
// ACTIVE_LOW=1 -> '0' enciende el segmento (DE1-SoC)
// ORDER_GFEDCBA=1 -> salida en g f e d c b a (bus físico típico en DE1-SoC)
// REVERSE_INDEX=1 -> invierte los bits [6:0] (corrige pines cableados 6..0)
module sevenseg #(
  parameter bit ACTIVE_LOW    = 1'b1,
  parameter bit ORDER_GFEDCBA = 1'b1,
  parameter bit REVERSE_INDEX = 1'b0
)(
  input  wire [3:0] val,
  output wire [6:0] seg
);
  // máscara interna "abcdefg" (1 = ON)
  reg [6:0] abcdefg;
  always @* begin
    unique case (val)
      4'h0: abcdefg = 7'b1111110;
      4'h1: abcdefg = 7'b0110000;
      4'h2: abcdefg = 7'b1101101;
      4'h3: abcdefg = 7'b1111001;
      4'h4: abcdefg = 7'b0110011;
      4'h5: abcdefg = 7'b1011011;
      4'h6: abcdefg = 7'b1011111;
      4'h7: abcdefg = 7'b1110000;
      4'h8: abcdefg = 7'b1111111;
      4'h9: abcdefg = 7'b1111011;
      4'hA: abcdefg = 7'b1110111;
      4'hB: abcdefg = 7'b0011111; // b
      4'hC: abcdefg = 7'b1001110;
      4'hD: abcdefg = 7'b0111101; // d
      4'hE: abcdefg = 7'b1001111;
      4'hF: abcdefg = 7'b1000111;
      default: abcdefg = 7'b0000000; // apagado
    endcase
  end

  // Acomodo a bus físico
  wire [6:0] phys = ORDER_GFEDCBA
                  ? {abcdefg[6],abcdefg[5],abcdefg[4],abcdefg[3],abcdefg[2],abcdefg[1],abcdefg[0]} // g..a
                  : abcdefg; // a..g

  // Corrección de índice 6..0 (si los pines están invertidos)
  wire [6:0] phys_adj = REVERSE_INDEX ? {phys[0],phys[1],phys[2],phys[3],phys[4],phys[5],phys[6]}
                                      : phys;

  assign seg = ACTIVE_LOW ? ~phys_adj : phys_adj;
endmodule
