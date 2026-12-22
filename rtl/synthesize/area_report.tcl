



# --------------------------------------------------
# Load target standard-cell library
# --------------------------------------------------

set target_library "/tech3/GEN2/IP001316/arm/csm/ch018ull/sc7_base_rvt/r0p0/db/sc7_ch018ull_base_rvt_tt_typ_max_1p80v_25c.db"

set link_library "* $target_library"

set run_dir [file normalize [pwd]]

# Explicitly load the library into DC
read_db $target_library

# --------------------------------------------------
# Restore synthesized design
# --------------------------------------------------

read_ddc ./syn/Sys.ddc

# Select top-level design
current_design SYSTEM
link

# --------------------------------------------------
# Generate area reports
# --------------------------------------------------

file mkdir ./report

report_area										> [file join $run_dir report Sys.area.report]
report_area -hierarchy							> [file join $run_dir report Sys.area.hierarchy.report]
report_area -physical							> [file join $run_dir report Sys.area.physical.report]

report_power -hierarchy -levels 1				> [file join $run_dir report Sys.power.L4.report]
report_power -hierarchy -levels 2				> [file join $run_dir report Sys.power.L4.report]
report_power -hierarchy -levels 3				> [file join $run_dir report Sys.power.L4.report]
report_power -hierarchy -levels 4				> [file join $run_dir report Sys.power.L4.report]

# Additional reports
report_reference > ./report/Sys.reference.new.report

report_qor > ./report/Sys.qor.new.report

exit
