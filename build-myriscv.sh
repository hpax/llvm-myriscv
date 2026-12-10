#!/usr/bin/env bash
# Copyright (C) 2026 H. Peter Anvin <hpa@zytor.com>
#
# Configure, build, and install the native MyRISCV LLVM toolchain.

set -euo pipefail

REPOSITORY_DIR="${REPOSITORY_DIR:-$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)}"
BUILD_DIR="${BUILD_DIR:-${REPOSITORY_DIR}/../build}"
INSTALL_PREFIX="${INSTALL_PREFIX:-/opt/riscv/my}"
BUILD_TYPE="${BUILD_TYPE:-Release}"
JOBS="${JOBS:-16}"
INSTALL="${INSTALL:-1}"

triple=riscv32-myriscv-elf

# Flags are selected for MCU single-binary applications
declare -a flags=(-target "$triple" -mcpu=myriscv
		  -menable-experimental-extensions
		  -O2 -glldb
		  -ftls-model=local-exec
		  -fno-math-errno -fno-trapping-math
		  -ffine-grained-bitfield-accesses
		  -fno-pic -fno-pie
		  -fshort-enums -fshort-wchar
		  -ffunction-sections -fdata-sections
		  -fno-exceptions
		  -falign-functions=4 -fpreferred-function-alignment=4
		  -falign-loops=4
		  -fdirect-access-external-data)

cmake -S "${REPOSITORY_DIR}/llvm" -B "${BUILD_DIR}" -G Ninja \
  -DCMAKE_BUILD_TYPE="${BUILD_TYPE}" \
  -DCMAKE_INSTALL_PREFIX="${INSTALL_PREFIX}" \
  -DLLVM_DEFAULT_TARGET_TRIPLE="$triple" \
  -DLLVM_ENABLE_ASSERTIONS=ON \
  -DLLVM_ENABLE_PROJECTS='clang;lld;lldb' \
  -DLLVM_ENABLE_RUNTIMES='compiler-rt' \
  -DLLVM_TARGETS_TO_BUILD='RISCV;Native' \
  -DLLVM_BUILD_TOOLS=ON \
  -DLLVM_USE_SPLIT_DWARF=ON \
  -DLLVM_INSTALL_BINUTILS_SYMLINKS=ON \
  -DBUILD_SHARED_LIBS=ON \
  -DCOMPILER_RT_BUILD_BUILTINS=ON \
  -DCOMPILER_RT_BUILD_SANITIZERS=OFF \
  -DCOMPILER_RT_BUILD_XRAY=OFF \
  -DCOMPILER_RT_BUILD_LIBFUZZER=OFF \
  -DCOMPILER_RT_BUILD_PROFILE=OFF \
  -DCOMPILER_RT_DEFAULT_TARGET_ONLY=ON \
  -DCOMPILER_RT_BAREMETAL_BUILD=ON \
  -DRUNTIMES_builtin_COMPILER_FLAGS="${flags[*]}"

cmake --build "${BUILD_DIR}" --parallel "${JOBS}"

case "$INSTALL" in
    [Yy]* | [Tt]* | [Oo][Nn] | [1-9]*)
	cmake --install "${BUILD_DIR}" ;;
    *)
esac
