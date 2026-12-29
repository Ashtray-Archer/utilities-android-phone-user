# Host-only draw_screen probes. Pass absolute paths as described in README.md.
SOURCE := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
VARIANT ?= font
REV_default := afd4e61cc38988deaeaafb82f1dcd71dd5ee6d69
REV_font := b4587cf189587456b1026226be3195429c905735
REV_charcoal := 44a5bc5eea8ec34689603f5f4bc58df0dac1208a
REV := $(REV_$(VARIANT))
FONT_REV := 83ea1bf4989a8857b9d70c9ae238aa9e0932bf0e
PALETTE_REV := 38d6899706d855201239d86e1629e2620c0e8821
ifeq ($(REV),)
$(error VARIANT must be default, font or charcoal)
endif
REQUIRED := APP ICK OUTPUT
ifneq ($(VARIANT),default)
REQUIRED += SUBPIXEL
endif
ifeq ($(VARIANT),charcoal)
REQUIRED += CHARCOAL
endif
$(foreach var,$(REQUIRED),$(if $(filter /%,$($(var))),,$(error Supply $(var) as an absolute path)))
$(foreach var,$(REQUIRED) RUNTIME,$(if $(word 2,$($(var))),$(error Whitespace in $(var) unsupported)))
ifneq ($(RUNTIME),)
ifeq ($(filter /%,$(RUNTIME)),)
$(error Supply RUNTIME as an absolute directory)
endif
RUNTIME_FLAG := -B$(RUNTIME)/
endif
OUT := $(OUTPUT)/$(VARIANT)
ROOT := $(OUT)/app
FONT := $(OUT)/rough/subpixel
FLAGS := -O2 -std=c17 -Wall -Wextra -Werror -fno-link-libatomic $(RUNTIME_FLAG) \
  -ffunction-sections -fdata-sections -Wl,--gc-sections -I$(SOURCE)stubs \
  -I$(ROOT)/accelerometer/app/src/main/c -I$(ROOT)/accelerometer/model \
  -I$(ROOT)/accelerometer/android
ifneq ($(VARIANT),default)
FLAGS += -I$(FONT)/include
FONT_SOURCES := $(addprefix $(FONT)/src/,curve_patch.c curve_patch_5x5.c coverage_plane.c path.c font.c) $(FONT)/examples/font_5x7.c
endif
ifeq ($(VARIANT),charcoal)
COUNTER := $(SOURCE)count_samples.c -Wl,--wrap=sf57_render_coverage -Wl,--wrap=cp_path_rasterize
endif

.PHONY: all layout cold prepare
all: layout cold

# Use new output directories only. Archives select exact, unmodified source blobs.
prepare:
	test -x "$(ICK)"
	test "$$("$(ICK)" -dumpmachine)" = x86_64-linux-gnu
	test "$$(sha256sum "$(ICK)" | cut -d' ' -f1)" = a5739c9bedb9e7999ae30ed9e29e82dabb17e11beb7ee7ab1a4b713681b015c9
	test "$$(sha256sum "$$("$(ICK)" $(RUNTIME_FLAG) -print-prog-name=cc1)" | cut -d' ' -f1)" = 7864897ebcbb3ed84c05bf9e27d28995543d9b664056e4d1d8e6866e863fc27b
	git -C "$(APP)" cat-file -e "$(REV)^{commit}"
ifneq ($(VARIANT),default)
	git -C "$(SUBPIXEL)" cat-file -e "$(FONT_REV)^{commit}"
endif
ifeq ($(VARIANT),charcoal)
	git -C "$(CHARCOAL)" cat-file -e "$(PALETTE_REV)^{commit}"
endif
	mkdir -p "$(OUTPUT)"
	mkdir "$(OUT)" "$(ROOT)"
	git -C "$(APP)" archive --format=tar --output="$(OUT)/app.tar" "$(REV)" accelerometer geometry
	tar -xf "$(OUT)/app.tar" -C "$(ROOT)"
ifneq ($(VARIANT),default)
	mkdir "$(OUT)/rough"
	git -C "$(SUBPIXEL)" archive --format=tar --output="$(OUT)/font.tar" "$(FONT_REV)" subpixel
	tar -xf "$(OUT)/font.tar" -C "$(OUT)/rough"
endif
ifeq ($(VARIANT),charcoal)
	mkdir "$(ROOT)/.charcoal"
	git -C "$(CHARCOAL)" archive --format=tar --output="$(OUT)/charcoal.tar" "$(PALETTE_REV)" native/presentation
	tar -xf "$(OUT)/charcoal.tar" -C "$(ROOT)/.charcoal"
endif

layout: prepare
	"$(ICK)" $(FLAGS) $(FONT_SOURCES) "$(SOURCE)layout_test.c" -lm -o "$(OUT)/layout_test"
	cd "$(OUT)" && ./layout_test "$(VARIANT)" > "layout-$(VARIANT).log"
	cat "$(OUT)/layout-$(VARIANT).log"

cold: prepare
	"$(ICK)" $(FLAGS) $(FONT_SOURCES) "$(SOURCE)cold_test.c" $(COUNTER) -lm -o "$(OUT)/cold_test"
	"$(OUT)/cold_test" "$(VARIANT)" 720 1280 >"$(OUT)/cold-$(VARIANT)-720.tsv" 2>"$(OUT)/charged-720.tsv"
	"$(OUT)/cold_test" "$(VARIANT)" 1080 2400 >"$(OUT)/cold-$(VARIANT)-1080.tsv" 2>"$(OUT)/charged-1080.tsv"
	cat "$(OUT)/cold-$(VARIANT)-720.tsv" "$(OUT)/cold-$(VARIANT)-1080.tsv"
