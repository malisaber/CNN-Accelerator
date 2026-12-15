# Top-level orchestrator for the CNN-Accelerator repository.
#
# This does NOT replace the Makefiles already living in rtl/ and
# packages/*; it drives them from one place, fills in the steps that
# were still manual, and logs everything under report/.
#
# Every top-level target here is independent -- none of them pull
# each other in implicitly. Pick the one that does what you want:
#
#   make               		-> submodules + all packages (NO rtl build)
#   make packages    		-> just the C++/Python tool packages
#   make rtl-project      	-> RTL build via ModelSim's .mpf project flow instead
#   make rtl-simulate		-> simulate via that .mpf project
#   make check-tools     	-> report on every tool this project needs
#   make install-tools   	-> best-effort install of what apt/pip can provide
#   make firmware        	-> full network-to-bitstream-input pipeline (builds packages AND rtl, then simulates), see below
#   make clean            	-> clean every component + run artifacts
#   make distclean        	-> clean + deinit submodules
#
# Add VERBOSE=1 to any target for full command tracing + a chattier
# vsim (drops -quiet), e.g.:  make run VERBOSE=1
#
# ------------------------------------------------------------------
# make run: network -> DRAM data -> firmware -> memory-init files -> rtl
# ------------------------------------------------------------------
#   make run \
#       NETWORK=materials/networks/network_5.json \
#       DRAM_INPUTS="path/in_1.npy path/in_2.npy" \
#       DRAM_WEIGHTS="path/w_1.npy path/w_2.npy" \
#       HAL_DIR=materials/hal \
#       BOOT_DIR=materials/boot \
#       CORE=aftab            # or: CORE=biriscv
#       UART=hw               # or: UART=sw or UART=both
#
# See the "run" target below for exactly what each step does.

SHELL := /bin/bash

REPORT_DIR := report

# make run VERBOSE=1  -> trace every command inside each LOG'd step
# (set -x) instead of just the summarized ">>> [n/7] ..." headers.
# Command-line assignments like this are passed down automatically to
# every $(MAKE) -C ... sub-invocation below (packages/*, rtl), so
# VERBOSE=1 reaches them too -- see rtl/Makefile, which uses it to
# drop vsim's -quiet flag.
VERBOSE  ?= 0
MINIMAL  ?= 0
REPORTS  ?= 0
JOBS     ?= 8

# $(call LOG,<log-name>,<shell command>) runs a command, tees its
# combined stdout/stderr into report/<log-name>.log, and still fails
# the build if the command fails (pipefail).
#LOG = @mkdir -p $(REPORT_DIR); echo "+ $(2)"; set -o pipefail; $(if $(filter 1,$(VERBOSE)),set -x;) ( $(2) ) 2>&1 | tee "$(REPORT_DIR)/$(1).log"
LOG = @mkdir -p $(REPORT_DIR); echo "+ $(2)"; set -o pipefail; $(if $(filter-out 0,$(VERBOSE)),set -x;) ( $(2) ) 2>&1 | tee "$(REPORT_DIR)/$(1).log"

# Tool packages with their own Makefile (2 native + 2 submodules)
PACKAGE_DIRS := \
	packages/CNN-Text-Converter \
	packages/CNN-Code-Converter \
	packages/CNN-PC-Tracer \
	packages/CNN-Compiler \
	packages/CNN-DRAM-Data-Gen 


# RISC-V cross toolchain prefix. Debian/Ubuntu's apt package installs
# riscv64-unknown-elf-*, which also targets rv32im via -march; if that's
# what you have, override with CROSS=riscv64-unknown-elf.
CROSS ?= riscv32-unknown-elf

.PHONY: all submodules packages $(PACKAGE_DIRS) \
        rtl-project rtl-simulate \
        check-tools install-tools install-modelsim \
        firmware check-run-vars check-run-tools \
        clean clean-run distclean \
		legacy-project legacy-simulate \
		call-stack compile-again \

