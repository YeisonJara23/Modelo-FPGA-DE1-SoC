//==============================================================
// top_level.sv — DE1-SoC
//  KEY0  (activo-bajo) = reset
//  SW8   = 1 -> Explorador ROM (prog.hex[SW7:0])
//           0 -> Modo CPU (instr en PC)
//  SW9   = 1 -> Mostrar PC (debug)
//  SW6   = 1 -> TEST polaridad (888888)
//  SW5   = 1 -> TEST decodificador (012345)
//  LEDR9 = modo explorador; LEDR8 = latido; LEDR7..0 = byte alto
//==============================================================
module top_level(
  input  wire        CLOCK_50,
  input  wire [3:0]  KEY,          // activo-bajo
  input  wire [9:0]  SW,
  output wire [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5,
  output wire [9:0]  LEDR
);

  // --------- Config de displays ----------
  localparam bit ACTIVE_LOW      = 1'b1; // DE1-SoC
  localparam bit ORDER_GFEDCBA   = 1'b1; // bus físico g f e d c b a
  localparam bit REVERSE_INDEX   = 1'b1; // <-- CORRECCIÓN: tus pines están 6..0
  // --------------------------------------

  wire clk   = CLOCK_50;
  wire rst_n = KEY[0];

  // ---------------- Núcleo ----------------
  logic [31:0] pc, instr_pc;
  cpu_core u_core (
    .clk      (clk),
    .rst_n    (rst_n),
    .pc       (pc),
    .instr_pc (instr_pc)
  );

  // ---------- Explorador ROM -------------
  wire [31:0] dbg_word;
  instr_mem #(.DEPTH(256)) u_imem_view (
    .addr (SW[7:0]),
    .data (dbg_word)
  );

  // ----------- Selección de vista --------
  wire [31:0] word_sel  = SW[8] ? dbg_word : instr_pc;
  wire [31:0] word_norm = SW[9] ? pc       : word_sel;

  // -------------- Estado -----------------
  reg [23:0] hb;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) hb <= 24'd0; else hb <= hb + 24'd1;

  assign LEDR[9] = SW[8];
  assign LEDR[8] = hb[23];

  // --------- Decos para test -------------
  wire [6:0] ALL_ON = (ACTIVE_LOW ? 7'b0000000 : 7'b1111111);

  wire [6:0] d0,d1,d2,d3,d4,d5;  // 0..5
  sevenseg #(ACTIVE_LOW, ORDER_GFEDCBA, REVERSE_INDEX) t0(.val(4'h0), .seg(d0));
  sevenseg #(ACTIVE_LOW, ORDER_GFEDCBA, REVERSE_INDEX) t1(.val(4'h1), .seg(d1));
  sevenseg #(ACTIVE_LOW, ORDER_GFEDCBA, REVERSE_INDEX) t2(.val(4'h2), .seg(d2));
  sevenseg #(ACTIVE_LOW, ORDER_GFEDCBA, REVERSE_INDEX) t3(.val(4'h3), .seg(d3));
  sevenseg #(ACTIVE_LOW, ORDER_GFEDCBA, REVERSE_INDEX) t4(.val(4'h4), .seg(d4));
  sevenseg #(ACTIVE_LOW, ORDER_GFEDCBA, REVERSE_INDEX) t5(.val(4'h5), .seg(d5));

  // -------- Visor normal palabra ----------
  wire [6:0] h0,h1,h2,h3,h4,h5;
  viewer #(ACTIVE_LOW, ORDER_GFEDCBA, REVERSE_INDEX) u_view (
    .word  (word_norm),
    .HEX0  (h0), .HEX1(h1), .HEX2(h2),
    .HEX3  (h3), .HEX4(h4), .HEX5(h5),
    .led_hi(LEDR[7:0])
  );

  // ------ Multiplexor de modos salidas ----
  assign HEX0 = SW[6] ? ALL_ON : (SW[5] ? d0 : h0);
  assign HEX1 = SW[6] ? ALL_ON : (SW[5] ? d1 : h1);
  assign HEX2 = SW[6] ? ALL_ON : (SW[5] ? d2 : h2);
  assign HEX3 = SW[6] ? ALL_ON : (SW[5] ? d3 : h3);
  assign HEX4 = SW[6] ? ALL_ON : (SW[5] ? d4 : h4);
  assign HEX5 = SW[6] ? ALL_ON : (SW[5] ? d5 : h5);

endmodule
