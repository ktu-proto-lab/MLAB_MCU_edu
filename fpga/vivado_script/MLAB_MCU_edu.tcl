


namespace eval _tcl {
proc get_script_folder {} {
   set script_path [file normalize [info script]]
   set script_folder [file dirname $script_path]
   return $script_folder
}
}
variable script_folder
set script_folder [_tcl::get_script_folder]

set proj_root $env(PROJECT_ROOT)
set script_dir $env(vivado_script)

puts "Project root is located at: $proj_root"

set rtl_dir     $proj_root/rtl
set deps_dir    $proj_root/deps
set fpga_dir    $proj_root/fpga

# create project for BASYS3 board
create_project MLAB_MCU_edu MLAB_MCU_edu_Vivado -part xc7a35tcpg236-1

# set_property board_part digilentinc.com:basys3:part0:1.2 [current_project]

# add files
source $script_dir/files.tcl

add_files -fileset constrs_1 -norecurse $proj_root/fpga/Basys-3-Master.xdc
set_property verilog_define FPGA_Implementation [current_fileset]
set_property is_global_include true [get_files  $rtl_dir/include/project_defs.svh]

update_compile_order -fileset sources_1


# generate clock ip
# create_ip -name clk_wiz -vendor xilinx.com -library ip -version 6.0 -module_name clk_100MHz_24MHz
# set_property -dict [list \
#   CONFIG.CLKOUT1_JITTER {290.458} \
#   CONFIG.CLKOUT1_PHASE_ERROR {301.601} \
#   CONFIG.CLKOUT1_REQUESTED_OUT_FREQ {40} \
#   CONFIG.CLKOUT2_JITTER {320.117} \
#   CONFIG.CLKOUT2_PHASE_ERROR {301.601} \
#   CONFIG.CLKOUT2_REQUESTED_OUT_FREQ {24.000} \
#   CONFIG.CLKOUT2_USED {true} \
#   CONFIG.CLK_IN1_BOARD_INTERFACE {sys_clock} \
#   CONFIG.CLK_OUT1_PORT {clk_sys} \
#   CONFIG.CLK_OUT2_PORT {cmos_xclk} \
#   CONFIG.MMCM_CLKFBOUT_MULT_F {48.000} \
#   CONFIG.MMCM_CLKIN1_PERIOD {10.0} \
#   CONFIG.MMCM_CLKOUT0_DIVIDE_F {24.000} \
#   CONFIG.MMCM_CLKOUT1_DIVIDE {40} \
#   CONFIG.MMCM_DIVCLK_DIVIDE {5} \
#   CONFIG.NUM_OUT_CLKS {2} \
#   CONFIG.USE_LOCKED {false} \
#   CONFIG.PRIMARY_PORT {clk_sys_Pad} \
#   CONFIG.RESET_PORT {resetn} \
#   CONFIG.RESET_TYPE {ACTIVE_LOW} \
# ] [get_ips clk_100MHz_24MHz]
#
# generate_target {instantiation_template} [get_files $fpga_dir/vivado/vivado_project/MLAB_MCU_edu_camera.srcs/sources_1/ip/clk_100MHz_24MHz/clk_100MHz_24MHz.xci]


create_ip -name clk_wiz -vendor xilinx.com -library ip -version 6.0 -module_name clk_100MHz_50MHz
set_property -dict [list \
  CONFIG.CLKOUT1_JITTER {151.636} \
  CONFIG.CLKOUT1_REQUESTED_OUT_FREQ {50.000} \
  CONFIG.CLK_OUT1_PORT {clk_sys} \
  CONFIG.MMCM_CLKOUT0_DIVIDE_F {20.000} \
  CONFIG.PRIMARY_PORT {clk_sys_Pad} \
  CONFIG.PRIM_SOURCE {No_buffer} \
  CONFIG.RESET_PORT {resetn} \
  CONFIG.RESET_TYPE {ACTIVE_LOW} \
  CONFIG.USE_LOCKED {false} \
] [get_ips clk_100MHz_50MHz]

generate_target {instantiation_template} [get_files $fpga_dir/vivado_proj/MLAB_MCU_edu_Vivado/MLAB_MCU_edu.srcs/sources_1/ip/clk_100MHz_50MHz/clk_100MHz_50MHz.xci]


update_compile_order -fileset sources_1
