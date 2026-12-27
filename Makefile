# Makefile -- restifycapl. Targets: help (default), all, build-x86, build-x64, test, coverage, clean
# The MSVC environment comes from the active shell, or from the
# setup-stored RESTIFY_MSVC_<ARCH>_* variables when those are defined.

SHELL := cmd.exe
.SHELLFLAGS := /Q /C

.DEFAULT_GOAL := help

# ------------------------------------------------------------------------------
# Architecture selection -- the ONE place x86 vs x64 differs. Everything
# below this block (flags, source list, link libraries) is identical text
# for both architectures; only these variables change per ARCH.
# ------------------------------------------------------------------------------

ARCH ?= x64

ifeq ($(ARCH),x86)
  MACHINE  := X86
  LIBDIR   := lib/x86
  GTESTDIR := lib/gtest/x86
else ifeq ($(ARCH),x64)
  MACHINE  := X64
  LIBDIR   := lib/x64
  GTESTDIR := lib/gtest/x64
else
  $(error Unknown ARCH '$(ARCH)' -- must be x86 or x64)
endif

# Stored variables win over an activated shell, so ARCH alone picks the toolchain.
# Both PATH spellings are set because Windows exports the variable as Path.
ifdef RESTIFY_MSVC_$(MACHINE)_PATH
  RESTIFY_BASE_PATH := $(or $(PATH),$(Path))
  PATH    := $(RESTIFY_MSVC_$(MACHINE)_PATH);$(RESTIFY_BASE_PATH)
  Path    := $(PATH)
  INCLUDE := $(RESTIFY_MSVC_$(MACHINE)_INCLUDE)
  LIB     := $(RESTIFY_MSVC_$(MACHINE)_LIB)
  LIBPATH := $(RESTIFY_MSVC_$(MACHINE)_LIBPATH)
  export PATH Path INCLUDE LIB LIBPATH
endif

BUILDDIR := build/$(ARCH)
DLLNAME  := restifycapl-$(ARCH).dll
DLL      := $(BUILDDIR)/$(DLLNAME)

# ------------------------------------------------------------------------------
# Versioning -- no version number is hand-edited: release builds take VER_*
# from the Git tag via the environment, local builds compute them below.
# ------------------------------------------------------------------------------

# Human-readable build identifier for StringFileInfo. --tags picks up
# lightweight tags and --always falls back to the commit hash, so this never
# fails.
GIT_DESCRIBE := $(shell git describe --tags --always --dirty)

# Local placeholder: major.minor stay 0.0 and the revision is the number of
# commits since the last tag, or since the first commit when no tag exists.
LAST_TAG := $(shell git describe --tags --abbrev=0 2>NUL)
ifeq ($(strip $(LAST_TAG)),)
  VER_COMMIT_COUNT := $(shell git rev-list --count HEAD)
else
  VER_COMMIT_COUNT := $(shell git rev-list --count $(LAST_TAG)..HEAD)
endif

# Release builds override these four from the tag. FILEVERSION and
# PRODUCTVERSION are four 16-bit fields that wrap silently above 65535, so
# only small integers belong here.
VER_MAJOR ?= 0
VER_MINOR ?= 0
VER_BUILD ?= 0
VER_REV   ?= $(VER_COMMIT_COUNT)

# ------------------------------------------------------------------------------
# Sources. $(wildcard ...) is re-evaluated on every `make` invocation, so new
# sources are picked up without editing this list.
# ------------------------------------------------------------------------------

