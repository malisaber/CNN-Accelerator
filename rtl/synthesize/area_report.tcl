```tcl
# Restore synthesized design
read_ddc ./syn/Sys.ddc

# Select top-level design
current_design SYSTEM
link

# Generate area reports
report_area
report_area -hierarchy


report_area > ./report/Sys.area.new.report
report_area -hierarchy > ./report/Sys.area.hierarchy.new.report
report_area -hierarchy -level 1 				> [file join $run_dir report Sys.area.new.L1.report]
report_area -hierarchy -level 2 				> [file join $run_dir report Sys.area.new.L2.report]
report_area -hierarchy -level 3 				> [file join $run_dir report Sys.area.new.L3.report]
report_area -hierarchy -level 4 				> [file join $run_dir report Sys.area.new.L4.report]

# Additional useful reports
report_reference > ./report/Sys.reference.new.report
report_qor > ./report/Sys.qor.new.report

error_info


exit
```