vlib work
vlog ../src/DSP48A1.v ../src/reg_mux.v tb_DSP48A1.v
vsim -voptargs=+acc work.tb_DSP48A1
add wave *
run -all
#quit -sim