# All top-level targets are independent of each other -- "all" only
# builds submodules + packages, it does NOT touch rtl/. Use "make rtl"
# (or "make rtl-project") separately when you want the RTL build too,
# or "make run" for the full pipeline (which does include rtl).
all: submodules packages

# --- Git submodules: packages/CNN-Compiler, packages/CNN-DRAM-Data-Gen ---
submodules:
	$(call LOG,submodules,git submodule update --init --recursive)

# --- Standalone C++/Python tool packages ---
packages: submodules $(PACKAGE_DIRS)

$(PACKAGE_DIRS):
	$(call LOG,build-$(subst /,-,$@),$(MAKE) -C $@ all)



# --- RTL ModelSim *project* (.mpf) flow -- a completely separate,
# alternative path to "rtl"/"sim" above: it is never invoked by "all",
# "run", or any other target here, and it doesn't invoke them either.
# Forwards to rtl/Makefile's own project/project-run targets, which
# register files via "project addfile" and produce a .mpf you can
# later open in the ModelSim GUI with the file list pre-populated.
rtl-project:
	$(MAKE) -C rtl clean
	$(call LOG,rtl-project,$(MAKE) -C rtl project)

# Simulation
rtl-simulate:
	$(call LOG,rtl-simulate,$(MAKE) -C rtl simulate)

# without making a project
legacy-project:
	$(call LOG,legacy-project,$(MAKE) -C rtl legacy)

# Simulation
legacy-simulate:
	$(call LOG,legacy-simulate,$(MAKE) -C rtl legacy-simulate)


# ------------------------------------------------------------------
# Tool checking / best-effort install
# ------------------------------------------------------------------

# Tools needed somewhere in this project:
#   git, g++, curl              -> submodules + packages/*
#   python3, numpy              -> packages/CNN-DRAM-Data-Gen (IDG/WDG)
#   riscv32-unknown-elf-{gcc,objdump} (or CROSS override) -> firmware build
#   sed                         -> rtl/packages/MY_Pack_v2.vhd core select
#   vlib, vmap, vcom, vlog, vsim -> rtl/ simulation (ModelSim/Questa)
check-tools:
	@mkdir -p $(REPORT_DIR)
	@{ \
		echo "Tool check @ $$(date)"; \
		ok=1; \
		for t in git g++ curl python3 sed x86_64-w64-mingw32-gcc $(CROSS)-gcc $(CROSS)-objdump vsim; do \
			if command -v "$$t" >/dev/null 2>&1; then \
				echo "  [OK]      $$t -> $$(command -v $$t)"; \
			else \
				echo "  [MISSING] $$t"; \
				ok=0; \
			fi; \
		done; \
		if command -v python3 >/dev/null 2>&1; then \
			if python3 -c "import numpy" >/dev/null 2>&1; then \
				echo "  [OK]      python3 module: numpy"; \
			else \
				echo "  [MISSING] python3 module: numpy"; \
				ok=0; \
			fi; \
		fi; \
		echo; \
		if [ $$ok -eq 0 ]; then \
			echo "Some tools are missing. Try: make install-tools"; \
			echo "(vlib/vmap/vcom/vlog/vsim are proprietary Questa/ModelSim tools;"; \
			echo " they cannot be auto-installed, see the message from install-tools.)"; \
		else \
			echo "All required tools are present."; \
		fi; \
	} 2>&1 | tee "$(REPORT_DIR)/tool-check.log"

