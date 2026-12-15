
# Set number of cores
set_host_options -max_cores 4

remove_design -all
set designer "Ali"
set power_preserve_rtl_hier_names "true"
set run_dir [file normalize [pwd]]
set project_root [file normalize [file join [file dirname [info script]] ..]]
set rtl_root [file join $project_root rtl hdl]
proc collect_rtl_dirs {directory} {
    set result [list $directory]
    foreach child [glob -nocomplain -types d -directory $directory *] {
        set result [concat $result [collect_rtl_dirs $child]]
    }
    return $result
}
set search_path [concat [collect_rtl_dirs $rtl_root] [list $run_dir]]
if {[info exists ::env(CNN_RTL_DIR)]} {
    set search_path [linsert $search_path 0 [file normalize $::env(CNN_RTL_DIR)]]
}
set saif_file "application.saif"
if {[info exists ::env(CNN_SAIF_FILE)]} {
    set saif_file [file normalize $::env(CNN_SAIF_FILE)]
} else {
    set saif_file [file normalize [file join $run_dir $saif_file]]
}
set saif_instance "SIM_SYSTEM/UUT"
if {[info exists ::env(CNN_SAIF_INSTANCE)]} {
    set saif_instance $::env(CNN_SAIF_INSTANCE)
}
set my_files_VHDL [concat [glob -nocomplain -directory [file join $rtl_root packages] *.vhd] [glob -nocomplain -directory [file join $rtl_root shared] *.vhd] [glob -nocomplain -directory [file join $rtl_root shared fifo] *.vhd] [glob -nocomplain -directory [file join $rtl_root shared sram] *.vhd] [glob -nocomplain -directory [file join $rtl_root system] *.vhd] [glob -nocomplain -directory [file join $rtl_root system scheduler] *.vhd] [glob -nocomplain -directory [file join $rtl_root system scheduler aftab] *.vhd] [glob -nocomplain -directory [file join $rtl_root system scheduler peripheral] *.vhd] [glob -nocomplain -directory [file join $rtl_root system scheduler biriscv] *.vhd] [glob -nocomplain -directory [file join $rtl_root system accelerator] *.vhd] [glob -nocomplain -directory [file join $rtl_root system accelerator mem-hierarch] *.vhd] [glob -nocomplain -directory [file join $rtl_root system accelerator pe-plane] *.vhd] [glob -nocomplain -directory [file join $rtl_root system accelerator pe-plane ua] *.vhd] [glob -nocomplain -directory [file join $rtl_root system accelerator pe-plane sa] *.vhd] [glob -nocomplain -directory [file join $rtl_root system accelerator pe-plane pe-sys] *.vhd] [glob -nocomplain -directory [file join $rtl_root system accelerator pe-plane pe-sys data-provider] *.vhd] [glob -nocomplain -directory [file join $rtl_root system accelerator mpdr] *.vhd] [glob -nocomplain -directory [file join $rtl_root sim] *.vhd] [file join $rtl_root system SYSTEM.vhd]]
set my_files_VERI [concat [glob -nocomplain -directory [file join $rtl_root shared] *.v] [glob -nocomplain -directory [file join $rtl_root shared sram] *.v] [glob -nocomplain -directory [file join $rtl_root system] *.v] [glob -nocomplain -directory [file join $rtl_root system scheduler biriscv] *.v] [glob -nocomplain -directory [file join $rtl_root sim] *.v]]
file mkdir [file join $run_dir work] [file join $run_dir syn] [file join $run_dir report]
define_design_lib work -path [file join $run_dir work]
set virtual 1													;# 1 if virtual clock, 0 if real clock



set Log_clk clk													;# The name of your clock
set Log_clk_Per_ns 1											;# desire clock period (in ns) (sets speed goal)
set Log_clk_Latency_ns 0										;# clock network latency
set Log_clk_InDelay_ns 0										;# delay from clock to inputs valid
set Log_clk_OutDelay_ns 0										;# delay from clock to output valid


set Mem_clk DNoC_PORT_clk										;# The name of your clock
set Mem_clk_Per_ns 1											;# desire clock period (in ns) (sets speed goal)
set Mem_clk_Latency_ns 0										;# clock network latency
set Mem_clk_InDelay_ns 0										;# delay from clock to inputs valid
set Mem_clk_OutDelay_ns 0										;# delay from clock to output valid



set topname "SYSTEM"




set target_library sc7_ch018ull_base_rvt_tt_typ_max_1p80v_25c
if {[info exists ::env(CNN_TARGET_LIBRARY)]} {
	set target_library [file normalize $::env(CNN_TARGET_LIBRARY)]
}
#set link_library				/home/design/Desktop/DC_LIB/Nandgate45.db
set link_library		[list /home/design/Desktop/DC_LIB/sram_16_16_freepdk45_TT_1p0V_25C.db	/home/design/Desktop/DC_LIB/sram_16_256_freepdk45_TT_1p0V_25C.db		/home/design/Desktop/DC_LIB/sram_16_1024_freepdk45_TT_1p0V_25C.db		/home/design/Desktop/DC_LIB/sram_16_4096_freepdk45_TT_1p0V_25C.db		/home/design/Desktop/DC_LIB/sram_32_16_freepdk45_TT_1p0V_25C.db]



