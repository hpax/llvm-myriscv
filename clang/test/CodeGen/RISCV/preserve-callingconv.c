// Copyright (C) 2026 H. Peter Anvin <hpa@zytor.com>
// RUN: %clang_cc1 -triple riscv32 -Werror -emit-llvm -o - %s | FileCheck %s
// RUN: %clang_cc1 -triple riscv64 -Werror -emit-llvm -o - %s | FileCheck %s

__attribute__((preserve_most)) int most(int);
__attribute__((preserve_all)) int all(int);
__attribute__((preserve_all)) int all_varargs(int, ...);

// CHECK-LABEL: define{{.*}} preserve_mostcc {{(signext )?}}i32 @call_most(
__attribute__((preserve_most)) int call_most(int x) {
  // CHECK: call preserve_mostcc {{(signext )?}}i32 @most(
  return most(x);
}

// CHECK-LABEL: define{{.*}} preserve_allcc {{(signext )?}}i32 @call_all(
__attribute__((preserve_all)) int call_all(int x) {
  // CHECK: call preserve_allcc {{(signext )?}}i32 @all(
  return all(x);
}

// CHECK-LABEL: define{{.*}} i32 @call_indirect(
int call_indirect(int (__attribute__((preserve_all)) *fn)(int), int x) {
  // CHECK: call preserve_allcc {{(signext )?}}i32 %{{.*}}(
  return fn(x);
}

// CHECK-LABEL: define{{.*}} i32 @call_varargs(
int call_varargs(int x) {
  // CHECK: call preserve_allcc {{.*}}@all_varargs(
  return all_varargs(1, x);
}
