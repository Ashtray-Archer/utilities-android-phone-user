# Invoke from accelerometer/ with absolute paths to the two F-Droid srclibs.
.DEFAULT_GOAL := unsigned
ABIS := armeabi-v7a arm64-v8a x86_64
AICI_REV := 4ea071a96239f3a29ca6d98454feb59947d87cfe
ICK_REV := c61e448251744a2f40ad743ebef1a027bdcd2f9d
BUILD_JOBS ?= 2

.PHONY: unsigned preflight
unsigned preflight:
	@test -n "$(AICI)" && test -n "$(ICK)"
	@test "$$(git -C "$(AICI)" rev-parse HEAD)" = "$(AICI_REV)"
	@test "$$(git -C "$(ICK)" rev-parse HEAD)" = "$(ICK_REV)"
	@test -x "$(ANDROID_NDK_ROOT)/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-strip"
	@set -eu; \
	scratch=$$(mktemp -d); trap 'rm -rf "$$scratch"' EXIT; \
	cp -R "$(AICI)/ick-android" "$(AICI)/ick-host" "$$scratch/"; \
	patch --batch --fuzz=0 -d "$$scratch" -p1 < ick-binutils.patch; \
	recipe="$$scratch/ick-android/Makefile"; \
	for abi in $(ABIS); do \
	    $(MAKE) -f "$$recipe" check-binutils ABI="$$abi"; \
	done; \
	if test "$@" = preflight; then exit 0; fi; \
	export ICK_STAGE_ROOT="$$scratch/stages" AICI_ICK_ROOT="$$scratch"; \
	for abi in $(ABIS); do \
	    $(MAKE) -f "$$recipe" all qualify ABI="$$abi" FORTIFY_SOURCE=2 \
	        NDK="$(ANDROID_NDK_ROOT)" BUILD_JOBS="$(BUILD_JOBS)" \
	        ICK_SOURCE="$(ICK)" ICK_BUILD="$$scratch/build" ICK_STAGE="$$ICK_STAGE_ROOT/$$abi"; \
	    rm -rf "$$scratch/build/objects"; \
	done; \
	sh build-apk.sh --unsigned
