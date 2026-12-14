// Copyright (C) 2026 H. Peter Anvin <hpa@zytor.com>
// RUN: %clang_cc1 -triple riscv32 -target-feature +xpaimy -fsyntax-only -verify %s
// RUN: %clang_cc1 -triple riscv64 -target-feature +xpaimy -fsyntax-only -verify %s
// RUN: %clang_cc1 -triple riscv64 -target-feature +xpaimy -x c++ -std=c++17 -fsyntax-only -verify %s

static const char message[] = "assertion failed";

void invalid(unsigned n, const void *p) {
  __riscv_pa_trapn(n); // expected-error {{must be a constant integer}}
  __riscv_pa_trapn(32); // expected-error {{outside the valid range}}
  __riscv_pa_trapn_context(0, p); // expected-error {{trap context argument must be a constant pointer}}
}

void valid(void) {
  __riscv_pa_trapn_context(31, message + 1);
}

void builtin_alias(const void *p) {
  __builtin_riscv_pa_trapn_context(0, p); // expected-error {{trap context argument must be a constant pointer}}
}

void literal(void) {
  __riscv_pa_trapn_context(1, "literal");
}

void null_pointer(void) {
  __riscv_pa_trapn_context(2, (const void *)0);
}

#ifdef __cplusplus
void constexpr_pointer(void) {
  constexpr const void *p = message;
  __riscv_pa_trapn_context(3, p);
}
#endif
