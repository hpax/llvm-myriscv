// Copyright (C) 2026 H. Peter Anvin <hpa@zytor.com>
// RUN: %clang_cc1 -triple riscv32 -target-feature +xpaimy -emit-llvm -o - %s | FileCheck %s --check-prefix=IR
// RUN: %clang_cc1 -triple riscv64 -target-feature +xpaimy -emit-llvm -o - %s | FileCheck %s --check-prefix=IR
// RUN: %clang_cc1 -triple riscv32 -target-feature +xpaimy -O2 -S -o - %s | FileCheck %s --check-prefix=ASM
// RUN: %clang_cc1 -triple riscv64 -target-feature +xpaimy -O0 -S -o - %s | FileCheck %s --check-prefix=O0

static const char message[] = "assertion failed";

void context(void) {
  // IR-LABEL: define{{.*}} @context(
  // IR: call void @llvm.riscv.pa.trapn.context(i32 7, ptr @message)
  // ASM-LABEL: context:
  // ASM-NOT: lai
  // ASM-NOT: lui
  // ASM-NOT: auipc
  // ASM: [[TRAP:.Lctrap[0-9]+]]:
  // ASM-NEXT: pa.trapeq 7, zero, zero
  // ASM: .section .ctrap.7.text,"a",@progbits
  // ASM: .word [[TRAP]]-
  // ASM: .word message-
  // O0-LABEL: context:
  // O0-NOT: lai
  // O0-NOT: lui
  // O0-NOT: auipc
  // O0: pa.trapeq 7, zero, zero
  // O0: .section .ctrap.7.text,"a",@progbits
  __riscv_pa_trapn_context(7, message);
}

void offset(void) {
  // IR-LABEL: define{{.*}} @offset(
  // IR: call void @llvm.riscv.pa.trapn.context(i32 31, ptr getelementptr (i8, ptr @message, i64 3))
  __builtin_riscv_pa_trapn_context(31, message + 3);
}

void conditional(int x) {
  // ASM-LABEL: conditional:
  // ASM: pa.trapne 2, a0, zero
  // ASM-NOT: bnez
  // ASM: .section .ctrap.2.text,"a",@progbits
  if (x)
    __riscv_pa_trapn_context(2, message);
}

void plain(void) {
  // IR-LABEL: define{{.*}} @plain(
  // IR: call void @llvm.riscv.myriscv.trap(i32 0)
  __builtin_riscv_pa_trapn(0);
}

void function_address(void) {
  // IR-LABEL: define{{.*}} @function_address(
  // IR: call void @llvm.riscv.pa.trapn.context(i32 4, ptr @context)
  __riscv_pa_trapn_context(4, (const void *)&context);
}