SRC_DIRS := src/core src/http src/registry src/mapping src/module
SRCS     := $(wildcard $(addsuffix /*.cpp,$(SRC_DIRS)))
OBJS     := $(patsubst src/%.cpp,$(BUILDDIR)/obj/%.obj,$(SRCS))

# -include, not include: a fresh checkout has no .d files yet.
-include $(wildcard $(BUILDDIR)/obj/*/*.d)

INCLUDES := /I include /I include/vendor /I include/vendor/capl-dll-sdk /I src

# Required by curl.h when linking the static libcurl.lib: without it, curl.h
# declares every entry point __declspec(dllimport) and the link fails with
# LNK2019 on __imp_curl_*. Defined once here so the product and test compile
# paths below cannot drift.
CURL_DEFINES := /D CURL_STATICLIB

# Identical across architectures by design. /MT is mandatory; never change it
# to /MD.
CXXFLAGS := /nologo /c /std:c++17 /EHsc /MT /W4 $(INCLUDES) $(CURL_DEFINES)

# Windows system libs required transitively by libcurl; link all of them.
# version.lib is also pulled in by a #pragma comment in exports.cpp and is
# listed here so the full import-lib set stays visible. iphlpapi.lib resolves
# if_nametoindex (libcurl's IPv6 scope-ID handling); without it the link fails
# with LNK2019 once a real curl symbol is referenced.
SYSLIBS := crypt32.lib bcrypt.lib secur32.lib ws2_32.lib normaliz.lib wldap32.lib advapi32.lib iphlpapi.lib version.lib
LIBS    := libcurl.lib zs.lib $(SYSLIBS)

VERSION_RC  := src/module/version.rc
VERSION_RES := $(BUILDDIR)/version.res

DEF_FILE := src/module/exports.def

# ------------------------------------------------------------------------------
# Header dependency tracking -- every .obj rule calls GEN_DEPFILE so an
# incremental build rebuilds what a changed header touches.
# ------------------------------------------------------------------------------

# Editing trap: never chain more commands with `&` after an `if COND (...)`
# inside the for /f loop below. In this cmd.exe, once COND is false in a
# parenthesized FOR body, everything after that if silently stops running.
# Use `cmd && (set VAR=1)` twice instead of `if not defined VAR (cmd && ...)`,
# and keep any trailing `if defined ...` as the last statement in the block.
# The loop keeps only src/ and include/ headers: system header paths contain
# spaces that Make 3.81 cannot express as prerequisites. findstr cannot open
# forward-slash paths, hence $(subst /,\,...) on its two file arguments.
define GEN_DEPFILE
@setlocal EnableDelayedExpansion & set "PFX_SRC=%CD%\src\\" & set "PFX_INC=%CD%\include\\" & type nul > "$(@:.obj=.d)" & (for /f "usebackq tokens=* delims=" %%L in (`findstr /C:"\\\\" "$(subst /,\,$(@:.obj=.d.json))"`) do (set "LINE=%%L" & for /f "tokens=* delims= " %%T in ("!LINE!") do set "LINE=%%T" & set "LINE=!LINE:,=!" & set "LINE=!LINE:~1,-1!" & set "LINE=!LINE:\\=\!" & (echo !LINE!)>"$(@:.obj=.line)" & set "MATCH=" & findstr /B /I /C:"!PFX_SRC!" "$(subst /,\,$(@:.obj=.line))" >nul && (set "MATCH=1") & findstr /B /I /C:"!PFX_INC!" "$(subst /,\,$(@:.obj=.line))" >nul && (set "MATCH=1") & if defined MATCH (echo $@: !LINE!>>"$(@:.obj=.d)")) & del "$(subst /,\,$(@:.obj=.line))")
endef

# ------------------------------------------------------------------------------
# Phony targets
# ------------------------------------------------------------------------------

.PHONY: help all build-x86 build-x64 _build test coverage _coverage _coverage-check clean

help:
	@echo Targets:
	@echo   build-x64   build build/x64/restifycapl-x64.dll
	@echo   build-x86   build build/x86/restifycapl-x86.dll
	@echo   test        build and run the tests, ARCH=x64 or ARCH=x86, default x64
	@echo   coverage    build and run the tests under OpenCppCoverage, ARCH=x64 or ARCH=x86, default x64
	@echo   all         build-x86 and build-x64
	@echo   clean       remove build/ only, provisioning output is kept
	@echo   help        show this list

all: build-x86 build-x64

# Thin wrappers: a recursive make re-evaluates the file with ARCH bound, so
# both targets share one recipe.
build-x86:
	@$(MAKE) --no-print-directory _build ARCH=x86

build-x64:
	@$(MAKE) --no-print-directory _build ARCH=x64

_build: $(DLL)
	@echo Built $(DLL) (ARCH=$(ARCH), version $(VER_MAJOR).$(VER_MINOR).$(VER_BUILD).$(VER_REV) / $(GIT_DESCRIBE))

$(DLL): $(OBJS) $(VERSION_RES) $(DEF_FILE)
	link.exe /nologo /DLL /MACHINE:$(MACHINE) /VERSION:$(VER_MAJOR).$(VER_MINOR) /DEF:$(DEF_FILE) /OUT:"$@" $(OBJS) $(VERSION_RES) /LIBPATH:$(LIBDIR) $(LIBS)

# `make -n` prints one extra "process_begin: CreateProcess(NULL, "", ...) failed"
# line: GNU Make 3.81 on Windows replays the cmd.exe call of LAST_TAG's
# $(shell ... 2>NUL) under -n. Harmless: real runs and exit codes are unaffected.
# Do not change the $(shell ...) calls to hide it; versioning depends on them.
$(VERSION_RES): $(VERSION_RC)
	@if not exist "$(BUILDDIR)" mkdir "$(BUILDDIR)"
	rc.exe /nologo /D VER_MAJOR=$(VER_MAJOR) /D VER_MINOR=$(VER_MINOR) /D VER_BUILD=$(VER_BUILD) /D VER_REV=$(VER_REV) /D VER_STRING="\"$(GIT_DESCRIBE)\"" /I include /fo "$@" "$<"

$(BUILDDIR)/obj/%.obj: src/%.cpp
	@if not exist "$(dir $@)" mkdir "$(dir $@)"
	cl.exe $(CXXFLAGS) /sourceDependencies "$(@:.obj=.d.json)" /Fo"$@" "$<"
	$(GEN_DEPFILE)

# ------------------------------------------------------------------------------
# test and coverage -- the GoogleTest suite, built from the logic sources
# only (src/module is CANoe export glue and is not linked).
# ------------------------------------------------------------------------------

TEST_SRC_DIRS    := src/core src/http src/registry src/mapping
TEST_LOGIC_SRCS  := $(wildcard $(addsuffix /*.cpp,$(TEST_SRC_DIRS)))
TEST_CASE_SRCS   := $(wildcard tests/core/*.cpp tests/http/*.cpp tests/mapping/*.cpp)

# `make coverage` re-invokes make with COVERAGE=1, which switches the output
# directory and adds debug information through the same rules as `make test`.
ifeq ($(COVERAGE),1)
  TEST_BUILDDIR      := build/coverage/$(ARCH)
  TEST_COMPILE_DEBUG := /Zi /FS /Fd$(TEST_BUILDDIR)/vc.pdb
  TEST_LINK_DEBUG    := /DEBUG
else
  TEST_BUILDDIR      := build/test/$(ARCH)
endif
TEST_LOGIC_OBJS  := $(patsubst src/%.cpp,$(TEST_BUILDDIR)/obj/src/%.obj,$(TEST_LOGIC_SRCS))
TEST_CASE_OBJS   := $(patsubst tests/%.cpp,$(TEST_BUILDDIR)/obj/tests/%.obj,$(TEST_CASE_SRCS))
TEST_OBJS        := $(TEST_LOGIC_OBJS) $(TEST_CASE_OBJS)

-include $(wildcard $(TEST_BUILDDIR)/obj/src/*/*.d $(TEST_BUILDDIR)/obj/tests/*/*.d)

TEST_INCLUDES := /I include /I include/vendor /I src
TEST_CXXFLAGS := /nologo /c /std:c++17 /EHsc /MT /W4 $(TEST_INCLUDES) $(CURL_DEFINES)$(if $(TEST_COMPILE_DEBUG), $(TEST_COMPILE_DEBUG))
TEST_LIBS     := gtest.lib gtest_main.lib $(LIBS)
TEST_EXE      := $(TEST_BUILDDIR)/restifycapl-tests.exe

test: $(TEST_EXE)
	"$(TEST_EXE)"

OPENCPPCOVERAGE ?= C:/Program Files/OpenCppCoverage/OpenCppCoverage.exe
COVERAGE_DIR    := build/coverage/$(ARCH)

coverage:
	@$(MAKE) --no-print-directory _coverage COVERAGE=1 ARCH=$(ARCH)

_coverage-check:
	@if not exist "$(OPENCPPCOVERAGE)" (echo OpenCppCoverage not found at $(OPENCPPCOVERAGE). Run scripts\setup-dev-env.ps1 to install it. 1>&2 & exit /b 1)

# The tool writes LastCoverageResults.log into its working directory, so it
# runs from the coverage directory; %CD% is expanded before the cd.
_coverage: _coverage-check $(TEST_EXE)
	cd /d "$(subst /,\,$(COVERAGE_DIR))" && "$(OPENCPPCOVERAGE)" --sources "%CD%\src" --excluded_sources "%CD%\tests" --excluded_sources "%CD%\include\vendor" --export_type html:"%CD%\$(subst /,\,$(COVERAGE_DIR))\report" --export_type cobertura:"%CD%\$(subst /,\,$(COVERAGE_DIR))\report\cobertura.xml" -- "%CD%\$(subst /,\,$(TEST_EXE))"

# Editing trap: keep /SUBSYSTEM:CONSOLE. main() comes only from gtest_main.lib,
# and without the flag the link fails with LNK1561.
$(TEST_EXE): $(TEST_OBJS)
	link.exe /nologo /SUBSYSTEM:CONSOLE /MACHINE:$(MACHINE)$(if $(TEST_LINK_DEBUG), $(TEST_LINK_DEBUG)) /OUT:"$@" $(TEST_OBJS) /LIBPATH:$(GTESTDIR) /LIBPATH:$(LIBDIR) $(TEST_LIBS)

$(TEST_BUILDDIR)/obj/src/%.obj: src/%.cpp
	@if not exist "$(dir $@)" mkdir "$(dir $@)"
	cl.exe $(TEST_CXXFLAGS) /sourceDependencies "$(@:.obj=.d.json)" /Fo"$@" "$<"
	$(GEN_DEPFILE)

$(TEST_BUILDDIR)/obj/tests/%.obj: tests/%.cpp
	@if not exist "$(dir $@)" mkdir "$(dir $@)"
	cl.exe $(TEST_CXXFLAGS) /sourceDependencies "$(@:.obj=.d.json)" /Fo"$@" "$<"
	$(GEN_DEPFILE)

# ------------------------------------------------------------------------------
# clean -- removes build/, which holds all build output and intermediates.
# Provisioning output (lib/, vcpkg_installed-*/, include/vendor/curl/,
# include/vendor/gtest/) is kept.
# ------------------------------------------------------------------------------

.PHONY: clean
clean:
	@if exist build rmdir /s /q build
