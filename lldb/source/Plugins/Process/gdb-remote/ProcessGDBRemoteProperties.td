include "../../../../include/lldb/Core/PropertiesBase.td"

let Definition = "processgdbremote", Path = "plugin.process.gdb-remote" in {
  def PacketTimeout: Property<"packet-timeout", "UInt64">,
    Global,
#ifdef LLDB_SANITIZED
    DefaultUnsignedValue<60>,
#else
    DefaultUnsignedValue<5>,
#endif
    Desc<"Specify the default packet timeout in seconds.">;
  def InterruptSequence: Property<"interrupt-sequence", "Enum">,
    Global,
    DefaultEnumValue<"static_cast<uint64_t>(InterruptSequence::CtrlC)">,
    EnumValues<"OptionEnumValues(g_interrupt_sequence_values)">,
    Desc<"Sequence used to interrupt a running remote target: Ctrl-C, BREAK, or BREAK-g. BREAK requires a serial terminal.">;
  def InterruptOnConnect: Property<"interrupt-on-connect", "Boolean">,
    Global,
    DefaultFalse,
    Desc<"Send the configured interrupt sequence before the remote handshake and wait up to packet-timeout for an initial stop reply.">;
  def TargetDefinitionFile: Property<"target-definition-file", "FileSpec">,
    Global,
    DefaultStringValue<"">,
    Desc<"The file that provides the description for remote target registers.">;
  def UseSVR4: Property<"use-libraries-svr4", "Boolean">,
    Global,
    DefaultTrue,
    Desc<"If true, the libraries-svr4 feature will be used to get a hold of the process's loaded modules. This setting is only effective if lldb was build with xml support.">;
  def UseGPacketForReading: Property<"use-g-packet-for-reading", "Boolean">,
    Global,
    DefaultFalse,
    Desc<"Specify if the server should use 'g' packets to read registers.">;
  def PacketTestDelay
      : Property<"packet-test-delay", "UInt64">,
        Global,
        DefaultUnsignedValue<0>,
        Desc<"Specify an artificial delay in milliseconds inserted before "
             "sending each packet, for testing purposes.">;
}
