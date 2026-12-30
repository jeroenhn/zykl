# ReZyklus 1.3 for the Zyklus MPS
#
#   make          build the EPROM images into build/ (.bin and .hex)
#   make clean    delete build/

SJASMPLUS ?= sjasmplus
PYTHON    ?= python3

# A full assembly takes about 0.1 s, so make simply reassembles everything.
.PHONY: all clean

all:
	@mkdir -p build
	$(SJASMPLUS) --nologo --msg=war --outprefix=build/ --lst=build/mps.lst --sym=build/mps.sym build.asm
	$(PYTHON) tools/bin2hex.py build/common.bin build/common.hex
	$(PYTHON) tools/bin2hex.py build/bank1.bin build/bank1.hex
	$(PYTHON) tools/bin2hex.py build/bank2.bin build/bank2.hex
	@ls -l build/*.bin

clean:
	rm -rf build
