# Copyright (C) 2026 H. Peter Anvin <hpa@zytor.com>
# REQUIRES: riscv
# RUN: split-file %s %t
# RUN: llvm-mc -filetype=obj -triple=riscv32 -mattr=+relax,+xpaimy %t/a.s -o %t.o
# RUN: ld.lld --relax-gp -T %t/lds %t.o -o %t.gp
# RUN: ld.lld --no-relax-gp -T %t/lds %t.o -o %t.nogp
# RUN: llvm-objdump -d --no-show-raw-insn -M no-aliases --mattr=+xpaimy %t.gp | FileCheck %s --check-prefixes=COMMON,GP
# RUN: llvm-objdump -d --no-show-raw-insn -M no-aliases --mattr=+xpaimy %t.nogp | FileCheck %s --check-prefixes=COMMON,NOGP
# RUN: ld.lld --relax-gp --emit-relocs -T %t/lds %t.o -o %t.relocs
# RUN: llvm-objdump -d --no-show-raw-insn -M no-aliases --mattr=+xpaimy %t.relocs | FileCheck %s --check-prefixes=COMMON,GP

# COMMON-LABEL: <_start>:
# COMMON-NEXT: addi a0, zero, 0x400
# GP: addi a1, gp, -0x800
# NOGP: pa.lai a1,
# COMMON: pa.lai a2,
# COMMON-LABEL: <multiple>:
# COMMON-NEXT: auipc a3,
# COMMON-NEXT: addi a3, a3,
# COMMON-NEXT: lw a4,
# COMMON-LABEL: <multiple_relaxable>:
# COMMON-NEXT: auipc t0,
# COMMON-NEXT: addi t0, t0,
# COMMON-NEXT: lw t1,
# COMMON-LABEL: <wrong_high>:
# COMMON-NEXT: auipc a5,
# COMMON: auipc a6,
# COMMON-NEXT: addi a5, a5,

#--- a.s
.attribute arch, "rv32i2p1_xpaimy1p0"
.globl _start
_start:
  lla a0, low
  lla a1, near_gp
  lla a2, target
multiple:
  auipc a3, %pcrel_hi(target)
  addi a3, a3, %pcrel_lo(multiple)
  .option push
  .option norelax
  lw a4, %pcrel_lo(multiple)(a3)
  .option pop
multiple_relaxable:
  auipc t0, %pcrel_hi(target)
  addi t0, t0, %pcrel_lo(multiple_relaxable)
  lw t1, %pcrel_lo(multiple_relaxable)(t0)
wrong_high:
  auipc a5, %pcrel_hi(target)
other_high:
  auipc a6, %pcrel_hi(target)
  addi a5, a5, %pcrel_lo(wrong_high)
target:
  nop

#--- lds
SECTIONS {
  low = 0x400;
  near_gp = 0x10800;
  __global_pointer$ = 0x11000;
  .text 0x10000 : { *(.text) }
}
