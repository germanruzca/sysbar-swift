.PHONY: build bundle run clean

SDK=/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk
BUILD_DIR=.build/release
APP_NAME=SysBar
APP_BUNDLE=$(APP_NAME).app
SWIFT_FILES=$(shell find Sources/SysBar -name "*.swift" | sort)

build:
	@mkdir -p $(BUILD_DIR)
	swiftc \
		-sdk $(SDK) \
		-O \
		-target arm64-apple-macos13.0 \
		-module-name $(APP_NAME) \
		$(SWIFT_FILES) \
		-o $(BUILD_DIR)/$(APP_NAME)

bundle: build
	@rm -rf $(APP_BUNDLE)
	@mkdir -p $(APP_BUNDLE)/Contents/MacOS
	@mkdir -p $(APP_BUNDLE)/Contents/Resources
	@cp $(BUILD_DIR)/$(APP_NAME) $(APP_BUNDLE)/Contents/MacOS/
	@cp Resources/Info.plist $(APP_BUNDLE)/Contents/
	@echo "Built $(APP_BUNDLE) ($$(du -sh $(APP_BUNDLE) | cut -f1))"

run: bundle
	@pkill -f "SysBar.app/Contents/MacOS/SysBar" 2>/dev/null || true
	@sleep 0.3
	open $(APP_BUNDLE)

clean:
	rm -rf .build $(APP_BUNDLE)
