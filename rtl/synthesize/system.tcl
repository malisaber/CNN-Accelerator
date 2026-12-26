gui_start 

# Set number of cores
set_host_options -max_cores 16

remove_design -all
set designer "Ali"
set power_preserve_rtl_hier_names "true"
set run_dir [file normalize [pwd]]
set synth_dir [file dirname [file normalize [info script]]]
set project_root [file normalize [file join $synth_dir .. ..]]
set rtl_root [file join $project_root rtl hdl]
source [file join $synth_dir dc.setup]
proc collect_rtl_dirs {directory} {
    set result [list $directory]
    foreach child [glob -nocomplain -types d -directory $directory *] {
        set result [concat $result [collect_rtl_dirs $child]]
    }
    return $result
}
set search_path [concat [collect_rtl_dirs $rtl_root] [list $project_root $run_dir] $search_path]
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
set my_files_VHDL [concat hdl/packages/MY_Pack_v2.vhd [glob -nocomplain -directory [file join $rtl_root packages] *.vhd] [glob -nocomplain -directory [file join $rtl_root shared] *.vhd] [glob -nocomplain -directory [file join $rtl_root shared fifo] *.vhd] [glob -nocomplain -directory [file join $rtl_root shared sram] *.vhd] [glob -nocomplain -directory [file join $rtl_root system] *.vhd] [glob -nocomplain -directory [file join $rtl_root system scheduler] *.vhd] [glob -nocomplain -directory [file join $rtl_root system scheduler aftab] *.vhd] [glob -nocomplain -directory [file join $rtl_root system scheduler peripheral] *.vhd] [glob -nocomplain -directory [file join $rtl_root system scheduler biriscv] *.vhd] [glob -nocomplain -directory [file join $rtl_root system accelerator] *.vhd] [glob -nocomplain -directory [file join $rtl_root system accelerator mem-hierarch] *.vhd] [glob -nocomplain -directory [file join $rtl_root system accelerator pe-plane] *.vhd] [glob -nocomplain -directory [file join $rtl_root system accelerator pe-plane ua] *.vhd] [glob -nocomplain -directory [file join $rtl_root system accelerator pe-plane sa] *.vhd] [glob -nocomplain -directory [file join $rtl_root system accelerator pe-plane pe-sys] *.vhd] [glob -nocomplain -directory [file join $rtl_root system accelerator pe-plane pe-sys data-provider] *.vhd] [glob -nocomplain -directory [file join $rtl_root system accelerator mpdr] *.vhd] [glob -nocomplain -directory [file join $rtl_root sim] *.vhd]]
set my_files_VHDL [concat $my_files_VHDL [glob -nocomplain -directory [file join $rtl_root system accelerator pe-plane pe-sys pe-arraay] *.vhd]]
set my_files_VERI [concat [glob -nocomplain -directory [file join $rtl_root shared] *.v] [glob -nocomplain -directory [file join $rtl_root shared sram] *.v] [glob -nocomplain -directory [file join $rtl_root system] *.v] [glob -nocomplain -directory [file join $rtl_root system scheduler biriscv] *.v] [glob -nocomplain -directory [file join $rtl_root sim] *.v]]
file mkdir [file join $run_dir work] [file join $run_dir syn] [file join $run_dir report]
define_design_lib work -path [file join $run_dir work]
set virtual 0													;# 1 if virtual clock, 0 if real clock



set Log_clk clk													;# The name of your clock
set Log_clk_Per_ns 5											;# desire clock period (in ns) (sets speed goal)
set Log_clk_Latency_ns 0										;# clock network latency
set Log_clk_InDelay_ns 0										;# delay from clock to inputs valid
set Log_clk_OutDelay_ns 0										;# delay from clock to output valid


set Mem_clk DNoC_PORT_clk										;# The name of your clock
set Mem_clk_Per_ns 5											;# desire clock period (in ns) (sets speed goal)
set Mem_clk_Latency_ns 0										;# clock network latency
set Mem_clk_InDelay_ns 0										;# delay from clock to inputs valid
set Mem_clk_OutDelay_ns 0										;# delay from clock to output valid



set topname "SYSTEM"




if {[info exists ::env(CNN_TARGET_LIBRARY)]} {
	set target_library [file normalize $::env(CNN_TARGET_LIBRARY)]
	set link_library [list * $target_library]
}

# Add the SRAM Liberty models to the synthesis and linking libraries.
set sram_lib_dir [file join $synth_dir sram_lib DC_LIB]
set sram_libraries [glob -nocomplain -directory $sram_lib_dir *.db]
set target_library [concat $target_library $sram_libraries]
set link_library [concat [list *] $target_library]



