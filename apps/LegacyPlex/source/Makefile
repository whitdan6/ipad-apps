TARGET = iphone:clang:9.3:7.0
SDKVERSION = 9.3
SDKROOT = $(THEOS)/sdks/iPhoneOS9.3.sdk
ARCHS = armv7

INSTALL_TARGET_PROCESSES = LegacyPlex

MODULES = 0
ADDITIONAL_CFLAGS = -marm -fno-modules -Wno-error=deprecated-module-dot-map

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = LegacyPlex

LegacyPlex_FILES = main.m LPAppDelegate.m LPRootViewController.m LPMediaViewController.m LPPlayerViewController.m LPSearchViewController.m LPDetailsViewController.m LPDownloadManager.m LPDownloadsViewController.m LPOfflineViewController.m LPServerSettings.m LPServerSettingsViewController.m
LegacyPlex_FRAMEWORKS = UIKit CoreGraphics Security AVFoundation AVKit
LegacyPlex_CFLAGS = -fobjc-arc -marm

include $(THEOS_MAKE_PATH)/application.mk
