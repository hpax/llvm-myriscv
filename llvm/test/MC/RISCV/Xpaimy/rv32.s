# Copyright (C) 2026 H. Peter Anvin <hpa@zytor.com>
#
# RUN: llvm-mc -triple riscv32 -mattr=+xpaimy,+xpasmy -show-encoding < %s \
# RUN:   | FileCheck %s
# RUN: llvm-mc -triple riscv32 -mattr=+xpaimy,+xpasmy -filetype=obj < %s \
# RUN:   | llvm-objdump -d --mattr=+xpaimy,+xpasmy - | FileCheck %s --check-prefix=DIS
# RUN: llvm-mc -triple riscv32 -mattr=+xpaimy,+xpasmy -filetype=obj < %s \
# RUN:   | llvm-readobj -r - | FileCheck %s --check-prefix=RELOC

pa.sh1sub a0, a1, a2
# CHECK: pa.sh1sub a0, a1, a2 # encoding: [0x33,0xa5,0xc5,0x60]
pa.clo a0, a1
# CHECK: pa.clo a0, a1 # encoding: [0x13,0x95,0x05,0x61]
pa.sloi a0, a1, 3
# CHECK: pa.sloi a0, a1, 3 # encoding: [0x13,0x95,0x35,0x80]
pa.seq a0, a1, a2
# CHECK: pa.seq a0, a1, a2 # encoding: [0x33,0xa5,0xc5,0x40]
pa.baeqz a0, a1, 8
# CHECK: pa.baeqz a0, a1, 8 # encoding: [0x63,0x24,0xb5,0x00]
pa.extru a0, a1, a2, 4
# CHECK: pa.extru a0, a1, a2, 4 # encoding: [0x2b,0xd5,0xc5,0x08]
pa.extrui a0, a1, 3, 4
# CHECK: pa.extrui a0, a1, 3, 4 # encoding: [0x0b,0xd5,0x35,0x08]
pa.extrcs a0, a1, a2, 4
# CHECK: pa.extrcs a0, a1, a2, 4 # encoding: [0x2b,0xd5,0xc5,0xc8]
pa.zext a0, a1, a2
# CHECK: pa.zext a0, a1, a2 # encoding: [0x2b,0xf5,0xc5,0x00]
pa.csext a0, a1, a2
# CHECK: pa.csext a0, a1, a2 # encoding: [0x2b,0xf5,0xc5,0xc0]
pa.cneg a0, a1, a2
# CHECK: pa.cneg a0, a1, a2 # encoding: [0x2b,0xe5,0xc5,0x00]
pa.cnegi a0, a1, -1
# CHECK: pa.cnegi a0, a1, -1 # encoding: [0x0b,0xe5,0xf5,0xff]
pa.packb a0, a1, a2
# CHECK: pa.packb a0, a1, a2 # encoding: [0x33,0xe5,0xc5,0x08]
pa.trapeq 3, a0, a1
# CHECK: pa.trapeq 3, a0, a1 # encoding: [0xfb,0x01,0xb5,0x00]
pa.trapgeu 31, a0, a1
# CHECK: pa.trapgeu 31, a0, a1 # encoding: [0xfb,0x7f,0xb5,0x00]
pa.trapeqi 3, a0, -1
# CHECK: pa.trapeqi 3, a0, -1 # encoding: [0xdb,0x01,0xf5,0xff]
pa.trapgeui 31, a0, -1
# CHECK: pa.trapgeui 31, a0, -1 # encoding: [0xdb,0x7f,0xf5,0xff]
pa.shaddpc a0, a1, 2
# CHECK: pa.shaddpc a0, a1, 2 # encoding: [0x0b,0x95,0x25,0x20]
pa.shsubpc a0, a1, 2
# CHECK: pa.shsubpc a0, a1, 2 # encoding: [0x0b,0x95,0x25,0x60]
pa.lai a0, 2048
# CHECK: pa.lai a0, 2048 # encoding: [0x4b,0x05,0x10,0x00]
pa.lai a0, 2049
# CHECK: pa.lai a0, 2049 # encoding: [0x4f,0x05,0x10,0x00]
pa.lai a0, .Ltarget
# CHECK: pa.lai a0, .Ltarget # encoding: [0x4b'A',0x05'A',A,A]
# CHECK: fixup A - offset: 0, value: .Ltarget, kind: fixup_riscv_lai
  .space 8
