//===-- ConnectionFileDescriptorTest.cpp ----------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (C) 2026 H. Peter Anvin <hpa@zytor.com>
//
//===----------------------------------------------------------------------===//

#include "TestingSupport/Host/SocketTestUtilities.h"
#include "TestingSupport/SubsystemRAII.h"
#include "lldb/Host/Config.h"
#include "lldb/Host/FileSystem.h"
#include "lldb/Host/PseudoTerminal.h"
#include "lldb/Host/posix/ConnectionFileDescriptorPosix.h"
#include "lldb/Utility/Status.h"
#include "lldb/Utility/UriParser.h"
#include "llvm/Testing/Support/Error.h"
#include "gtest/gtest.h"

using namespace lldb_private;

class ConnectionFileDescriptorTest : public testing::Test {
public:
  SubsystemRAII<Socket> subsystems;

  void TestGetURI(std::string ip) {
    std::unique_ptr<TCPSocket> socket_a_up;
    std::unique_ptr<TCPSocket> socket_b_up;
    CreateTCPConnectedSockets(ip, &socket_a_up, &socket_b_up);
    uint16_t socket_a_remote_port = socket_a_up->GetRemotePortNumber();
    ConnectionFileDescriptor connection_file_descriptor(std::move(socket_a_up));

    std::string uri(connection_file_descriptor.GetURI());
    EXPECT_EQ((URI{"connect", ip, socket_a_remote_port, "/"}),
              *URI::Parse(uri));
  }
};

TEST_F(ConnectionFileDescriptorTest, TCPGetURIv4) {
  if (!HostSupportsIPv4())
    return;
  TestGetURI("127.0.0.1");
}

TEST_F(ConnectionFileDescriptorTest, TCPGetURIv6) {
  if (!HostSupportsIPv6())
    return;
  TestGetURI("::1");
}

#if LLDB_ENABLE_POSIX
TEST(ConnectionFileDescriptorSerialTest, SendBreak) {
  SubsystemRAII<FileSystem> subsystems;
  PseudoTerminal pty;
  ASSERT_THAT_ERROR(pty.OpenFirstAvailablePrimary(O_RDWR | O_NOCTTY),
                    llvm::Succeeded());
  ASSERT_THAT_ERROR(pty.OpenSecondary(O_RDWR | O_NOCTTY), llvm::Succeeded());
  ConnectionFileDescriptor connection(pty.GetSecondaryFileDescriptor(), false);
  EXPECT_TRUE(connection.SendBreak().Success());
}
#endif
