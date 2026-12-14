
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
set my_files_VHDL [list MY_Pack_v2.vhd		Data_provider.vhd	DMA_Control_Box_V2.vhd		Accelerator.vhd	Event_cntr.vhd		ACC_v4.vhd			Activation.vhd					Full_Adder.vhd	address_gen_reduced.vhd		GBM_selector.vhd				address_gen.vhd	GBM_sel_gen.vhd		address_selector.vhd			GMN_pass_DAM.vhd		aftab_aau.vhd						GMN.vhd						aftab_adder_subtractor.vhd		inc_dec_v2.vhd			aftab_adder.vhd	Incrementer.vhd		aftab_barrel_shifter.vhd	incr.vhd					aftab_booth_multiplier.vhd		Initiator_Box.vhd			aftab_comparator.vhd	Interrupt_handler.vhd			aftab_controller.vhd		LMN_Arbiter_Fixed_way_complete.vhd		aftab_core.vhd			LMN_Arbiter_Fixed_way_double_address.vhd	aftab_counter.vhd			LMN_Arbiter_Fixed_way.vhd	aftab_csr_address_ctrl.vhd		LMN_Arbiter_Simple.vhd		aftab_csr_addressing_decoder.vhd		LMN_Arbiter.vhd						aftab_csr_address_logic.vhd		LMN_Gate.vhd						aftab_csr_counter.vhd	LMN_Master.vhd					aftab_csr_isl.vhd	LMN_Mem_IF.vhd	aftab_csr_registers.vhd	LMN_memory_1_P.vhd	aftab_daru_controller.vhd	LMN_memory_2_P.vhd	aftab_daru_datapath.vhd	LMN.vhd	aftab_daru_error_detector.vhd	aftab_daru.vhd		aftab_datapath.vhd	Memory_Bank_Group.vhd	aftab_dawu_controller.vhd	Memory_Bank.vhd	aftab_dawu_datapath.vhd	MOA_slice.vhd	aftab_dawu_error_detector.vhd	MOP_ACC.vhd	aftab_dawu.vhd		aftab_decoder.vhd		aftab_divider_controller.vhd	MultiOpAdder.vhd	aftab_divider_datapath.vhd	MUL_v4.vhd	aftab_divider.vhd	MY_Adder.vhd	aftab_full_adder.vhd	aftab_half_adder.vhd	OCH_buffer.vhd	aftab_iccd.vhd	PE_Plane.vhd	aftab_isagu.vhd	PEs_Control_Box.vhd	aftab_isseu.vhd	PE_slice.vhd	aftab_llu.vhd	PEs.vhd	aftab_multiplexer.vhd	planar_CSR_Box.vhd	aftab_one_bit_register.vhd	Plane_Event_Box.vhd	aftab_opt_adder.vhd		aftab_register_bank.vhd	P_sys.vhd	aftab_register_file.vhd	Reg.vhd	aftab_register_PC.vhd	aftab_register.vhd	RISC_Wrapper.vhd	aftab_shift_register.vhd	Row_NoC.vhd	aftab_su_divider.vhd	SA_Add_gen.vhd	aftab_sulu.vhd	SA_CU.vhd	aftab_tcl.vhd	SA_DP.vhd	AFTAB_Wrapper.vhd	SA.vhd	Barrel_Shifter.vhd	Scheduler_Main_Memory_64x.vhd	Scheduler_Main_Memory.vhd	Scheduler_mem_core.vhd	Scheduler.vhd	SEMI_Mem_IF.vhd	Semi_serializer.vhd	Sequencer_v3.vhd	Singular_Event_Box.vhd	BIRISC_Wrapper.vhd	BM_selector.vhd	BM_sel_gen.vhd	CH_buffer.vhd	CNT_FSM_0.vhd	config_holder_v2.vhd	Connector_complete.vhd		Connector_double_mem_map_address.vhd	SYSTEM.vhd	Connector.vhd	Timer_Box.vhd	Cont_add_unit.vhd	TIMER.vhd	Controllable_comp.vhd	UA_controller.vhd	Controller_v3.vhd	UA_datapath.vhd	Controller_v4.vhd	UA.vhd	Control_Status_Box.vhd		CU_RAM.vhd	dataPath_v3.vhd	]
set my_files_VERI [list FILE_IO_Handler.v	Main_Port_Tracker.v	biriscv_alu.v				sram_8_16_freepdk45.v				biriscv_frontend.v	sram_4096X16_freepdk45_2rw.v	biriscv_exec.v	biriscv_fetch.v				sram_256X16_freepdk45_2rw.v		sram_16X8_freepdk45_2rw.v			sram_16X16_freepdk45_2rw.v		biriscv_mmu.v			sram_1024X16_freepdk45_2rw.v		biriscv_multiplier.v		sram_12_16_freepdk45.v			biriscv_npc.v			sram_16_1024_freepdk45.v			biriscv_pipe_ctrl.v			sram_16_16_freepdk45.v		biriscv_regfile.v				sram_16_256_freepdk45.v		biriscv_trace_sim.v		sram_16_4096_freepdk45.v		biriscv_xilinx_2r1w.v		sram_16X12_freepdk45_2rw.v				biriscv_lsu.v			biriscv_issue.v								biriscv_decoder.v			biriscv_decode.v			biriscv_defs.v					biriscv_divider.v			biriscv_core.v							Scheduler_mem_core_verilog_64x.v	biriscv_csr_regfile.v			Scheduler_mem_core_verilog.v		biriscv_csr.v	]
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




set target_library  			/home/design/Desktop/DC_LIB/Nandgate45.db
if {[info exists ::env(CNN_TARGET_LIBRARY)]} {
	set target_library [file normalize $::env(CNN_TARGET_LIBRARY)]
}
#set link_library				/home/design/Desktop/DC_LIB/Nandgate45.db
set link_library		[list /home/design/Desktop/DC_LIB/sram_16_16_freepdk45_TT_1p0V_25C.db	/home/design/Desktop/DC_LIB/sram_16_256_freepdk45_TT_1p0V_25C.db		/home/design/Desktop/DC_LIB/sram_16_1024_freepdk45_TT_1p0V_25C.db		/home/design/Desktop/DC_LIB/sram_16_4096_freepdk45_TT_1p0V_25C.db		/home/design/Desktop/DC_LIB/sram_32_16_freepdk45_TT_1p0V_25C.db]



set link_library [list * $target_library]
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



report_timing -nworst 1     > [file join $run_dir report Sys.timing.report]
report_area                 > [file join $run_dir report Sys.area.report]
report_area -hierarchy      > [file join $run_dir report Sys.area.hier.report]
report_power                > [file join $run_dir report Sys.power.report]
report_power -hierarchy     > [file join $run_dir report Sys.power.hier.report]
report_qor                  > [file join $run_dir report Sys.qor.report]
report_cell                 > [file join $run_dir report Sys.cells.report]

exit
