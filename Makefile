FOLDER := hyle
all := libhyle hyle_test
PC_FILES := hyle.pc

share := assets/hyle.css
share-dir := hyle

LDLIBS-libhyle := -llemma -lcorm
libhyle-obj-y := src/ctx.o src/value.o src/query.o src/view.o src/field.o src/blueprint.o src/purify.o src/registry.o src/url.o
LDLIBS-hyle_test := -lhyle -llemma -lcorm

WASM_SRCS := npm/wasm/hyle_wasm.c
WASM_GLOBAL_BASE := 851968

include ttypt/include.mk

# POSIX <regex.h> is not available on Windows; use PCRE2's POSIX wrapper.
LDLIBS-Windows := -lpcre2-posix -lpcre2-8

# Also build a static archive for Rust FFI (uses include.mk statictarget)
all: lib/libhyle.a

ZIG ?= zig
zig-bindings/libhyle_zig.a: zig-bindings/src/*.zig lib/libhyle.a
	cd zig-bindings && $(ZIG) build && cp zig-out/lib/libhyle_zig.a ../$@

zig-bindings/hyle_wasm.wasm: zig-bindings/src/*.zig
	cd zig-bindings && $(ZIG) build && cp zig-out/bin/hyle_wasm.wasm ../$@

zig-test:
	@if command -v $(ZIG) >/dev/null 2>&1; then \
		cd zig-bindings && $(ZIG) build test; \
	fi

test: all
	LD_LIBRARY_PATH=./lib:../libcorm/lib:../liblemma/lib ./bin/hyle_test${EXE}
	$(MAKE) zig-test

