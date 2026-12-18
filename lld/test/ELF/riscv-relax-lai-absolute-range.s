# Copyright (C) 2026 H. Peter Anvin <hpa@zytor.com>
# REQUIRES: riscv
# RUN: split-file %s %t
# RUN: llvm-mc -filetype=obj -triple=riscv32 -mattr=+relax,+xpaimy %t/a.s -o %t.o
# RUN: ld.lld -T %t/link.ld %t.o -o %t.exe
# RUN: llvm-objdump -d --no-show-raw-insn -M no-aliases --mattr=+xpaimy %t.exe | FileCheck %s

# CHECK-LABEL: <_start>:
# CHECK-NEXT: pa.lai a0, 0x2fffff
# CHECK-LABEL: <positive_out>:
# CHECK-NEXT: lui a1,
# CHECK-NEXT: addi a1, a1,
# CHECK-LABEL: <negative_in>:
# CHECK-NEXT: pa.lai a2, 0x10000c
# CHECK-LABEL: <negative_out>:
# CHECK-NEXT: lui a3,
# CHECK-NEXT: addi a3, a3,

#--- a.s
.attribute arch, "rv32i2p1_xpaimy1p0"
.globl _start, positive_out, negative_in, negative_out
_start:
  lui a0, %hi(pos_max)
  addi a0, a0, %lo(pos_max)
positive_out:
  lui a1, %hi(pos_out)
  addi a1, a1, %lo(pos_out)
negative_in:
  lui a2, %hi(neg_min)
  addi a2, a2, %lo(neg_min)
negative_out:
  lui a3, %hi(neg_out)
  addi a3, a3, %lo(neg_out)
  ret

#--- link.ld
SECTIONS {
  .text 0x200000 : { *(.text) }
  pos_max = 0x2fffff;
  pos_out = 0x300004;
  neg_min = 0x10000c;
  neg_out = 0xfffff;
}