# Best-effort installer for everything that CAN be installed
# unattended. Debian/Ubuntu + apt only; anything else just gets a
# pointer to what needs installing by hand.
install-tools:
	@mkdir -p $(REPORT_DIR)
	@{ \
		if command -v apt-get >/dev/null 2>&1; then \
			echo ">>> apt-get found, installing base build tools (needs sudo)"; \
			sudo apt-get update && \
			sudo apt-get install -y \
				build-essential g++ gcc git curl \
				python3 python3-pip python3-venv python3-numpy \
				mingw-w64 \
				gcc-riscv64-unknown-elf || \
				echo "apt-get install failed or was declined; install the packages above manually."; \
		else \
			echo ">>> No apt-get on this system."; \
			echo "    Install manually: a C/C++ toolchain (gcc/g++), mingw-w64, git, curl, python3+pip,"; \
			echo "    and a riscv32-unknown-elf-gcc / riscv32-unknown-elf-objdump toolchain"; \
			echo "    (e.g. the xPack GNU RISC-V Embedded GCC distribution)."; \
		fi; \
		echo; \
		if command -v riscv32-unknown-elf-gcc >/dev/null 2>&1; then \
			echo ">>> riscv32-unknown-elf-gcc already present, nothing to symlink."; \
		elif command -v riscv64-unknown-elf-gcc >/dev/null 2>&1; then \
			echo ">>> Only riscv64-unknown-elf-* found (that's what apt installs; it can"; \
			echo "    still target rv32im via -march, which is what this project uses)."; \
			echo "    Symlinking riscv32-unknown-elf-* -> riscv64-unknown-elf-* in /usr/local/bin"; \
			for tool in gcc g++ objdump objcopy ar as ld nm ranlib strip size gdb; do \
				src="$$(command -v riscv64-unknown-elf-$$tool 2>/dev/null)"; \
				if [ -n "$$src" ]; then \
					sudo ln -sf "$$src" "/usr/local/bin/riscv32-unknown-elf-$$tool"; \
					echo "      riscv32-unknown-elf-$$tool -> $$src"; \
				fi; \
			done; \
			echo "    (If you'd rather not have these symlinks, pass CROSS=riscv64-unknown-elf"; \
			echo "    to 'make run' instead.)"; \
		else \
			echo ">>> No riscv32- or riscv64-unknown-elf-gcc found; install one manually"; \
			echo "    (e.g. the xPack GNU RISC-V Embedded GCC distribution)."; \
		fi; \
		echo; \
		echo ">>> Checking numpy"; \
		if python3 -c "import numpy" >/dev/null 2>&1; then \
			echo "    numpy already importable."; \
		else \
			echo "    apt's python3-numpy wasn't enough (missing or not installed); trying pip."; \
			echo "    This system's Python is 'externally managed' (PEP 668), so this uses"; \
			echo "    --break-system-packages --user; if you'd rather not touch the system"; \
			echo "    Python at all, use a venv instead: python3 -m venv .venv && .venv/bin/pip install numpy"; \
			python3 -m pip install --user --break-system-packages numpy || \
				echo "pip install numpy failed; install it manually (see note above)."; \
		fi; \
		echo; \
		echo ">>> ModelSim/Questa (vlib/vmap/vcom/vlog/vsim) is licensed EDA software"; \
		echo "    and may require a license."; \
	} 2>&1 | tee "$(REPORT_DIR)/install-tools.log"
	@$(MAKE) install-modelsim
	@$(MAKE) check-tools

# ModelSim-Intel FPGA Starter Edition install; may require a license.

MODELSIM_INSTALL_URL ?= https://download.altera.com/akdlm/software/acdsinst/20.1std.1/720/ib_installers/ModelSimSetup-20.1.1.720-linux.run
MODELSIM_INSTALL_DIR ?= $(HOME)/intelFPGA

