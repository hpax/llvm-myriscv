# Copyright (C) 2026 H. Peter Anvin <hpa@zytor.com>
#
# RUN: llvm-mc -triple=riscv32 -mcpu=myriscv -show-encoding < %s \
# RUN:   | FileCheck %s --check-prefixes=INST,ENC
# RUN: llvm-mc -triple=riscv32 -mcpu=myriscv -filetype=obj < %s \
# RUN:   | llvm-objdump -d --mattr=+xpaimy --no-print-imm-hex - \
# RUN:   | FileCheck %s --check-prefix=DIS
# RUN: not llvm-mc -triple=riscv32 -show-encoding < %s 2>&1 \
# RUN:   | FileCheck %s --check-prefix=ERR
# RUN: not llvm-mc -triple=riscv32 -mattr=+f,+xpaimy -show-encoding < %s 2>&1 \
# RUN:   | FileCheck %s --check-prefix=FERR

pa.beq.pt a0, a1, 8
# INST: pa.beq.pt a0, a1, 8
# ENC-SAME: encoding: [0x43,0x04,0xb5,0x00]
# DIS: pa.beq.pt a0, a1,
# ERR: error: instruction requires the following: 'Xpaimy'
# FERR: error: instruction requires the following: 'Xpaimy' without 'F'
pa.beq.pn a0, a1, 8
# INST: pa.beq.pn a0, a1, 8
# ENC-SAME: encoding: [0x47,0x04,0xb5,0x00]
# DIS: pa.beq.pn a0, a1,
pa.bne.pt a0, a1, 8
# INST: pa.bne.pt a0, a1, 8
# ENC-SAME: encoding: [0x43,0x14,0xb5,0x00]
# DIS: pa.bne.pt a0, a1,
pa.bne.pn a0, a1, 8
# INST: pa.bne.pn a0, a1, 8
# ENC-SAME: encoding: [0x47,0x14,0xb5,0x00]
# DIS: pa.bne.pn a0, a1,
pa.baeqz.pt a0, a1, 8
# INST: pa.baeqz.pt a0, a1, 8
# ENC-SAME: encoding: [0x43,0x24,0xb5,0x00]
# DIS: pa.baeqz.pt a0, a1,
pa.baeqz.pn a0, a1, 8
# INST: pa.baeqz.pn a0, a1, 8
# ENC-SAME: encoding: [0x47,0x24,0xb5,0x00]
# DIS: pa.baeqz.pn a0, a1,
pa.banez.pt a0, a1, 8
# INST: pa.banez.pt a0, a1, 8
# ENC-SAME: encoding: [0x43,0x34,0xb5,0x00]
# DIS: pa.banez.pt a0, a1,
pa.banez.pn a0, a1, 8
# INST: pa.banez.pn a0, a1, 8
# ENC-SAME: encoding: [0x47,0x34,0xb5,0x00]
# DIS: pa.banez.pn a0, a1,
pa.blt.pt a0, a1, 8
# INST: pa.blt.pt a0, a1, 8
# ENC-SAME: encoding: [0x43,0x44,0xb5,0x00]
# DIS: pa.blt.pt a0, a1,
pa.blt.pn a0, a1, 8
# INST: pa.blt.pn a0, a1, 8
# ENC-SAME: encoding: [0x47,0x44,0xb5,0x00]
# DIS: pa.blt.pn a0, a1,
pa.bge.pt a0, a1, 8
# INST: pa.bge.pt a0, a1, 8
# ENC-SAME: encoding: [0x43,0x54,0xb5,0x00]
# DIS: pa.bge.pt a0, a1,
pa.bge.pn a0, a1, 8
# INST: pa.bge.pn a0, a1, 8
# ENC-SAME: encoding: [0x47,0x54,0xb5,0x00]
# DIS: pa.bge.pn a0, a1,
pa.bltu.pt a0, a1, 8
# INST: pa.bltu.pt a0, a1, 8
# ENC-SAME: encoding: [0x43,0x64,0xb5,0x00]
# DIS: pa.bltu.pt a0, a1,
pa.bltu.pn a0, a1, 8
# INST: pa.bltu.pn a0, a1, 8
# ENC-SAME: encoding: [0x47,0x64,0xb5,0x00]
# DIS: pa.bltu.pn a0, a1,
pa.bgeu.pt a0, a1, 8
# INST: pa.bgeu.pt a0, a1, 8
# ENC-SAME: encoding: [0x43,0x74,0xb5,0x00]
# DIS: pa.bgeu.pt a0, a1,
pa.bgeu.pn a0, a1, 8
# INST: pa.bgeu.pn a0, a1, 8
# ENC-SAME: encoding: [0x47,0x74,0xb5,0x00]
# DIS: pa.bgeu.pn a0, a1,
