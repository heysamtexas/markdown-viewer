PROJECT_DIR  = MarkdownViewer
SCHEME       = MarkdownViewer
CONFIG       = Release
DEST         = platform=macOS,arch=arm64
DERIVED_DATA = $(PROJECT_DIR)/build
BUILD_DIR    = $(DERIVED_DATA)/Build/Products/$(CONFIG)
APP          = $(BUILD_DIR)/MarkdownViewer.app
INSTALL_DIR  = /Applications

XCODEBUILD   = xcodebuild -project $(PROJECT_DIR)/MarkdownViewer.xcodeproj

.PHONY: build test install uninstall clean quicklook symlink unsymlink

build:
	$(XCODEBUILD) -scheme $(SCHEME) -configuration $(CONFIG) \
		-destination '$(DEST)' \
		-derivedDataPath $(DERIVED_DATA) \
		ONLY_ACTIVE_ARCH=YES build

test:
	$(XCODEBUILD) test -scheme $(SCHEME) \
		-destination 'platform=macOS' \
		-enableCodeCoverage YES

install: build
	codesign --force --deep --sign - $(APP)
	rm -rf $(INSTALL_DIR)/MarkdownViewer.app
	cp -R $(APP) $(INSTALL_DIR)/
	xattr -dr com.apple.quarantine $(INSTALL_DIR)/MarkdownViewer.app

uninstall:
	rm -rf $(INSTALL_DIR)/MarkdownViewer.app

clean:
	$(XCODEBUILD) clean -scheme $(SCHEME)
	rm -rf $(DERIVED_DATA)

quicklook:
	pluginkit -e use -i com.example.MarkdownViewer.QuickLook
	qlmanage -r

symlink:
	ln -sf $(INSTALL_DIR)/MarkdownViewer.app/Contents/MacOS/MarkdownViewer /usr/local/bin/mdview

unsymlink:
	rm -f /usr/local/bin/mdview
