# Copyright (C) 2026 H. Peter Anvin <hpa@zytor.com>
# REQUIRES: riscv
# RUN: split-file %s %t
# RUN: llvm-mc -filetype=obj -triple=riscv32 -mattr=+xpaimy %t/start.s -o %t.start.o
# RUN: llvm-mc -filetype=obj -triple=riscv32 -mattr=+xpaimy %t/target.s -o %t.target.o
# RUN: llvm-readobj -r %t.start.o | FileCheck %s --check-prefix=RELOC
# RUN: ld.lld -Ttext=0x10000 %t.start.o %t.target.o -o %t.exe
# RUN: llvm-objdump -d --no-show-raw-insn --mattr=+xpaimy %t.exe | FileCheck %s

# RELOC: R_RISCV_CUSTOM219 target 0x1
# CHECK:      <_start>:
# CHECK-NEXT: pa.lai a0, 0x10005
# CHECK:      <target>:
# CHECK-NEXT: nop

#--- start.s
.attribute arch, "rv32i2p1_xpaimy1p0"
.globl _start
_start:
  pa.lai a0, target+1

#--- target.s
.attribute arch, "rv32i2p1_xpaimy1p0"
.globl target
target:
  nop