.Ltarget:
pa.add.xu a0, a1, a2
# CHECK: pa.add.xu a0, a1, a2 # encoding: [0x2b,0x85,0xc5,0x00]
pa.add.xu a0, a1, -1
# CHECK: pa.add.xu a0, a1, -1 # encoding: [0x0b,0x85,0xf5,0xff]
pa.add.xc a0, a1, a2, 3
# CHECK: pa.add.xc a0, a1, a2, 3 # encoding: [0x2b,0x85,0xc5,0x86]
pa.add.ux a0, a1, a2
# CHECK: pa.add.ux a0, a1, a2 # encoding: [0x2b,0xa5,0xc5,0x00]
pa.sub.ux a0, a1, a2
# CHECK: pa.sub.ux a0, a1, a2 # encoding: [0x2b,0xa5,0xc5,0x40]
pa.add.cx a0, a1, a2, 3
# CHECK: pa.add.cx a0, a1, a2, 3 # encoding: [0x2b,0xa5,0xc5,0x86]
pa.sub.cx a0, a1, a2, 3
# CHECK: pa.sub.cx a0, a1, a2, 3 # encoding: [0x2b,0xa5,0xc5,0xc6]
pa.add.sc a0, a1, a2, 3
# CHECK: pa.add.sc a0, a1, a2, 3 # encoding: [0x2b,0xb5,0xc5,0x86]
pa.add.sm a0, a1, a2
# CHECK: pa.add.sm a0, a1, a2 # encoding: [0x2b,0xb5,0xc5,0x80]
pa.c.ecall
# CHECK: pa.c.ecall # encoding: [0x02,0x80]
pa.wfi a0, a1
# CHECK: pa.wfi a0, a1 # encoding: [0x73,0x85,0x55,0x10]
pa.wfi zero, zero
# CHECK: pa.wfi zero, zero # encoding: [0x73,0x00,0x50,0x10]