install-modelsim:
	@mkdir -p $(REPORT_DIR) $(BUILD_DIR)
	@{ \
		if command -v vsim >/dev/null 2>&1; then \
			echo ">>> vsim already found at $$(command -v vsim), skipping install."; \
			exit 0; \
		fi; \
		echo ">>> Installing 32-bit dependency packages (needs sudo)"; \
		command -v sudo >/dev/null 2>&1 || { echo "sudo not found, run this as root instead"; exit 1; }; \
		sudo dpkg --add-architecture i386 && sudo apt-get update; \
		try_pkg() { \
			for p in "$$@"; do \
				if sudo apt-get install -y "$$p" 2>/dev/null; then \
					echo "  installed $$p"; \
					return 0; \
				fi; \
			done; \
			echo "  none of [$$*] were installable on this release, skipping"; \
		}; \
		try_pkg libc6:i386; \
		try_pkg libncurses5:i386 libncurses6:i386; \
		try_pkg libstdc++6:i386; \
		try_pkg lib32ncurses6 lib32ncurses5; \
		try_pkg libxft2; \
		try_pkg libxft2:i386; \
		try_pkg libxext6; \
		try_pkg libxext6:i386; \
		echo; \
		echo ">>> Downloading ModelSim installer from $(MODELSIM_INSTALL_URL)"; \
		INSTALLER="$(BUILD_DIR)/$$(basename $(MODELSIM_INSTALL_URL))"; \
		if ! curl -fL "$(MODELSIM_INSTALL_URL)" -o "$$INSTALLER"; then \
			echo "Download failed. Intel's URLs are version-pinned and move over time."; \
			echo "Find the current one yourself and re-run with:"; \
			echo "  make install-modelsim MODELSIM_INSTALL_URL=<url>"; \
			exit 1; \
		fi; \
		chmod +x "$$INSTALLER"; \
		echo; \
		echo ">>> Launching the installer -- this is Intel's own interactive wizard,"; \
		echo "    you'll need to accept the EULA and pick an install directory yourself"; \
		echo "    (default suggestion: $(MODELSIM_INSTALL_DIR))."; \
		"$$INSTALLER"; \
		echo; \
		echo ">>> Once it's done, add its bin/ directory to PATH, e.g.:"; \
		echo "    export PATH=\$$PATH:$(MODELSIM_INSTALL_DIR)/20.1/modelsim_ase/bin"; \
		echo "    or add it to the ~/.bashrc to make it permanent"; \
		echo "    and dont forget to add a license file, e.g.:"; \
		echo "    export LM_LICENSE_FILE=/path/to/your/license.dat"; \
	} 2>&1 | tee "$(REPORT_DIR)/install-modelsim.log"

# ------------------------------------------------------------------
# run: network + DRAM data -> firmware -> memory-init files -> rtl build
# ------------------------------------------------------------------

NETWORK      ?=
DRAM_INPUTS  ?=
DRAM_WEIGHTS ?=
HAL_DIR      ?= materials/hal
BOOT_DIR     ?= materials/boot
CORE         ?= biriscv
UART         ?= hw
comma        := ,

DDG_DIR       := DDGS
DRAM_DIR      := dram-data
SOFTWARE_DIR  := software
BUILD_DIR     := build
MEM_INIT_DIR  := scheduler-data
DUMP_DIR      := packages/CNN-Compiler/dump

#INPUT_FILES   = $(shell printf '%s\n' $(DDG_DIR)/ID/*.bin | sort -V)
#WEIGHT_FILES  = $(shell printf '%s\n' $(DDG_DIR)/WD/*.bin | sort -V)
#
#INPUT_ARGS    = $(foreach f,$(INPUT_FILES), -i $(f))
#WEIGHT_ARGS   = $(foreach f,$(WEIGHT_FILES),-w $(f))


check-run-vars:
	@test -n "$(NETWORK)"      || { echo "Set NETWORK=<path to network json>" >&2; exit 1; }
	@test -f "$(NETWORK)"      || { echo "NETWORK '$(NETWORK)' not found" >&2; exit 1; }
	@test -n "$(DRAM_INPUTS)"  || { echo 'Set DRAM_INPUTS="<input_1.npy> [input_2.npy ...]"' >&2; exit 1; }
	@test -n "$(DRAM_WEIGHTS)" || { echo 'Set DRAM_WEIGHTS="<weight_1.npy> [weight_2.npy ...]"' >&2; exit 1; }
	@case "$(CORE)" in aftab|biriscv) : ;; *) echo "CORE must be 'aftab' or 'biriscv' (got '$(CORE)')" >&2; exit 1 ;; esac
	@case "$(UART)" in hw|sw|both) : ;; *) echo "UART must be 'hw', 'sw', or 'both' (got '$(UART)')" >&2; exit 1 ;; esac
	@test -d "$(HAL_DIR)"          || { echo "HAL_DIR '$(HAL_DIR)' not found" >&2; exit 1; }
	@test -d "$(BOOT_DIR)/$(CORE)" || { echo "BOOT_DIR '$(BOOT_DIR)/$(CORE)' not found" >&2; exit 1; }

