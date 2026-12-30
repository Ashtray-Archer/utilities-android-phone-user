include $(dir $(lastword $(MAKEFILE_LIST)))../icky/Host.mk
.DEFAULT_GOAL := light-tests

$(BUILD)/light_masks.h: $(BUILD)/make_light_masks
	"$<" > "$@.tmp"
	mv "$@.tmp" "$@"

$(BUILD)/make_light_masks: $(ROOT)/instrument/light_masks.c $(SUBPIXEL_SOURCES)
	mkdir -p "$(@D)"
	$(ICK) $(ICK_FLAGS) $(MODEL_FLAGS) -I"$(SUBPIXEL_ROOT)/subpixel/include" $^ -lm -o "$@"

.PHONY: check-light-font
check-light-font:
	test "$$(git -C "$(SUBPIXEL_ROOT)" rev-parse HEAD)" = "$(SUBPIXEL_REVISION)"

.PHONY: light-tests
light-tests: check-light-font $(BUILD)/light_masks.h
	$(ICK) $(ICK_FLAGS) $(MODEL_FLAGS) -I"$(BUILD)" -I"$(ROOT)/instrument/tests" \
		-I"$(SUBPIXEL_ROOT)/subpixel/include" "$(ROOT)/instrument/tests/light_test.c" \
		$(SUBPIXEL_SOURCES) -lm -o "$(BUILD)/light_test"
	"$(BUILD)/light_test"
