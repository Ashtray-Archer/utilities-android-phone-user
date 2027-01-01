# Inspect packaged outputs independently of the AAPT2 command line.
ROOT := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/..)
MANIFEST := $(ROOT)/app/src/main/AndroidManifest.xml
NAME := $(shell sed -n 's/.*android:versionName="\([^"]*\)".*/\1/p' "$(MANIFEST)")
CODE := $(shell sed -n 's/.*android:versionCode="\([0-9]*\)".*/\1/p' "$(MANIFEST)")
APP := com.ashtrayarcher.accelerometer
AAPT := $(ANDROID_HOME)/build-tools/36.0.0/aapt
OUTPUT := $(ROOT)/app/build/outputs
APKS ?= $(OUTPUT)/apk/debug/app-debug.apk $(foreach target,universal armeabi-v7a arm64-v8a x86_64,$(OUTPUT)/apk/distribution/accelerometer-$(target).apk)
BUNDLE ?= $(OUTPUT)/bundle/distribution/accelerometer.aab
export TAG

.PHONY: verify identity
identity:
	@printf '%s\n' "$(NAME)" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$$'
	@test "$(CODE)" -gt 1 && test "$(CODE)" -le 2100000000
	@tag=$${TAG:-}; case "$${GITHUB_REF:-}" in refs/tags/accelerometer-native-v*) tag=$$GITHUB_REF_NAME ;; esac; \
	test -z "$$tag" || test "$$tag" = "accelerometer-native-v$(NAME)"

verify: identity
	@set -eu; test -n "$(APKS)"; for apk in $(APKS); do \
	    "$(AAPT)" dump badging "$$apk" | grep -F "package: name='$(APP)' versionCode='$(CODE)' versionName='$(NAME)' "; \
	done
	@set -eu; manifest=$$(java -jar "$(BUNDLETOOL_JAR)" dump manifest --bundle="$(BUNDLE)"); \
	for field in 'package="$(APP)"' 'android:versionName="$(NAME)"' 'android:versionCode="$(CODE)"'; do \
	    printf '%s\n' "$$manifest" | head -1 | grep -Fq "$$field"; \
	done
