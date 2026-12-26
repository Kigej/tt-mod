TARGET := iphone:clang:latest:14.0
ARCHS = arm64

include $(THEOS)/makefiles/common.mk

LIBRARY_NAME = ModMenu
ModMenu_FILES = Tweak.x ModMenuViewController.m
ModMenu_FRAMEWORKS = UIKit Foundation CoreTelephony
ModMenu_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
ModMenu_LDFLAGS = -install_name @rpath/ModMenu.dylib
# Без CydiaSubstrate: хуки через runtime Objective-C (для jailed)
ModMenu_LOGOS_DEFAULT_GENERATOR = internal

include $(THEOS_MAKE_PATH)/library.mk
