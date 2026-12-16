# =========================

# USER PARAMETERS: use must complete only this section

# =========================

set PROJECT_NAME Decoder

set OUT_DIR      ./out

set SRC_ROOT     ./source

set TOP_MODULE   Decoder

set CLK_NAME     clk

set CLK_PERIOD   200

source ./dc.setup

# choose one of the compile options (uncomment your choice)
set SYNTH_MODE compile

# set SYNTH_MODE incr

# set SYNTH_MODE ultra

# ========================

# SETTING

# =========================

file mkdir $OUT_DIR

set PREFIX $PROJECT_NAME

set INPUT_DELAY  [expr {$CLK_PERIOD * 0.2}]

set OUTPUT_DELAY [expr {$CLK_PERIOD * 0.2}]



# =========================

# REPORT FILES

# =========================

set REPORT_AREA         "$OUT_DIR/area_${PREFIX}.txt"

set REPORT_TIMING       "$OUT_DIR/timing_${PREFIX}.txt"

set REPORT_TIMING10     "$OUT_DIR/timing10_${PREFIX}.txt"

set REPORT_POWER        "$OUT_DIR/power_${PREFIX}.txt"

set REPORT_POWER_L1     "$OUT_DIR/powerL1_${PREFIX}.txt"

set REPORT_POWER_L2     "$OUT_DIR/powerL2_${PREFIX}.txt"

set REPORT_CHECK        "$OUT_DIR/check_${PREFIX}.txt"

set REPORT_PRE_COMP     "$OUT_DIR/pre_compile_${PREFIX}.txt"

set REPORT_COMP_INCR    "$OUT_DIR/comp_incr_${PREFIX}.txt"

set REPORT_COMP_ULTRA   "$OUT_DIR/comp_ultra_${PREFIX}.txt"

set REPORT_QOR          "$OUT_DIR/qor_${PREFIX}.txt"

set REPORT_CONSTRAINT   "$OUT_DIR/constraint_${PREFIX}.txt"

set REPORT_SETUP        "$OUT_DIR/setup_${PREFIX}.txt"





set verilog_files [exec find $SRC_ROOT -type f \( -name "*.v" -o -name "*.sv" \)]

set vhdl_files [exec find $SRC_ROOT -type f -name "*.vhd"]





analyze -format verilog -library WORK $verilog_files

analyze -format vhdl    -library WORK $vhdl_files





elaborate $TOP_MODULE -library WORK 




link

# Set the top-level module



current_design $TOP_MODULE



# =========================

# RUN REPORTS

# =========================

# Check design for errors before proceeding

check_design  > $REPORT_CHECK





redirect -file $REPORT_SETUP {



# Create clock for the design

create_clock  -name $CLK_NAME  -period $CLK_PERIOD  -waveform [list 0 [expr {$CLK_PERIOD/2}]]  [get_ports $CLK_NAME]





# Set don't touch networks (clock and reset)

set_dont_touch_network [get_clocks $CLK_NAME]

# set_dont_touch_network [get_ports reset]



# Define Input/Output groups (Excluding clock from input delay)

set data_inputs [remove_from_collection [all_inputs] [get_ports $CLK_NAME]]



# Standard I/O Delays (20% of clock period is a common starting point)

set_input_delay  $INPUT_DELAY -clock $CLK_NAME $data_inputs



set_output_delay $OUTPUT_DELAY -clock $CLK_NAME [all_outputs]



# Set driving cell and load for inputs and outputs

set_driving_cell -library sc7_ch018ull_base_rvt_tt_typ_max_1p80v_25c -lib_cell INV_X14_A7TULL -pin Y $data_inputs

set load [load_of sc7_ch018ull_base_rvt_tt_typ_max_1p80v_25c/TBUF_X1_A7TULL/A]

set_load $load [all_outputs]



# Set design constraints

# set_max_area 0



# Set operating conditions

set_operating_condition -library sc7_ch018ull_base_rvt_tt_typ_max_1p80v_25c

set_operating_condition -library sc7_ch018ull_base_rvt_tt_typ_max_1p80v_25c tt_typ_max_1p80v_25c



# Set wire load model

set_wire_load_model -name Small -library sc7_ch018ull_base_rvt_tt_typ_max_1p80v_25c

}





# Compile the design

# =========================

# SYNTHESIS

# =========================



switch $SYNTH_MODE {

    compile {

        compile > $REPORT_PRE_COMP

    }

    incr {

        compile -incr -map_effort high > $REPORT_COMP_INCR

    }

    ultra {

        compile_ultra -no_autoungroup > $REPORT_COMP_ULTRA

    }

    default {

        echo "ERROR: Unknown synthesis mode '$SYNTH_MODE'"

        exit

    }

}

# compile > $REPORT_PRE_COMP

# Incremental compilation for optimization

# compile -incr -map_effort high > $REPORT_COMP_INCR

# compile_ultra -no_autoungroup  > $REPORT_COMP_ULTRA





# ============================== output files

report_area   > $REPORT_AREA

report_timing > $REPORT_TIMING

report_power  > $REPORT_POWER

report_power  -hierarchy -levels 1 > $REPORT_POWER_L1

report_power  -hierarchy -levels 2 > $REPORT_POWER_L2

report_timing -path full -delay max -nworst 10  > $REPORT_TIMING10

report_qor        > $REPORT_QOR 

report_constraint > $REPORT_CONSTRAINT





# ============================ netlist

write_file -format verilog -hierarchy -output "$OUT_DIR/${PREFIX}_netlist.v"

#write_file -format verilog -hierarchy -output "$OUT_DIR/${PREFIX}_netlist.vhd"

write_file -format ddc -hierarchy -output "$OUT_DIR/${PREFIX}.ddc"

write_sdc "$OUT_DIR/${PREFIX}.sdc"

write_sdf "$OUT_DIR/${PREFIX}.sdf"



file mkdir logs
set_app_var verbose_messages true

redirect -tee -file logs/elaborate.log {
elaborate $TOP_MODULE -library WORK
link
compile
}
