
TARGET := iphone:clang:9.3:10.0
ARCHS := armv7 armv7s

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME := GeminiGlass

GeminiGlass_FILES := \
    GeminiGlass/main.m \
    GeminiGlass/AppDelegate.m \
    GeminiGlass/ViewController.m

GeminiGlass_FRAMEWORKS := UIKit Foundation QuartzCore
GeminiGlass_CFLAGS := -fobjc-arc
GeminiGlass_INFOPLIST := GeminiGlass/Info.plist
GeminiGlass_INSTALL_PATH := /Applications

include $(THEOS_MAKE_PATH)/application.mk
