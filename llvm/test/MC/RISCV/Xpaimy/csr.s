# Copyright (C) 2026 H. Peter Anvin <hpa@zytor.com>
#
# RUN: llvm-mc -triple=riscv32 -mattr=+xpasmy,+xpaindcsr -show-encoding < %s \
# RUN:   | FileCheck %s --check-prefix=ENC
# RUN: llvm-mc -triple=riscv32 -mattr=+xpasmy,+xpaindcsr -filetype=obj < %s \
# RUN:   | llvm-objdump -d --mattr=+xpasmy,+xpaindcsr - \
# RUN:   | FileCheck %s --check-prefix=DIS

csrrw a0, pa.user_context, a1
# ENC: csrrw a0, pa.user_context, a1
# DIS: csrrw a0, pa.user_context, a1
csrrw a0, pa.cie, a1
# ENC: csrrw a0, pa.cie, a1
# DIS: csrrw a0, pa.cie, a1
csrrw a0, pa.sys_context, a1
# ENC: csrrw a0, pa.sys_context, a1
# DIS: csrrw a0, pa.sys_context, a1
csrrw a0, pa.ncontexts, a1
# ENC: csrrw a0, pa.ncontexts, a1
# DIS: csrrw a0, pa.ncontexts, a1
csrrw a0, pa.indirect_x0, a1
# ENC: csrrw a0, pa.indirect_x0, a1
# DIS: csrrw a0, pa.indirect_x0, a1
csrrw a0, pa.indirect_x31, a1
# ENC: csrrw a0, pa.indirect_x31, a1
# DIS: csrrw a0, pa.indirect_x31, a1