check-run-tools:
	@command -v python3 >/dev/null 2>&1 || { echo "Missing python3 (try: make install-tools)" >&2; exit 1; }
	@python3 -c "import numpy" >/dev/null 2>&1 || { echo "Missing python3 module numpy (try: make install-tools)" >&2; exit 1; }
	@command -v "$(CROSS)-gcc" >/dev/null 2>&1 || { echo "Missing RISC-V toolchain: $(CROSS)-gcc (try: make install-tools, or override CROSS=)" >&2; exit 1; }
	@command -v "$(CROSS)-objdump" >/dev/null 2>&1 || { echo "Missing RISC-V toolchain: $(CROSS)-objdump (try: make install-tools, or override CROSS=)" >&2; exit 1; }
	@command -v sed >/dev/null 2>&1 || { echo "Missing sed" >&2; exit 1; }

# packages builds packages/CNN-Compiler and packages/Text-Converter
# (and, as a side effect, the other two tool packages too).
#
#	
#	@echo ">>> [1/5] DRAM input/weight data generation (IDG/WDG -> $(DDG_DIR)/)"
#	$(call LOG,01-idg-wdg,\
#		i=1; for f in $$(find $(DRAM_INPUTS) -type f -name "*.npy" | sort); do \
#			name=$$(basename "$$f" .npy); \
#			python3 packages/CNN-DRAM-Data-Gen/IDG.py "$$f" "$(DDG_DIR)/ID/$${name}.bin" || exit 1; \
#			i=$$((i+1)); \
#		done; \
#		i=1; for f in $$(find $(DRAM_WEIGHTS) -type f -name "*.npy" | sort); do \
#			name=$$(basename "$$f" .npy); \
#			python3 packages/CNN-DRAM-Data-Gen/WDG.py "$$f" "$(DDG_DIR)/WD/$${name}.bin" || exit 1; \
#			i=$$((i+1)); \
#		done)


ifeq ($(MINIMAL),1)
MINIMAL_FLAG := -m
else
MINIMAL_FLAG :=
endif

