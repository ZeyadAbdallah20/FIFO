vlib work
vlog -f src_files.list +define+SIM -cover bcesf +cover +acc -covercells
vsim -coverage -voptargs=+acc work.FIFO_TOP -classdebug -uvmcontrol=all
coverage save FIFO_TOP.ucdb -onexit
add wave -position insertpoint sim:/FIFO_TOP/IF/*
run 0
run -all
coverage report -assert -detail -output assertion_report.txt
vcover report FIFO_TOP.ucdb -details -annotate -all -output coverage_rpt.txt
coverage report -detail -cvg -directive -comments -output fcover_report.txt