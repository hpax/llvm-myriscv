# Copyright (C) 2026 H. Peter Anvin <hpa@zytor.com>
#
# RUN: llvm-mc -triple=riscv32 -mcpu=myriscv -show-encoding < %s \
# RUN:   | FileCheck %s --check-prefixes=PA,INST,ENC
# RUN: llvm-mc -triple=riscv32 -mattr=+xpaimy -filetype=obj < %s \
# RUN:   | llvm-objdump -d --mattr=+xpaimy,+zicbom --no-print-imm-hex - \
# RUN:   | FileCheck %s --check-prefixes=OBJ,INST
# RUN: llvm-mc -triple=riscv32 -mattr=+xpaimy -filetype=obj < %s \
# RUN:   | llvm-objdump -d --mattr=+xpaimy --no-print-imm-hex - \
# RUN:   | FileCheck %s --check-prefixes=PA,INST

pa.cbo.inval 63(a0)
# INST: pa.cbo.inval 63(a0)
# ENC-SAME: encoding: [0x8f,0x2f,0x05,0x02]
pa.cbo.clean -2048(a1)
# INST: pa.cbo.clean -2048(a1)
# ENC-SAME: encoding: [0x0f,0xa0,0x15,0x80]
pa.cbo.flush 2047(a2)
# INST: pa.cbo.flush 2047(a2)
# ENC-SAME: encoding: [0x8f,0x2f,0x26,0x7e]
pa.cbo.flush (a3)
# PA: pa.cbo.flush 0(a3)
# ENC-SAME: encoding: [0x0f,0xa0,0x26,0x00]
# OBJ: cbo.flush (a3)
