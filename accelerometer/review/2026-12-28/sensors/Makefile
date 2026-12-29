# ICK host probes. Read immutable project sources out of the supplied Git clones.
.DEFAULT_GOAL := reproduce
ROOT := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
MODE ?= default
REV_default := afd4e61cc38988deaeaafb82f1dcd71dd5ee6d69
REV_subpixel := b4587cf189587456b1026226be3195429c905735
REV_delivery := 7bc177783615d910359c61cd120205b9027a4a3a
REV_charcoal := 44a5bc5eea8ec34689603f5f4bc58df0dac1208a
REV := $(REV_$(MODE))
ROUGH_REV := 83ea1bf4989a8857b9d70c9ae238aa9e0932bf0e
PALETTE_REV := 38d6899706d855201239d86e1629e2620c0e8821
ifeq ($(REV),)
$(error MODE must be default, subpixel, delivery, or charcoal)
endif
OUT ?= $(ROOT)/out
D := $(abspath $(OUT))/$(MODE)
SRC := $(D)/source
APP := $(SRC)/accelerometer
FLAGS := -fno-link-libatomic -std=c17 -O2 -Wall -Wextra -Werror -Wpedantic -Wshadow -I$(ROOT)/shims -I$(APP)/model -I$(APP)/android -I$(APP)/command
ifneq ($(MODE),default)
FONT := $(SRC)/.subpixel/subpixel
EXTRA := -I$(FONT)/include $(addprefix $(FONT)/src/,curve_patch.c curve_patch_5x5.c coverage_plane.c path.c font.c) $(FONT)/examples/font_5x7.c
endif
.PHONY: reproduce prepare
prepare:
	test -x "$(ICK)"
	test "$$("$(ICK)" -dumpmachine)" = x86_64-linux-gnu
	mkdir -p "$(D)"
	mkdir "$(SRC)"
	git -C "$(UTILITIES)" archive -o "$(D)/source.tar" $(REV) accelerometer geometry hardware
	tar -xf "$(D)/source.tar" -C "$(SRC)"
ifneq ($(MODE),default)
	mkdir "$(SRC)/.subpixel"
	git -C "$(ROUGH)" archive -o "$(D)/rough.tar" $(ROUGH_REV) subpixel
	tar -xf "$(D)/rough.tar" -C "$(SRC)/.subpixel"
endif
ifeq ($(MODE),charcoal)
	mkdir "$(SRC)/.charcoal"
	git -C "$(PALETTE)" archive -o "$(D)/palette.tar" $(PALETTE_REV) native/presentation/charcoal.h
	tar -xf "$(D)/palette.tar" -C "$(SRC)/.charcoal"
endif
reproduce: prepare
	"$(ICK)" $(HOST_LINK) $(FLAGS) -D__ANDROID_API__=26 -I$(APP)/app/src/main/c "$(ROOT)/sensor_probe.c" $(EXTRA) -lm -o "$(D)/sensor-probe"
	"$(ICK)" $(HOST_LINK) $(FLAGS) -D__ANDROID_API__=21 -I$(SRC)/hardware/android-native "$(ROOT)/cli_probe.c" -lm -o "$(D)/cli-probe"
	cd "$(D)" && ./sensor-probe >states.txt 2>app-log.txt
	cd "$(D)" && sha256sum *.rgba >frames.sha256
	cd "$(D)" && cmp actual-zero.rgba startup.rgba && cmp actual-zero.rgba no-event.rgba && cmp actual-zero.rgba enable-fail.rgba && cmp actual-zero.rgba rate-fail.rgba
	cd "$(D)" && cmp actual-flat.rgba read-fail.rgba && cmp actual-flat.rgba resume-fail.rgba && cmp actual-flat.rgba recovered.rgba
	cd "$(D)" && cmp saturated.rgba within-range.rgba
	cd "$(D)" && test "$$(wc -c < actual-zero.rgba)" = 4608000
	cd "$(D)" && test "$$(cut -d ' ' -f 1 frames.sha256 | sort -u | wc -l)" = 5
	cd "$(D)" && ./cli-probe read /hardware/sensors/accelerometer/events 3 >events.txt 2>events.log
	cd "$(D)" && ./cli-probe read /hardware/sensors/accelerometer/inspect-events 3 >inspection.txt 2>inspection.log
	cd "$(D)" && ./cli-probe read /hardware/sensors/accelerometer/events 3 >/dev/full 2>events-full.log
	cd "$(D)" && ./cli-probe read /hardware/sensors/accelerometer/inspect-events 3 >/dev/full 2>inspection-full.log
	cd "$(D)" && grep -Fx 'cli_exit=0 stdout_error=1' events-full.log && grep -Fx 'cli_exit=0 stdout_error=1' inspection-full.log
	@echo 'Observed defective behavior on $(MODE) $(REV) with simulated Android input.'

.PHONY: latency
latency:
	test -d "$(SRC)"
	"$(ICK)" $(HOST_LINK) $(FLAGS) -D__ANDROID_API__=26 -I$(APP)/app/src/main/c -I$(ROOT) "$(ROOT)/start_latency.c" $(EXTRA) -lm -o "$(D)/start-latency"
	"$(D)/start-latency" > "$(D)/startup-times.tsv" 2> "$(D)/startup-times.log"
	cat "$(D)/startup-times.tsv"
