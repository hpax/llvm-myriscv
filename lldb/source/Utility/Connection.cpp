//===-- Connection.cpp ----------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "lldb/Utility/Connection.h"
#include "lldb/Utility/Status.h"

using namespace lldb_private;

Connection::~Connection() = default;

Status Connection::SendBreak() {
  return Status::FromErrorString("serial BREAK is not supported");
}
