# Custom CNN Accelerator




make 

make firmware \
	MINIMAL=1 \
	VERBOSE=3 \
	REPORTS=40 \
	         NETWORK=materials/networks/network_7.json \
	 DRAM_INPUTS=materials/dataset/inps/network_7_random_inp/  \
	DRAM_WEIGHTS=materials/dataset/wgts/network_7_random_wgt/ \
	CORE=biriscv \
	UART=both

make rtl-project

make rtl-simulate

make call-stack

vsim -sv_lib ../packages/CasHMC-DLL/build/cashmc SIM_SYSTEM
