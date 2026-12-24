
#=========================================================
# AHB-Lite to APB4 Bridge Verification
# Simulator : Synopsys VCS
# UVM       : UVM 1.2
#=========================================================

.RECIPEPREFIX := >

VCS = vcs
SIMV = simv
FILELIST = bridge_compile.f
TOP = tb_top

VCS_FLAGS = -full64 -sverilog -ntb_opts uvm-1.2 \
            -debug_access+all -timescale=1ns/1ps

TEST ?= ahb_apb_sanity_test
LOG_DIR = logs
WAVE = bridge.vcd

.PHONY: all compile run test wave clean help size space

all: test

# Compile
compile:
>@mkdir -p $(LOG_DIR)
>$(VCS) $(VCS_FLAGS) -f $(FILELIST) -top $(TOP) -o $(SIMV) -l $(LOG_DIR)/compile.log

# Run selected UVM test
run:
>@mkdir -p $(LOG_DIR)
>@if [ ! -x ./$(SIMV) ]; then \
>    echo "ERROR: simv not found. Run make compile first."; \
>    exit 1; \
>fi
>./$(SIMV) +UVM_TESTNAME=$(TEST) -l $(LOG_DIR)/$(TEST).log

# Compile and run
test: compile
>$(MAKE) run TEST=$(TEST)


# Open existing VCD waveform in Verdi
wave:
>@if [ -f $(WAVE) ]; then \
>    verdi -vcd $(WAVE) & \
>else \
>    echo "ERROR: bridge.vcd not found. Run make run first."; \
>    exit 1; \
>fi


# Clean generated files
clean:
>rm -rf $(SIMV) $(SIMV).daidir csrc
>rm -rf $(LOG_DIR)
>rm -f *.vcd *.fsdb ucli.key novas_dump.log

# Check project size
size:
>du -sh .

# Check filesystem space
space:
>df -h .

# Help
help:
>@echo "make compile"
>@echo "make run TEST=test_name"
>@echo "make test TEST=test_name"
>@echo "make wave TEST=test_name"
>@echo "make clean"
>@echo "make size"
>@echo "make space"