analyze -format vhd		-lib work $my_files_VHDL
analyze -format verilog	-lib work $my_files_VERI
elaborate $topname -lib work




if { $virtual == 0 } {											;# Setup clock
    create_clock -period $Log_clk_Per_ns [get_ports $Log_clk]	;# Setup clock on the design input
} else {														;# Setup clock
    create_clock -period $Log_clk_Per_ns -name $Log_clk			;# Setup clock
}
set_clock_latency $Log_clk_Latency_ns [get_clocks $Log_clk]	;# Setup clock latency
set_output_delay $Log_clk_OutDelay_ns -clock [get_clocks $Log_clk] [all_outputs]
if { $virtual == 0 } {											;# Set delays on all inputs & outputs with respect to the clock (in ns)
    set data_inputs [remove_from_collection [all_inputs] [get_ports $Log_clk]]
    set_input_delay $Log_clk_InDelay_ns -clock [get_clocks $Log_clk] $data_inputs
} else {
    set_input_delay $Log_clk_InDelay_ns -clock [get_clocks $Log_clk] [all_inputs]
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
# set_compile_option is not supported by this Design Compiler version.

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



if {$fast_synthesis} 
{
	set fsm_retiming false
} else 
{
	set fsm_retiming true
}

if {$fast_synthesis} 
{
	set_optimize_registers false
} else 
{
	set_optimize_registers true
}

# Disable global optimization (to avoid flattening and cross-module logic movement)
set_resource_sharing false
set compile_enable_global_optimization false






current_design $topname
set auto_wire_load_selection "true"
set REPORT_SETUP [file join $run_dir report Sys.setup.report]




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
	compile -map_effort medium -area_effort medium
} else {
	compile_ultra -no_autoungroup
}

read_saif -input $saif_file -instance_name $saif_instance -auto_map_names -verbose





check_design																	>	[file join $run_dir report Sys.check.report]
link																			>	[file join $run_dir report Sys.link.report]
error_info																		>	[file join $run_dir report Sys.errors.report]


write -hierarchy -output  															[file join $run_dir syn Sys.ddc]
write -hier -format verilog -out													[file join $run_dir syn Sys.v]
write_sdc 																			[file join $run_dir syn Sys.sdc]


report_saif																		>	[file join $run_dir report Sys.saif.report]
check_timing -verbose															>	[file join $run_dir report Sys.check_timing.report]
report_resources																>	[file join $run_dir report Sys.resources.report]
report_reference																>	[file join $run_dir report Sys.reference.report]
report_units																	>	[file join $run_dir report Sys.units.report]
report_clock																	>	[file join $run_dir report Sys.clock.report]
report_timing -path full -delay_type max -max_paths 128							>	[file join $run_dir report Sys.timing.delay.report]
report_timing -path full -delay_type min -max_paths 128 						>	[file join $run_dir report Sys.timing.min.report]
report_timing -nworst 1     													>	[file join $run_dir report Sys.timing.report]
report_timing -path full -delay max -nworst 128									>	[file join $run_dir report Sys.timing128.report]
report_timing -path full -delay max -nworst 1024								>	[file join $run_dir report Sys.timing1024.report]
report_area																		>	[file join $run_dir report Sys.area.report]
report_area -hierarchy															>	[file join $run_dir report Sys.area.per_module.report]
report_area -physical															>	[file join $run_dir report Sys.area.physical.report]
report_qor                  													>	[file join $run_dir report Sys.qor.report]
report_cell                 													>	[file join $run_dir report Sys.cells.report]
report_power                													>	[file join $run_dir report Sys.power.report]
report_power -hierarchy 														>	[file join $run_dir report Sys.power.hier.report]
report_power -hierarchy -levels 1												>	[file join $run_dir report Sys.power.L1.report]
report_power -hierarchy -levels 2												>	[file join $run_dir report Sys.power.L2.report]
report_power -hierarchy -levels 3												>	[file join $run_dir report Sys.power.L3.report]
report_power -hierarchy -levels 4												>	[file join $run_dir report Sys.power.L4.report]
report_constraint 																>	[file join $run_dir report Sys.constraint.report]
report_constraint -all_violators -verbose 										>	[file join $run_dir report Sys.violators.report]
report_constraint -all_violators -max_transition -max_capacitance -max_fanout	>	[file join $run_dir report Sys.Maxes.report]




# exit
