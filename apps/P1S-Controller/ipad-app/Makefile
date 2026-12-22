TARGET := iphone:clang:latest:9.0
ARCHS := armv7 arm64
THEOS_DEVICE_IP := 192.168.1.21
THEOS_DEVICE_PORT := 22

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = P1SController
P1SController_FILES = main.m AppDelegate.m RootViewController.m
P1SController_FRAMEWORKS = UIKit Foundation CoreGraphics
P1SController_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
P1SController_CODESIGN_FLAGS = -Sentitlements.plist

include $(THEOS_MAKE_PATH)/application.mk

after-install::
	install.exec "uicache -p /Applications/P1SController.app"