set link_library [list * $target_library [file join /home/design/Desktop/DC_LIB sram_16_16_freepdk45_TT_1p0V_25C.db] [file join /home/design/Desktop/DC_LIB sram_16_256_freepdk45_TT_1p0V_25C.db] [file join /home/design/Desktop/DC_LIB sram_16_1024_freepdk45_TT_1p0V_25C.db] [file join /home/design/Desktop/DC_LIB sram_16_4096_freepdk45_TT_1p0V_25C.db] [file join /home/design/Desktop/DC_LIB sram_32_16_freepdk45_TT_1p0V_25C.db]]
analyze -format vhd		-lib work $my_files_VHDL
analyze -format verilog	-lib work $my_files_VERI
elaborate $topname -lib work -update




		if { $virtual == 0 } {											;# Setup clock
    create_clock -period $Log_clk_Per_ns $Log_clk				;# Setup clock
} else {														;# Setup clock
    create_clock -period $Log_clk_Per_ns -name $Log_clk			;# Setup clock
}
set_clock_latency $Log_clk_Latency_ns $Log_clk					;# Setup clock latency
set_output_delay $Log_clk_OutDelay_ns -clock $Log_clk [all_outputs]
if { $virtual == 0 } {											;# Set delays on all inputs & outputs with respect to the clock (in ns)
    set_input_delay $Log_clk_InDelay_ns -clock $Log_clk [all_inputs] 
} else {
    set_input_delay $Log_clk_InDelay_ns -clock $Log_clk [remove_from_collection [all_inputs] $Log_clk]
}


if {0} {
		if { $virtual == 0 } {											;# Setup clock
    create_clock -period $Mem_clk_Per_ns $Mem_clk				;# Setup clock
} else {														;# Setup clock
    create_clock -period $Mem_clk_Per_ns -name $Mem_clk			;# Setup clock
}
set_clock_latency $Mem_clk_Latency_ns $Mem_clk					;# Setup clock latency
if { $virtual == 0 } {											;# Set delays on all inputs & outputs with respect to the clock (in ns)
    set_input_delay $Mem_clk_InDelay_ns -clock $Mem_clk [all_inputs] 
} else {
    set_input_delay $Mem_clk_InDelay_ns -clock $Mem_clk [remove_from_collection [all_inputs] $Mem_clk]
}





}
# Preserve design hierarchy
set compile_preserve_subdesigns true
set verilogout_no_tri true
set verilogout_show_unconnected_pins true

# Disable flattening
set_compile_option -flatten false

# Don't remove floating or constant-driven logic
set remove_unconnected_logic false
set remove_constant_logic false

# -----------------------------
# Selective Optimizations
# -----------------------------

set fast_synthesis 0
if {[info exists ::env(CNN_FAST_SYNTHESIS)] && $::env(CNN_FAST_SYNTHESIS)} {
	set fast_synthesis 1
}

if {$fast_synthesis} {
	set_fsm_auto_encoding false
	set_fsm_retiming false
	set_resource_sharing false
	set_optimize_registers false
} else {
	set_fsm_auto_encoding true
	set_fsm_retiming true
	set_resource_sharing true
	set_optimize_registers true
}

# Disable global optimization (to avoid flattening and cross-module logic movement)
set compile_enable_global_optimization false






current_design $topname
set auto_wire_load_selection "true"
set report_dir [file join $run_dir report]
set REPORT_CHECK [file join $report_dir Sys.check.report]
set REPORT_SETUP [file join $report_dir Sys.setup.report]
set REPORT_TIMING10 [file join $report_dir Sys.timing10.report]
set REPORT_POWER_L1 [file join $report_dir Sys.powerL1.report]
set REPORT_POWER_L2 [file join $report_dir Sys.powerL2.report]
set REPORT_POWER_L3 [file join $report_dir Sys.powerL3.report]
set REPORT_POWER_L4 [file join $report_dir Sys.powerL4.report]
set REPORT_CONSTRAINT [file join $report_dir Sys.constraint.report]
check_design > $REPORT_CHECK
redirect -file $REPORT_SETUP {
    set data_inputs [remove_from_collection [all_inputs] [get_ports $Log_clk]]
    set_input_delay $Log_clk_InDelay_ns -clock $Log_clk $data_inputs
    set_output_delay $Log_clk_OutDelay_ns -clock $Log_clk [all_outputs]
}
if {![file exists $saif_file]} {
	error "Application SAIF not found: $saif_file (set CNN_SAIF_FILE)"
}
file mkdir [file join $run_dir work] [file join $run_dir syn] [file join $run_dir report]
if {$fast_synthesis} {
	compile -map_effort low -area_effort low
} else {
	compile_ultra
}

read_saif -input $saif_file -instance_name $saif_instance -auto_map_names -verbose
update_power
report_saif > [file join $run_dir report Sys.saif.report]




write -hierarchy -output  [file join $run_dir syn Sys.ddc]
write -hier -format verilog -out  [file join $run_dir syn Sys.v]



report_timing -nworst 1     					> [file join $run_dir report Sys.timing.report]
report_area                 					> [file join $run_dir report Sys.area.report]
report_area -hierarchy      					> [file join $run_dir report Sys.area.hier.report]
report_qor                  					> [file join $run_dir report Sys.qor.report]
report_cell                 					> [file join $run_dir report Sys.cells.report]
report_timing -path full -delay max -nworst 10 	> $REPORT_TIMING10
report_power                					> [file join $run_dir report Sys.power.report]
report_power -hierarchy -levels 1 				> $REPORT_POWER_L1
report_power -hierarchy -levels 2 				> $REPORT_POWER_L2
report_power -hierarchy -levels 3 				> $REPORT_POWER_L3
report_power -hierarchy -levels 4 				> $REPORT_POWER_L4
report_constraint 								> $REPORT_CONSTRAINT

exit
