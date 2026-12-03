# Copyright (C) 2026 H. Peter Anvin <hpa@zytor.com>
# REQUIRES: riscv
# RUN: llvm-mc -filetype=obj -triple=riscv32 -mattr=+relax,+xpaimy %s -o %t.o
# RUN: ld.lld --relax-gp --defsym '__global_pointer$=0x10808' -Ttext=0x10000 %t.o -o %t
# RUN: llvm-objdump -d --no-show-raw-insn --mattr=+xpaimy %t | FileCheck %s

## Removing AUIPC moves the target out of gp range; LAI remains usable.
# CHECK:      <_start>:
# CHECK-NEXT: pa.lai a0, 0x10004
# CHECK:      <target>:
# CHECK-NEXT: ret

.attribute arch, "rv32i2p1_xpaimy1p0"
.globl _start
_start:
  lla a0, target
target:
  ret
