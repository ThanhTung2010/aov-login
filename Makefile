TARGET := iphone:clang:latest:13.0
ARCHS = arm64

include $(THEOS)/makefiles/common.mk

LIBRARY_NAME = AOVLoginGate
AOVLoginGate_FILES = AOVLoginGate.m
AOVLoginGate_FRAMEWORKS = UIKit Foundation
AOVLoginGate_CFLAGS = -fobjc-arc -O2

include $(THEOS_MAKE_PATH)/library.mk
