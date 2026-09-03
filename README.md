# Custom CNN Accelerator




make 

make firmware \
	VERBOSE=3 \
	REPORTS=40 \
	         NETWORK=materials/networks/network_4.json \
	 DRAM_INPUTS=materials/dataset/inps/network_4_random_inp/  \
	DRAM_WEIGHTS=materials/dataset/wgts/network_4_random_wgt/ \
	CORE=biriscv

make rtl-project

make rtl-simulate

make call-stack

vsim -sv_lib ../packages/CasHMC-DLL/build/cashmc SIM_SYSTEM
