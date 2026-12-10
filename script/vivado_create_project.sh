#! /bin/bash

readonly PROJECT_ROOT="$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )/.."

fpga_dir="$PROJECT_ROOT/fpga"

cd "$fpga_dir" || exit

rm -rf vivado_proj
mkdir -p vivado_proj

cd "$fpga_dir/vivado_proj" || exit

vivado_script="$fpga_dir/vivado_script"

export PROJECT_ROOT
export fpga_dir
export vivado_script

vivado -mode batch -source $vivado_script/MLAB_MCU_edu.tcl
