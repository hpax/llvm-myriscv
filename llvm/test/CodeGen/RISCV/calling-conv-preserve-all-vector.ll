; Copyright (C) 2026 H. Peter Anvin <hpa@zytor.com>
; RUN: llc -mtriple=riscv64 -mattr=+v < %s | FileCheck %s

define preserve_allcc void @clobber_vectors() nounwind {
; CHECK-LABEL: clobber_vectors:
; CHECK-NOT: sp
; CHECK: #APP
; CHECK-NEXT: #NO_APP
; CHECK-NEXT: ret
  call void asm sideeffect "", "~{v0},~{v8},~{v24}"()
  ret void
}
