// IOBUF skaityk cia: https://docs.amd.com/r/en-US/ug953-vivado-7series-libraries/IOBUF
`include "project_defs.svh"

module fpga_top (
    input   logic   clk_sys_Pad,
    input   logic   rst_sys_Pad,  
    inout   logic   SDA_Pad,
    inout   logic   SCL_Pad,     
    inout   logic   [`GPIO_IOS-1:0]  ext_pad
);

logic rst_sys_n_Pad;

// Because all buttons on BASYS3 are pull-down
assign rst_sys_n_Pad = !rst_sys_Pad;
  
logic clk_sys;

clk_100MHz_50MHz m1 (// Clock in ports
    .clk_sys_Pad(clk_sys_Pad),      // IN
    // Clock out ports
    .clk_sys(clk_sys),
    // Status and control signals
    .resetn(rst_sys_n_Pad)
);

ibex_simple_system_fpga ibex_top (  // Core Top
    .clk_sys_Pad(clk_sys),
    .rst_sys_n_Pad(rst_sys_n_Pad),
    .SDA_Pad(SDA_Pad),
    .SCL_Pad(SCL_Pad),
    .ext_pad(ext_pad)
);


endmodule

module ibex_simple_system_fpga (
  input   logic   clk_sys_Pad,
  input   logic   rst_sys_n_Pad,
  inout   logic   SDA_Pad,
  inout   logic   SCL_Pad,
  inout   logic [`GPIO_IOS-1:0] ext_pad  // GPIOS_IOS macro in gpio_defines.v
);

  //==================================================
  // Signals connecting to intermediate top
  //==================================================
  logic clk_sys, rst_async_n;
  logic scl_pad_i, scl_pad_o, scl_padoen_o;
  logic sda_pad_i, sda_pad_o, sda_padoen_o;

  logic [`GPIO_IOS-1:0] ext_pad_i;
  logic [`GPIO_IOS-1:0] ext_pad_o;
  logic [`GPIO_IOS-1:0] ext_pad_oe;

  logic [`GPIO_IOS-1:0] gpio_o;
  logic [`GPIO_IOS-1:0] gpio_oe;

  //==================================================
  // Instantiate intermediate top without pads
  //==================================================
  ibex_simple_system #(
    .ICache(0)   // 0:prefetch buffer, 1:instruction cache
  ) u_ibex_simple_system_int (
  .clk_sys(clk_sys),
  .rst_async_n(rst_async_n),
  .scl_pad_i(scl_pad_i),
  .scl_pad_o(scl_pad_o),
  .scl_padoen_o(scl_padoen_o),
  .sda_pad_i(sda_pad_i),
  .sda_pad_o(sda_pad_o),
  .sda_padoen_o(sda_padoen_o),
  .ext_pad_i(ext_pad_i),
  .gpio_o(gpio_o),
  .gpio_oe(gpio_oe)
);

  //==================================================
  // Instantiate PADS
  //==================================================

  // Generate GPIOs
  genvar i;

  generate
    for(i = 0; i<`GPIO_IOS; i++)begin : GPIO
    // Use ext_pad as output only
  // assign ext_pad[i] = ext_pad_o[i];

// Use ext_pad as inout
    IOBUF #(
    .DRIVE(12), // Specify the output drive strength
    .IBUF_LOW_PWR("FALSE"),  // Low Power - "TRUE", High Performance = "FALSE"
    .IOSTANDARD("LVCMOS33"), // Specify the I/O standard
    .SLEW("SLOW") // Specify the output slew rate
  ) pad_io (
    .O(ext_pad_i[i]),     // Buffer output
    .IO(ext_pad[i]),   // Buffer inout port (connect directly to top-level port)
    .I(ext_pad_o[i]),     // Buffer input
    .T(~(ext_pad_oe[i]))      // 3-state enable input, high=input, low=output
  );
    end
  endgenerate

  assign clk_sys = clk_sys_Pad;
  assign rst_async_n = rst_sys_n_Pad;

  IOBUF #(
    .DRIVE(8), // Specify the output drive strength
    .IBUF_LOW_PWR("FALSE"),  // Low Power - "TRUE", High Performance = "FALSE"
    .IOSTANDARD("LVCMOS33"), // Specify the I/O standard
    .SLEW("SLOW") // Specify the output slew rate
  ) pad_SDA (
    .O(sda_pad_i),     // Buffer output
    .IO(SDA_Pad),   // Buffer inout port (connect directly to top-level port)
    .I(sda_pad_o),     // Buffer input
    .T(sda_padoen_o)      // 3-state enable input, high=input, low=output
  );
  IOBUF #(
    .DRIVE(8), // Specify the output drive strength
    .IBUF_LOW_PWR("FALSE"),  // Low Power - "TRUE", High Performance = "FALSE"
    .IOSTANDARD("LVCMOS33"), // Specify the I/O standard
    .SLEW("SLOW") // Specify the output slew rate
  ) pad_SCL (
    .O(scl_pad_i),     // Buffer output
    .IO(SCL_Pad),   // Buffer inout port (connect directly to top-level port)
    .I(scl_pad_o),     // Buffer input
    .T(scl_padoen_o)      // 3-state enable input, high=input, low=output
  );

endmodule
