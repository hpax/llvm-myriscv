; Copyright (C) 2026 H. Peter Anvin <hpa@zytor.com>
; RUN: llc -mtriple=riscv32 -mattr=+xpaimy -verify-machineinstrs < %s | FileCheck %s
; RUN: llc -mtriple=riscv64 -mattr=+xpaimy -relocation-model=pic -verify-machineinstrs < %s | FileCheck %s
; RUN: llc -mtriple=riscv32 -mattr=+xpaimy,+relax -filetype=obj < %s -o %t
; RUN: llvm-readobj --sections --relocations %t | FileCheck %s --check-prefix=OBJ
; RUN: opt -passes=globaldce -S %s | FileCheck %s --check-prefix=LIVE
; RUN: opt -passes='default<O2>' -S %s | FileCheck %s --check-prefix=LIVE

@message = internal constant [7 x i8] c"failed\00"
; LIVE: @message = internal constant
; LIVE-NOT: @dead_message
@dead_message = internal constant i8 0
@mutable_message = internal global i32 0

declare void @llvm.riscv.pa.trapn.context(i32 immarg, ptr)
declare void @callee()

define internal void @dead() {
  call void @llvm.riscv.pa.trapn.context(i32 1, ptr @dead_message)
  ret void
}

define void @mutable_context(i32 %value) {
; LIVE-LABEL: define void @mutable_context(
; LIVE: store i32 %value, ptr @mutable_message
; LIVE: call void @llvm.riscv.pa.trapn.context
  store i32 %value, ptr @mutable_message
  call void @llvm.riscv.pa.trapn.context(i32 4, ptr @mutable_message)
  ret void
}

define void @context() section ".text.assert" {
; CHECK-LABEL: {{^}}context:
; CHECK-NOT: lai
; CHECK-NOT: lui
; CHECK-NOT: auipc
; CHECK: [[TRAP:.Lctrap[0-9]+]]:
; CHECK-NEXT: pa.trapeq 7, zero, zero
; CHECK: .section .ctrap.7.text.assert,"a",@progbits
; CHECK: .p2align 2
; CHECK: [[ENTRY:.Ltmp[0-9]+]]:
; CHECK-NEXT: .word [[TRAP]]-[[ENTRY]]
; CHECK: [[TARGET:.Ltmp[0-9]+]]:
; CHECK-NEXT: .word message-[[TARGET]]
  call void @llvm.riscv.pa.trapn.context(i32 7, ptr @message)
  ret void
}

define void @conditional(i32 %x) {
; CHECK-LABEL: conditional:
; CHECK: [[COND:.Lctrap[0-9]+]]:
; CHECK-NEXT: pa.trapne 2, a0, zero
; CHECK: .section .ctrap.2.text,"a",@progbits
; CHECK: .word [[COND]]-
  %test = icmp ne i32 %x, 0
  br i1 %test, label %trap, label %done, !prof !1
trap:
  call void @llvm.riscv.pa.trapn.context(i32 2, ptr @message) noreturn
  unreachable
done:
  ret void
}

define void @conditional_unsigned(i32 %x, i32 %y) {
; CHECK-LABEL: conditional_unsigned:
; CHECK: pa.trapltu 5, a0, a1
; CHECK: .section .ctrap.5.text,"a",@progbits
  %test = icmp ult i32 %x, %y
  br i1 %test, label %trap, label %done, !prof !1
trap:
  call void @llvm.riscv.pa.trapn.context(i32 5, ptr @message) noreturn
  unreachable
done:
  ret void
}

define void @after_call() {
; CHECK-LABEL: after_call:
; CHECK: call callee
; CHECK: [[AFTER:.Lctrap[0-9]+]]:
; CHECK-NEXT: pa.trapeq 6, zero, zero
; CHECK: .section .ctrap.6.text,"a",@progbits
; CHECK: .word [[AFTER]]-
  call void @callee()
  call void @llvm.riscv.pa.trapn.context(i32 6, ptr @message)
  ret void
}

$grouped = comdat any
define linkonce_odr void @grouped() comdat {
; CHECK-LABEL: grouped:
; CHECK: .section .ctrap.3.text.grouped,"aG",@progbits,grouped,comdat
  call void @llvm.riscv.pa.trapn.context(i32 3, ptr @message)
  ret void
}

; OBJ: Name: .ctrap.7.text.assert
; OBJ: Type: SHT_PROGBITS
; OBJ: Flags [
; OBJ-NEXT: SHF_ALLOC
; OBJ-NEXT: ]
; OBJ: Size: 8
; OBJ: AddressAlignment: 4
; OBJ: Section {{.*}} .rela.ctrap.7.text.assert
; OBJ: 0x0 R_RISCV_ADD32 .L{{[0-9]+}}
; OBJ-NEXT: 0x0 R_RISCV_SUB32 .L{{[0-9]+}}
; OBJ-NEXT: 0x4 R_RISCV_ADD32 message
; OBJ-NEXT: 0x4 R_RISCV_SUB32 .L{{[0-9]+}}

!1 = !{!"branch_weights", i32 1, i32 1000}
