#!/usr/bin/env python3
"""Makes an iPhoneOS9.3.sdk from theos/sdks usable by the Xcode 27 linker.

usage: prepare-sdk.py path/to/iPhoneOS9.3.sdk
Drops simulator archs from the .tbd files (otherwise the linker treats them as
simulator libraries) and adds C functions missing from libsystem_platform.tbd.
Safe to run twice.
"""
import os
import re
import sys

sdk = sys.argv[1]
for root, _, files in os.walk(sdk):
    for name in files:
        path = os.path.join(root, name)
        if not name.endswith(".tbd") or os.path.islink(path):
            continue
        old = open(path).read()
        new = re.sub(r"\b(i386|x86_64)\b\s*,\s*", "", old)
        new = re.sub(r",\s*(i386|x86_64)\b(?=\s*[,\]])", "", new)
        if new != old:
            open(path, "w").write(new)

path = os.path.join(sdk, "usr/lib/system/libsystem_platform.tbd")
text = open(path).read()
names = """_bzero _memchr _memcmp _memcpy _memmove _memset _memset_pattern16
_memset_pattern4 _memset_pattern8 _strchr _strcmp _strncmp""".split()
missing = [n for n in names if not re.search(r"[\s,]" + n + r"\b", text)]
if missing:
    text = re.sub(r"(symbols:\s*\[ )", lambda m: m.group(1) + ", ".join(missing) + ", ", text, count=1)
    open(path, "w").write(text)