firmware: check-run-vars check-run-tools packages
	rm -r -f $(DDG_DIR) 
	rm -r -f $(SOFTWARE_DIR)
	rm -r -f $(BUILD_DIR)
	rm -r -f $(MEM_INIT_DIR)
	rm -r -f $(DUMP_DIR)
	rm -r -f $(DRAM_DIR)

	@mkdir -p $(DDG_DIR)/ID $(DDG_DIR)/WD $(SOFTWARE_DIR) $(DRAM_DIR) $(BUILD_DIR) $(MEM_INIT_DIR) $(DUMP_DIR)
	
	@echo ">>> [1/6] DRAM input/weight data generation (IDG/WDG -> $(DDG_DIR)/)"
	$(call LOG,01-idg-wdg,\
		find $(DRAM_INPUTS) -type f -name "*.npy" -print0 | \
		xargs -0 -P $(JOBS) -I {} sh -c '\
			f="$$1"; \
			name=$$(basename "$$f" .npy); \
			python3 packages/CNN-DRAM-Data-Gen/IDG.py \
				"$$f" "$(DDG_DIR)/ID/$${name}.bin" \
		' sh {} && \
		find $(DRAM_WEIGHTS) -type f -name "*.npy" -print0 | \
		xargs -0 -P $(JOBS) -I {} sh -c '\
			f="$$1"; \
			name=$$(basename "$$f" .npy); \
			python3 packages/CNN-DRAM-Data-Gen/WDG.py \
				"$$f" "$(DDG_DIR)/WD/$${name}.bin" \
		' sh {} \
	)


	@echo ">>> [2/6] CNN-Compiler ($(NETWORK) -> $(SOFTWARE_DIR)/, dump in $(DUMP_DIR)/)"
	$(call LOG,02-cnn-compiler,\
		packages/CNN-Compiler/build/CNN-Compiler \
			-a \
			$(MINIMAL_FLAG) \
			-p $(REPORTS) \
			-v $(VERBOSE) \
			-n "$(NETWORK)" \
			-l "$(HAL_DIR)" \
			-d "$(DUMP_DIR)" \
			-o "$(SOFTWARE_DIR)" \
			-r "$(DRAM_DIR)" \
			$$(find "$(DDG_DIR)/ID" -type f -name '*.bin' | sort -V | sed 's/^/-i /') \
			$$(find "$(DDG_DIR)/WD" -type f -name '*.bin' | sort -V | sed 's/^/-w /'))
	
	@echo ">>> [3/6] Cross-compiling $(SOFTWARE_DIR)/ for CORE=$(CORE) ($(CROSS)-gcc -> $(BUILD_DIR)/)"
	$(call LOG,03-riscv-compile,\
		$(CROSS)-gcc \
			-mabi=ilp32 \
			-O2 \
			-march=rv32im_zicsr_zifencei \
			-Wa$(comma)-march=rv32im_zicsr_zifencei \
			-Wextra \
			-Wall \
			-Wno-unused-parameter \
			-Wno-unused-variable \
			-Wno-unused-function \
			-fdata-sections \
			-ffunction-sections \
			-fdiagnostics-color=always \
			-I$(SOFTWARE_DIR)/include \
			-T $(BOOT_DIR)/$(CORE)/link.riscv.ld \
			-Wl$(comma)-L$(comma)$(BOOT_DIR)/$(CORE)/ \
			-nostartfiles \
			-Wl$(comma)--gc-sections \
			-lm $(SOFTWARE_DIR)/src/*.cpp $(BOOT_DIR)/$(CORE)/crt0.boot_M.S \
			-o $(BUILD_DIR)/main.elf )
	$(call LOG,03-riscv-compile-text, $(CROSS)-objdump -s -l --inlines $(BUILD_DIR)/main.elf > $(BUILD_DIR)/text.txt)
	$(call LOG,03-riscv-compile-code, $(CROSS)-objdump -d -l --inlines $(BUILD_DIR)/main.elf > $(BUILD_DIR)/code.txt)
	
	@echo ">>> [4/6] Text-Converter ($(BUILD_DIR)/text.txt -> $(MEM_INIT_DIR)/)"
	$(call LOG,04-text-converter,\
		packages/CNN-Text-Converter/build/Text-Converter \
			-i $(BUILD_DIR)/text.txt \
			-o $(MEM_INIT_DIR))
	
	@echo ">>> [5/6] Selecting CORE=$(CORE) in rtl/hdl/packages/MY_Pack_v2.vhd"
	$(call LOG,05-core-select,\
		case "$(CORE)" in \
			aftab)   NEWVAL=P_USE_AFTAB ;; \
			biriscv) NEWVAL=P_USE_BIRISC ;; \
		esac; \
		sed -i.bak -E \
			"s/(CONSTANT[[:space:]]+P_uProcessor_in_use[[:space:]]*:[[:space:]]*P_uProcessor_type[[:space:]]*:=[[:space:]]*)P_USE_[A-Z]+;/\1$${NEWVAL};/" \
			rtl/hdl/packages/MY_Pack_v2.vhd; \
		grep -n "P_uProcessor_in_use" rtl/hdl/packages/MY_Pack_v2.vhd)

	@echo ">>> [5/6] Selecting UART=$(UART) in rtl/hdl/packages/MY_Pack_v2.vhd"
	$(call LOG,05-uart-select,\
		case "$(UART)" in \
			hw)   NEWVAL=P_HW ;; \
			sw)   NEWVAL=P_SW ;; \
			both) NEWVAL=P_BOTH ;; \
		esac; \
		sed -i.bak -E \
			"s/(CONSTANT[[:space:]]+P_TRX_in_use[[:space:]]*:[[:space:]]*P_TRX_type[[:space:]]*:=[[:space:]]*)P_(HW|SW|BOTH);/\\1$${NEWVAL};/" \
			rtl/hdl/packages/MY_Pack_v2.vhd; \
		grep -n "P_TRX_in_use" rtl/hdl/packages/MY_Pack_v2.vhd)
	
	@echo ">>> [6/6] Generatign dynamic libraries for HMC simulation"
	$(call LOG,06-library-generation,\
		cd packages/CasHMC-DLL &&\
		$(MAKE) dll &&\
		$(MAKE) so)

	@echo ">>> done: firmware in $(BUILD_DIR)/, memory-init files in $(MEM_INIT_DIR)/, logs in $(REPORT_DIR)/"


compile-again:
	rm -r -f $(BUILD_DIR)
	rm -r -f $(MEM_INIT_DIR)

	@mkdir -p $(BUILD_DIR) $(MEM_INIT_DIR)

	@echo ">>> [1/2] Cross-compiling $(SOFTWARE_DIR)/ for CORE=$(CORE) ($(CROSS)-gcc -> $(BUILD_DIR)/)"
	$(call LOG,03-riscv-compile,\
		$(CROSS)-gcc \
			-mabi=ilp32 \
			-O2 \
			-march=rv32im_zicsr_zifencei \
			-Wa$(comma)-march=rv32im_zicsr_zifencei \
			-Wextra \
			-Wall \
			-Wno-unused-parameter \
			-Wno-unused-variable \
			-Wno-unused-function \
			-fno-store-merging \
			-fdata-sections \
			-ffunction-sections \
			-fdiagnostics-color=always \
			-I$(SOFTWARE_DIR)/include \
			-T $(BOOT_DIR)/$(CORE)/link.riscv.ld \
			-Wl$(comma)-L$(comma)$(BOOT_DIR)/$(CORE)/ \
			-nostartfiles \
			-Wl$(comma)--gc-sections \
			-lm $(SOFTWARE_DIR)/src/*.cpp $(BOOT_DIR)/$(CORE)/crt0.boot_M.S \
			-o $(BUILD_DIR)/main.elf )
	$(call LOG,03-riscv-compile-text, $(CROSS)-objdump -s -l --inlines $(BUILD_DIR)/main.elf > $(BUILD_DIR)/text.txt)
	$(call LOG,03-riscv-compile-text, $(CROSS)-objdump -d -l --inlines $(BUILD_DIR)/main.elf > $(BUILD_DIR)/code.txt)
	
	@echo ">>> [2/2] Text-Converter ($(BUILD_DIR)/text.txt -> $(MEM_INIT_DIR)/)"
	$(call LOG,04-text-converter,\
		packages/CNN-Text-Converter/build/Text-Converter \
			-i $(BUILD_DIR)/text.txt \
			-o $(MEM_INIT_DIR))
	@echo ">>> done: firmware in $(BUILD_DIR)/, memory-init files in $(MEM_INIT_DIR)/, logs in $(REPORT_DIR)/"


# Simulation 
#
#	@echo ">>> [6/7] Building rtl/"
#	$(call LOG,06-rtl-build,$(MAKE) -C rtl all)
#
#	@echo ">>> [7/7] Running a simulation"
#	$(call LOG,07-rtl-sim,$(MAKE) -C rtl run)





# call-stack
call-stack: 
	$(call LOG,call-stack,\
		packages/CNN-PC-Tracer/build/PC-Tracer \
			-i $(BUILD_DIR)/code.txt \
			-l rtl/report/PC_trac_log.log \
			-o $(BUILD_DIR))



# ------------------------------------------------------------------
# Housekeeping
# ------------------------------------------------------------------

clean:
	@for d in $(PACKAGE_DIRS) materials/hal rtl; do \
		$(MAKE) -C $$d clean; \
	done
	rm -f $(BUILD_DIR)/$(notdir $(MODELSIM_INSTALL_URL))

clean-run:
	rm -rf $(DDG_DIR) $(SOFTWARE_DIR) $(BUILD_DIR) $(MEM_INIT_DIR) $(DUMP_DIR) $(DRAM_DIR)
	rm -f rtl/packages/MY_Pack_v2.vhd.bak

distclean: clean clean-run
	rm -rf $(REPORT_DIR)
	@git submodule deinit -f --all
	
