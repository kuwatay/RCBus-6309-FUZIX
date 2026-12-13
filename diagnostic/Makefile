PYTHON ?= python3
.PHONY: all verify verify-full clean
all:
	$(PYTHON) tools/build_rom.py
verify: all
	$(PYTHON) tools/check_rom.py
	$(PYTHON) tools/check_rom.py --vdp
verify-full: all
	$(PYTHON) tools/check_rom.py --full
clean:
	rm -f build/*.bin build/*.lst build/SHA256SUMS

.PHONY: verify-irq verify-irq-fast
verify-irq: all
	$(PYTHON) tools/check_rom.py --irq
verify-irq-fast: all
	$(PYTHON) tools/check_rom.py --irq-fast
