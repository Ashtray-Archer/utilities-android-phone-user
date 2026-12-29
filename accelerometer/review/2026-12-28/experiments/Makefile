# Private host experiments, with the same pins as the rendering probe.
HERE := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
STUBS := $(HERE)../render/stubs
APP := $(FONT_RUN)/app
FONT := $(FONT_RUN)/rough/subpixel
RUNTIME_ARG := $(if $(RUNTIME),-B$(RUNTIME)/)
COMMON := $(RUNTIME_ARG) -fno-link-libatomic -std=c17 -O2 -Wall -Wextra -Werror -ffunction-sections -fdata-sections -Wl,--gc-sections -I$(STUBS) -I$(APP)/accelerometer/app/src/main/c -I$(APP)/accelerometer/model -I$(APP)/accelerometer/android -I$(FONT)/include
SOURCES := $(addprefix $(FONT)/src/,curve_patch.c curve_patch_5x5.c coverage_plane.c path.c font.c) $(FONT)/examples/font_5x7.c
WRAP := -Wl,--wrap=sf57_render_coverage
.PHONY: all prepare replay masks cost compare
all: replay cost compare
prepare:
	test -d "$(FONT)" && test -x "$(ICK)"
	test "$$(sha256sum "$(ICK)" | cut -d' ' -f1)" = a5739c9bedb9e7999ae30ed9e29e82dabb17e11beb7ee7ab1a4b713681b015c9
	test "$$(sha256sum "$$("$(ICK)" $(RUNTIME_ARG) -print-prog-name=cc1)" | cut -d' ' -f1)" = 7864897ebcbb3ed84c05bf9e27d28995543d9b664056e4d1d8e6866e863fc27b
	mkdir -p "$(OUT)"
replay: prepare
	"$(ICK)" $(COMMON) "$(HERE)replay_probe.c" -lm -o "$(OUT)/replay"
	"$(OUT)/replay" < "$(HERE)replay.csv" > "$(OUT)/replay.tsv"
	cmp "$(OUT)/replay.tsv" "$(HERE)results/replay.tsv"
cost: prepare
	"$(ICK)" $(COMMON) $(WRAP) -Wl,--wrap=cp_path_rasterize "$(HERE)../render/cold_test.c" "$(HERE)glyph_work.c" $(SOURCES) -lm -o "$(OUT)/measured"
	cd "$(OUT)" && ./measured font 720 1280 >measured.tsv 2>work.tsv
masks: prepare
	"$(ICK)" $(COMMON) "$(HERE)mask_budget.c" $(SOURCES) -lm -o "$(OUT)/budget"
	cd "$(OUT)" && ./budget >masks.bin 2>masks.tsv && python3 "$(HERE)measure.py" >mask-budget.txt
compare: masks
	"$(ICK)" $(COMMON) $(WRAP) "$(HERE)../render/layout_test.c" "$(HERE)lookup.c" -lm -o "$(OUT)/lookup"
	cd "$(OUT)" && ./lookup font >lookup.log
	cd "$(OUT)" && grep '  font-' "$(HERE)../render/results/rendered-pgm.sha256" | sha256sum -c -
	"$(ICK)" $(COMMON) $(WRAP) "$(HERE)../render/cold_test.c" "$(HERE)lookup.c" -lm -o "$(OUT)/lookup-cold"
	cd "$(OUT)" && ./lookup-cold lookup 720 1280 >lookup-720.tsv
