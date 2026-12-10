# Copyright (C) 2026 H. Peter Anvin <hpa@zytor.com>
#
# RUN: split-file %s %t
# RUN: llvm-mc --verify -triple=riscv32 -mattr=+xpaimy,+zicbom %t/offset.s
# RUN: llvm-mc --verify -triple=riscv32 -mattr=+zicbom %t/feature.s

#--- offset.s
pa.cbo.clean -2049(a0) # expected-error {{immediate must be an integer in the range [-2048, 2047]}}
pa.cbo.flush 2048(a0) # expected-error {{immediate must be an integer in the range [-2048, 2047]}}
cbo.inval 1(a0) # expected-error {{optional integer offset must be 0}}

#--- feature.s
pa.cbo.inval 1(a0) # expected-error {{instruction requires the following: 'Xpaimy' (MyRISCV nonprivileged extensions)}}
