# Copyright (C) 2026 H. Peter Anvin <hpa@zytor.com>
# REQUIRES: riscv
# RUN: split-file %s %t
# RUN: llvm-mc -filetype=obj -triple=riscv32 -mattr=+relax,+xpaimy -I %t %t/a32.s -o %t.rv32.o
# RUN: llvm-mc -filetype=obj -triple=riscv64 -mattr=+relax,+xpaimy -I %t %t/a64.s -o %t.rv64.o
# RUN: llvm-mc -filetype=obj -triple=riscv32 -mattr=+relax %t/base.s -o %t.base.o
# RUN: ld.lld --relax-gp -T %t/link.ld %t.rv32.o -o %t.rv32
# RUN: ld.lld --relax-gp -T %t/link.ld %t.rv64.o -o %t.rv64
# RUN: ld.lld --no-relax-gp -T %t/link.ld %t.rv32.o -o %t.nogp
# RUN: ld.lld --no-relax -T %t/link.ld %t.rv32.o -o %t.norelax
# RUN: ld.lld -T %t/link.ld %t.base.o -o %t.base
# RUN: ld.lld --relax-gp --emit-relocs -T %t/link.ld %t.rv32.o -o %t.relocs
# RUN: llvm-objdump -d --no-show-raw-insn -M no-aliases --mattr=+xpaimy %t.rv32 | FileCheck %s --check-prefixes=CHECK,GP
# RUN: llvm-objdump -d --no-show-raw-insn -M no-aliases --mattr=+xpaimy %t.rv64 | FileCheck %s --check-prefixes=CHECK,GP
# RUN: llvm-objdump -d --no-show-raw-insn -M no-aliases --mattr=+xpaimy %t.nogp | FileCheck %s --check-prefixes=CHECK,NOGP
# RUN: llvm-objdump -d --no-show-raw-insn -M no-aliases --mattr=+xpaimy %t.relocs | FileCheck %s --check-prefixes=CHECK,GP
# RUN: llvm-readelf -r %t.relocs | FileCheck %s --check-prefix=RELOC
# RUN: llvm-objdump -d --no-show-raw-insn -M no-aliases --mattr=+xpaimy %t.norelax | FileCheck %s --check-prefix=NORELAX
# RUN: llvm-objdump -d --no-show-raw-insn -M no-aliases %t.base | FileCheck %s --check-prefix=BASE

# CHECK-LABEL: <_start>:
# CHECK-NEXT: pa.lai a0, 0x10101
# CHECK-NEXT: addi a1, zero, 0x400
# GP-NEXT: addi a2, gp, -0x800
# NOGP-NEXT: pa.lai a2, 0x10800
# CHECK-LABEL: <wrong_symbol>:
# CHECK-NEXT: lui a3,
# CHECK-NEXT: addi a3, a3,
# CHECK-LABEL: <wrong_addend>:
# CHECK-NEXT: lui a4,
# CHECK-NEXT: addi a4, a4,
# CHECK-LABEL: <wrong_register>:
# CHECK-NEXT: lui a5,
# CHECK-NEXT: addi a6, a5,
# CHECK-LABEL: <load>:
# CHECK-NEXT: lui a7,
# CHECK-NEXT: lw a7,
# CHECK-LABEL: <no_low_relax>:
# CHECK-NEXT: lui t0,
# CHECK-NEXT: addi t0, t0,
# CHECK-LABEL: <entry_hi>:
# CHECK-NEXT: lui t1,
# CHECK-LABEL: <entry_lo>:
# CHECK-NEXT: addi t1, t1,
# CHECK-LABEL: <out_of_range>:
# CHECK-NEXT: lui t2,
# CHECK-NEXT: addi t2, t2,
# NORELAX-LABEL: <_start>:
# NORELAX-NEXT: lui a0,
# NORELAX-NEXT: addi a0, a0,
# BASE-LABEL: <_start>:
# BASE-NEXT: lui a0,
# BASE-NEXT: addi a0, a0,
# RELOC: R_RISCV_CUSTOM219 {{.*}} target + 1

#--- a32.s
.attribute arch, "rv32i2p1_xpaimy1p0"
.include "body.s"

#--- a64.s
.attribute arch, "rv64i2p1_xpaimy1p0"
.include "body.s"

#--- body.s
.globl _start
_start:
  lui a0, %hi(target+1)
  addi a0, a0, %lo(target+1)
  lui a1, %hi(low)
  addi a1, a1, %lo(low)
  lui a2, %hi(near_gp)
  addi a2, a2, %lo(near_gp)
wrong_symbol:
  lui a3, %hi(target)
  addi a3, a3, %lo(other)
wrong_addend:
  lui a4, %hi(target)
  addi a4, a4, %lo(target+1)
wrong_register:
  lui a5, %hi(target)
  addi a6, a5, %lo(target)
load:
  lui a7, %hi(target)
  lw a7, %lo(target)(a7)
no_low_relax:
  lui t0, %hi(target)
  .option push
  .option norelax
  addi t0, t0, %lo(target)
  .option pop
entry_hi:
  lui t1, %hi(target)
entry_lo:
  addi t1, t1, %lo(target)
out_of_range:
  lui t2, %hi(far)
  addi t2, t2, %lo(far)
  ret

#--- base.s
.globl _start
_start:
  lui a0, %hi(target)
  addi a0, a0, %lo(target)
target:
  nop

#--- link.ld
SECTIONS {
  low = 0x400;
  near_gp = 0x10800;
  __global_pointer$ = 0x11000;
  target = 0x10100;
  other = 0x10120;
  far = 0x200000;
  .text 0x10000 : { *(.text) }
}
