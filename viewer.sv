module viewer #(
  parameter bit ACTIVE_LOW    = 1'b1,
  parameter bit ORDER_GFEDCBA = 1'b1,
  parameter bit REVERSE_INDEX = 1'b0
)(
  input  wire [31:0] word,
  output wire [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5,
  output wire [7:0]  led_hi
);
  sevenseg #(ACTIVE_LOW, ORDER_GFEDCBA, REVERSE_INDEX) h0(.val(word[3:0]),    .seg(HEX0));
  sevenseg #(ACTIVE_LOW, ORDER_GFEDCBA, REVERSE_INDEX) h1(.val(word[7:4]),    .seg(HEX1));
  sevenseg #(ACTIVE_LOW, ORDER_GFEDCBA, REVERSE_INDEX) h2(.val(word[11:8]),   .seg(HEX2));
  sevenseg #(ACTIVE_LOW, ORDER_GFEDCBA, REVERSE_INDEX) h3(.val(word[15:12]),  .seg(HEX3));
  sevenseg #(ACTIVE_LOW, ORDER_GFEDCBA, REVERSE_INDEX) h4(.val(word[19:16]),  .seg(HEX4));
  sevenseg #(ACTIVE_LOW, ORDER_GFEDCBA, REVERSE_INDEX) h5(.val(word[23:20]),  .seg(HEX5));
  assign led_hi = word[31:24];
endmodule