pa.slo a0, a1, 3
# CHECK: pa.sloi a0, a1, 3 # encoding: [0x13,0x95,0x35,0x80]
pa.sro a0, a1, 3
# CHECK: pa.sroi a0, a1, 3 # encoding: [0x13,0xd5,0x35,0x80]
pa.srcs a0, a1, 3
# CHECK: pa.srcsi a0, a1, 3 # encoding: [0x13,0xd5,0x35,0xc0]
pa.extru a0, a1, 3, 4
# CHECK: pa.extrui a0, a1, 3, 4 # encoding: [0x0b,0xd5,0x35,0x08]
pa.extrs a0, a1, 3, 4
# CHECK: pa.extrsi a0, a1, 3, 4 # encoding: [0x0b,0xd5,0x35,0x48]
pa.extro a0, a1, 3, 4
# CHECK: pa.extroi a0, a1, 3, 4 # encoding: [0x0b,0xd5,0x35,0x88]
pa.extrcs a0, a1, 3, 4
# CHECK: pa.extrcsi a0, a1, 3, 4 # encoding: [0x0b,0xd5,0x35,0xc8]
pa.zext a0, a1, 4
# CHECK: pa.extrui a0, a1, 0, 4 # encoding: [0x0b,0xd5,0x05,0x08]
pa.sext a0, a1, 4
# CHECK: pa.extrsi a0, a1, 0, 4 # encoding: [0x0b,0xd5,0x05,0x48]
pa.oext a0, a1, 4
# CHECK: pa.extroi a0, a1, 0, 4 # encoding: [0x0b,0xd5,0x05,0x88]
pa.csext a0, a1, 4
# CHECK: pa.extrcsi a0, a1, 0, 4 # encoding: [0x0b,0xd5,0x05,0xc8]
pa.zexti a0, a1, 4
# CHECK: pa.extrui a0, a1, 0, 4 # encoding: [0x0b,0xd5,0x05,0x08]
pa.sexti a0, a1, 4
# CHECK: pa.extrsi a0, a1, 0, 4 # encoding: [0x0b,0xd5,0x05,0x48]
pa.oexti a0, a1, 4
# CHECK: pa.extroi a0, a1, 0, 4 # encoding: [0x0b,0xd5,0x05,0x88]
pa.csexti a0, a1, 4
# CHECK: pa.extrcsi a0, a1, 0, 4 # encoding: [0x0b,0xd5,0x05,0xc8]
pa.cneg a0, a1, -1
# CHECK: pa.cnegi a0, a1, -1 # encoding: [0x0b,0xe5,0xf5,0xff]
pa.lai a0, .Lodd
# CHECK: pa.lai a0, .Lodd # encoding: [0x4b'A',0x05'A',A,A]
# CHECK: fixup A - offset: 0, value: .Lodd, kind: fixup_riscv_lai
.byte 0
.Lodd:
pa.lai a0, lai_external
# CHECK: pa.lai a0, lai_external # encoding: [0x4b'A',0x05'A',A,A]
# CHECK: fixup A - offset: 0, value: lai_external, kind: fixup_riscv_lai

# DIS: pa.sh1sub a0, a1, a2
# DIS: pa.clo a0, a1
# DIS: pa.seq a0, a1, a2
# DIS: pa.baeqz a0, a1
# DIS: pa.extru a0, a1, a2, 0x4
# DIS: pa.extrui a0, a1, 0x3, 0x4
# DIS: pa.cnegi a0, a1, -0x1
# DIS: pa.packb a0, a1, a2
# DIS: pa.trapeq 0x3, a0, a1
# DIS: pa.trapgeu 0x1f, a0, a1
# DIS: pa.trapeqi 0x3, a0, -0x1
# DIS: pa.trapgeui 0x1f, a0, -0x1
# DIS: pa.shaddpc a0, a1, 0x2
# DIS: pa.shsubpc a0, a1, 0x2
# DIS: pa.lai a0, 0x84c
# DIS: pa.lai a0, 0x851
# DIS: pa.lai a0, 0x60
# DIS: pa.add.xc a0, a1, a2, 0x3
# DIS: pa.add.ux a0, a1, a2
# DIS: pa.sub.ux a0, a1, a2
# DIS: pa.add.cx a0, a1, a2, 0x3
# DIS: pa.sub.cx a0, a1, a2, 0x3
# DIS: pa.add.sc a0, a1, a2, 0x3
# DIS: pa.c.ecall
# DIS: pa.wfi a0, a1
# DIS: pa.wfi zero, zero
# DIS: pa.sloi a0, a1, 0x3
# DIS: pa.sroi a0, a1, 0x3
# DIS: pa.srcsi a0, a1, 0x3
# DIS: pa.extrui a0, a1, 0x3, 0x4
# DIS: pa.extrsi a0, a1, 0x3, 0x4
# DIS: pa.extroi a0, a1, 0x3, 0x4
# DIS: pa.extrcsi a0, a1, 0x3, 0x4
# DIS: pa.extrui a0, a1, 0x0, 0x4
# DIS: pa.extrsi a0, a1, 0x0, 0x4
# DIS: pa.extroi a0, a1, 0x0, 0x4
# DIS: pa.extrcsi a0, a1, 0x0, 0x4
# DIS: pa.cnegi a0, a1, -0x1
# DIS: pa.lai a0, 0xd3

# RELOC: R_RISCV_CUSTOM219 lai_external 0x0
