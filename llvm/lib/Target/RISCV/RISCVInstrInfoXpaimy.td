//===-- RISCVInstrInfoXpaimy.td - MyRISCV instructions --------*- tablegen -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
// Copyright (C) 2026 H. Peter Anvin <hpa@zytor.com>
//
//===----------------------------------------------------------------------===//
//
// MyRISCV vendor instruction definitions.
//
//===----------------------------------------------------------------------===//

let hasSideEffects = 0, mayLoad = 0, mayStore = 0 in {
class MyRISCVCustomR<bits<7> funct7, bits<3> funct3, string mnemonic>
    : RVInstR<funct7, funct3, OPC_CUSTOM_1, (outs GPR:$rd),
              (ins GPR:$rs1, GPR:$rs2), mnemonic, "$rd, $rs1, $rs2"> {
  let DecoderNamespace = "MyRISCV";
}
class MyRISCVStdALURR<bits<7> funct7, bits<3> funct3, string mnemonic>
    : ALU_rr<funct7, funct3, mnemonic> {
  let DecoderNamespace = "MyRISCV";
}
class MyRISCVStdShift<bits<5> imm11_7, bits<3> funct3, string mnemonic>
    : Shift_ri<imm11_7, funct3, mnemonic> {
  let DecoderNamespace = "MyRISCV";
}
class MyRISCVStdUnary<bits<12> imm12, bits<3> funct3, string mnemonic>
    : Unary_r<imm12, funct3, mnemonic> {
  let DecoderNamespace = "MyRISCV";
}
class MyRISCVBranch<bits<3> funct3, string mnemonic>
    : BranchCC_rri<funct3, mnemonic> {
  let DecoderNamespace = "MyRISCV";
}
class MyRISCVBranchHint<bits<3> funct3, RISCVOpcode opcode, string mnemonic>
    : BranchCC_rri<funct3, mnemonic, opcode> {
  let DecoderNamespace = "MyRISCVBranch";
}
class MyRISCVCustomI<bits<3> funct3, string mnemonic>
    : RVInstI<funct3, OPC_CUSTOM_0, (outs GPR:$rd),
              (ins GPR:$rs1, simm12_lo:$imm12), mnemonic,
              "$rd, $rs1, $imm12"> {
  let DecoderNamespace = "MyRISCV";
}
class MyRISCVShAddPc<bits<7> funct7, string mnemonic>
    : RVInstI<0b001, OPC_CUSTOM_0, (outs GPR:$rd),
              (ins GPR:$rs1, uimm2:$shift), mnemonic, "$rd, $rs1, $shift"> {
  bits<2> shift;
  let Inst{31-25} = funct7;
  let Inst{24-22} = 0;
  let Inst{21-20} = shift;
  let DecoderNamespace = "MyRISCV";
}
class MyRISCVLoadAddressImmediate<Operand imm>
    : RVInst<(outs GPR:$rd), (ins imm:$imm21), "pa.lai", "$rd, $imm21",
             [], InstFormatJ> {
  bits<21> imm21;
  bits<5> rd;
  let Inst{31} = imm21{20};
  let Inst{30-21} = imm21{10-1};
  let Inst{20} = imm21{11};
  let Inst{19-12} = imm21{19-12};
  let Inst{11-7} = rd;
  let Inst{6-3} = 0b1001;
  let Inst{2} = imm21{0};
  let Inst{1-0} = 0b11;
  let DecoderNamespace = "MyRISCV";
}

class MyRISCVExtractR<bits<2> kind, string mnemonic>
    : RVInstR<0, 0b101, OPC_CUSTOM_1, (outs GPR:$rd),
              (ins GPR:$rs1, GPR:$rs2, uimm5:$width), mnemonic,
              "$rd, $rs1, $rs2, $width"> {
  bits<5> width;
  let Inst{31-30} = kind;
  let Inst{29-25} = width;
  let DecoderNamespace = "MyRISCV";
}
class MyRISCVExtractI<bits<2> kind, string mnemonic>
    : RVInstI<0b101, OPC_CUSTOM_0, (outs GPR:$rd),
              (ins GPR:$rs1, uimmlog2xlen:$shift, uimm5:$width), mnemonic,
              "$rd, $rs1, $shift, $width"> {
  bits<5> shift;
  bits<5> width;
  let Inst{31-30} = kind;
  let Inst{29-25} = width;
  let Inst{24-20} = shift;
  let DecoderNamespace = "MyRISCV";
}
class MyRISCVExtend<bits<2> kind, string mnemonic>
    : RVInstR<0, 0b111, OPC_CUSTOM_1, (outs GPR:$rd),
              (ins GPR:$rs1, GPR:$rs2), mnemonic, "$rd, $rs1, $rs2"> {
  let Inst{31-30} = kind;
  let DecoderNamespace = "MyRISCV";
}
class MyRISCVTrapR<bits<3> funct3, string mnemonic>
    : RVInstR<0, funct3, OPC_CUSTOM_3, (outs),
              (ins uimm5:$trapcode, GPR:$rs1, GPR:$rs2), mnemonic,
              "$trapcode, $rs1, $rs2"> {
  bits<5> trapcode;
  let Inst{11-7} = trapcode;
  let DecoderNamespace = "MyRISCV";
}
class MyRISCVTrapI<bits<3> funct3, string mnemonic>
    : RVInstI<funct3, OPC_CUSTOM_2, (outs),
              (ins uimm5:$trapcode, GPR:$rs1, simm12_lo:$imm12), mnemonic,
              "$trapcode, $rs1, $imm12"> {
  bits<5> trapcode;
  let Inst{11-7} = trapcode;
  let DecoderNamespace = "MyRISCV";
}
}

let hasSideEffects = 0, mayLoad = 0, mayStore = 1 in
class MyRISCVCBO<bits<5> optype, string mnemonic>
    : RVInstS<0b010, OPC_MISC_MEM, (outs),
              (ins BasePtr:$rs1, simm12_optional:$imm12), mnemonic,
              "${imm12}(${rs1})"> {
  let rs2 = optype;
  let DecoderNamespace = "MyRISCVCBO";
}

def SDTMyRISCVExtractI : SDTypeProfile<1, 3, [
  SDTCisVT<0, i32>, SDTCisSameAs<0, 1>,
  SDTCisVT<2, i32>, SDTCisVT<3, i32>
]>;
def SDTMyRISCVPackB : SDTypeProfile<1, 2, [
  SDTCisVT<0, i32>, SDTCisSameAs<0, 1>, SDTCisSameAs<0, 2>
]>;
def riscv_extrui : RVSDNode<"EXTRUI", SDTMyRISCVExtractI>;
def riscv_extrsi : RVSDNode<"EXTRSI", SDTMyRISCVExtractI>;
def riscv_packb : RVSDNode<"PACKB", SDTMyRISCVPackB>;
def txpaimy_uimm5 : RISCVOp, TImmLeaf<XLenVT, [{ return isUInt<5>(Imm); }]>;

def MyRISCVSimm21AsmOperand : ImmAsmOperand<"BareS", 21, ""> {
  let ParserMethod = "parseJALOffset";
  let PredicateMethod = "isBareSimmN<21>";
}
def simm21_lai : Operand<OtherVT>, ImmLeaf<XLenVT, [{
  return isInt<21>(Imm);
}]> {
  let ParserMatchClass = MyRISCVSimm21AsmOperand;
  let PrintMethod = "printBranchOperand";
  let EncoderMethod = "getImmOpValueLAI";
  let DecoderMethod = "decodeSImmOperand<21>";
  let MCOperandPredicate = [{
    int64_t Imm;
    if (MCOp.evaluateAsConstantImm(Imm))
      return isInt<21>(Imm);
    return MCOp.isBareSymbolRef();
  }];
  let OperandType = "OPERAND_PCREL";
}

let Predicates = [HasVendorXpaimy] in {
def PA_CBO_INVAL : MyRISCVCBO<0b00000, "pa.cbo.inval">, Sched<[]>;
def PA_CBO_CLEAN : MyRISCVCBO<0b00001, "pa.cbo.clean">, Sched<[]>;
def PA_CBO_FLUSH : MyRISCVCBO<0b00010, "pa.cbo.flush">, Sched<[]>;

def SH1SUB : MyRISCVStdALURR<0b0110000, 0b010, "pa.sh1sub">;
def SH2SUB : MyRISCVStdALURR<0b0110000, 0b100, "pa.sh2sub">;
def SH3SUB : MyRISCVStdALURR<0b0110000, 0b110, "pa.sh3sub">;

def CLO   : MyRISCVStdUnary<0b011000010000, 0b001, "pa.clo">;
def CTO   : MyRISCVStdUnary<0b011000010001, 0b001, "pa.cto">;
def CPOPZ : MyRISCVStdUnary<0b011000010010, 0b001, "pa.cpopz">;

def SLO  : MyRISCVStdALURR<0b1000000, 0b001, "pa.slo">;
def SRO  : MyRISCVStdALURR<0b1000000, 0b101, "pa.sro">;
def SRCS : MyRISCVStdALURR<0b1100000, 0b101, "pa.srcs">;
def SLOI  : MyRISCVStdShift<0b10000, 0b001, "pa.sloi">;
def SROI  : MyRISCVStdShift<0b10000, 0b101, "pa.sroi">;
def SRCSI : MyRISCVStdShift<0b11000, 0b101, "pa.srcsi">;
def : InstAlias<"pa.slo $rd, $rs1, $shift",
                (SLOI GPR:$rd, GPR:$rs1, uimmlog2xlen:$shift), 0>;
def : InstAlias<"pa.sro $rd, $rs1, $shift",
                (SROI GPR:$rd, GPR:$rs1, uimmlog2xlen:$shift), 0>;
def : InstAlias<"pa.srcs $rd, $rs1, $shift",
                (SRCSI GPR:$rd, GPR:$rs1, uimmlog2xlen:$shift), 0>;

def SGE  : MyRISCVStdALURR<0b1000000, 0b010, "pa.sge">;
def SEQ  : MyRISCVStdALURR<0b0100000, 0b010, "pa.seq">;
def SNE  : MyRISCVStdALURR<0b1100000, 0b010, "pa.sne">;
def SGEU : MyRISCVStdALURR<0b1000000, 0b011, "pa.sgeu">;
def SAEQZ : MyRISCVStdALURR<0b0100000, 0b011, "pa.saeqz">;
def SANEZ : MyRISCVStdALURR<0b1100000, 0b011, "pa.sanez">;

def BAEQZ : MyRISCVBranch<0b010, "pa.baeqz">;
def BANEZ : MyRISCVBranch<0b011, "pa.banez">;

let Predicates = [HasVendorXpaimyBranchHint] in {
def BEQ_PT   : MyRISCVBranchHint<0b000, OPC_MADD, "pa.beq.pt">;
def BEQ_PN   : MyRISCVBranchHint<0b000, OPC_MSUB, "pa.beq.pn">;
def BNE_PT   : MyRISCVBranchHint<0b001, OPC_MADD, "pa.bne.pt">;
def BNE_PN   : MyRISCVBranchHint<0b001, OPC_MSUB, "pa.bne.pn">;
def BAEQZ_PT : MyRISCVBranchHint<0b010, OPC_MADD, "pa.baeqz.pt">;
def BAEQZ_PN : MyRISCVBranchHint<0b010, OPC_MSUB, "pa.baeqz.pn">;
def BANEZ_PT : MyRISCVBranchHint<0b011, OPC_MADD, "pa.banez.pt">;
def BANEZ_PN : MyRISCVBranchHint<0b011, OPC_MSUB, "pa.banez.pn">;
def BLT_PT   : MyRISCVBranchHint<0b100, OPC_MADD, "pa.blt.pt">;
def BLT_PN   : MyRISCVBranchHint<0b100, OPC_MSUB, "pa.blt.pn">;
def BGE_PT   : MyRISCVBranchHint<0b101, OPC_MADD, "pa.bge.pt">;
def BGE_PN   : MyRISCVBranchHint<0b101, OPC_MSUB, "pa.bge.pn">;
def BLTU_PT  : MyRISCVBranchHint<0b110, OPC_MADD, "pa.bltu.pt">;
def BLTU_PN  : MyRISCVBranchHint<0b110, OPC_MSUB, "pa.bltu.pn">;
def BGEU_PT  : MyRISCVBranchHint<0b111, OPC_MADD, "pa.bgeu.pt">;
def BGEU_PN  : MyRISCVBranchHint<0b111, OPC_MSUB, "pa.bgeu.pn">;
}

def EXTRU   : MyRISCVExtractR<0b00, "pa.extru">;
def EXTRS   : MyRISCVExtractR<0b01, "pa.extrs">;
def EXTRO   : MyRISCVExtractR<0b10, "pa.extro">;
def EXTRCS  : MyRISCVExtractR<0b11, "pa.extrcs">;
def EXTRUI  : MyRISCVExtractI<0b00, "pa.extrui">;
def EXTRSI  : MyRISCVExtractI<0b01, "pa.extrsi">;
def EXTROI  : MyRISCVExtractI<0b10, "pa.extroi">;
def EXTRCSI : MyRISCVExtractI<0b11, "pa.extrcsi">;
def : InstAlias<"pa.extru $rd, $rs1, $shift, $width",
                (EXTRUI GPR:$rd, GPR:$rs1, uimmlog2xlen:$shift,
                 uimm5:$width), 0>;
def : InstAlias<"pa.extrs $rd, $rs1, $shift, $width",
                (EXTRSI GPR:$rd, GPR:$rs1, uimmlog2xlen:$shift,
                 uimm5:$width), 0>;
def : InstAlias<"pa.extro $rd, $rs1, $shift, $width",
                (EXTROI GPR:$rd, GPR:$rs1, uimmlog2xlen:$shift,
                 uimm5:$width), 0>;
def : InstAlias<"pa.extrcs $rd, $rs1, $shift, $width",
                (EXTRCSI GPR:$rd, GPR:$rs1, uimmlog2xlen:$shift,
                 uimm5:$width), 0>;

def ZEXT  : MyRISCVExtend<0b00, "pa.zext">;
def SEXT  : MyRISCVExtend<0b01, "pa.sext">;
def OEXT  : MyRISCVExtend<0b10, "pa.oext">;
def CSEXT : MyRISCVExtend<0b11, "pa.csext">;
def : InstAlias<"pa.zexti $rd, $rs1, $width",
                (EXTRUI GPR:$rd, GPR:$rs1, 0, uimm5:$width), 0>;
def : InstAlias<"pa.sexti $rd, $rs1, $width",
                (EXTRSI GPR:$rd, GPR:$rs1, 0, uimm5:$width), 0>;
def : InstAlias<"pa.oexti $rd, $rs1, $width",
                (EXTROI GPR:$rd, GPR:$rs1, 0, uimm5:$width), 0>;
def : InstAlias<"pa.csexti $rd, $rs1, $width",
                (EXTRCSI GPR:$rd, GPR:$rs1, 0, uimm5:$width), 0>;
def : InstAlias<"pa.zext $rd, $rs1, $width",
                (EXTRUI GPR:$rd, GPR:$rs1, 0, uimm5:$width), 0>;
def : InstAlias<"pa.sext $rd, $rs1, $width",
                (EXTRSI GPR:$rd, GPR:$rs1, 0, uimm5:$width), 0>;
def : InstAlias<"pa.oext $rd, $rs1, $width",
                (EXTROI GPR:$rd, GPR:$rs1, 0, uimm5:$width), 0>;
def : InstAlias<"pa.csext $rd, $rs1, $width",
                (EXTRCSI GPR:$rd, GPR:$rs1, 0, uimm5:$width), 0>;

def CNEG  : MyRISCVCustomR<0b0000000, 0b110, "pa.cneg">;
def CNEGN : MyRISCVCustomR<0b0100000, 0b110, "pa.cnegn">;
def CNEGI : MyRISCVCustomI<0b110, "pa.cnegi">;
def : InstAlias<"pa.cneg $rd, $rs1, $imm12",
                (CNEGI GPR:$rd, GPR:$rs1, simm12_lo:$imm12), 0>;

def PACKB : MyRISCVStdALURR<0b0000100, 0b110, "pa.packb">,
            Sched<[WritePACK, ReadPACK, ReadPACK]>;

def DDS_B : RVInstR<0b0001000, 0b110, OPC_CUSTOM_1, (outs GPR:$rd),
                    (ins GPR:$rs1, GPR:$rs2, uimm2:$shift),
                    "pa.dds.b", "$rd, $rs1, $rs2, $shift"> {
  bits<2> shift;
  let Inst{26-25} = shift;
  let DecoderNamespace = "MyRISCV";
  let hasSideEffects = 0;
  let mayLoad = 0;
  let mayStore = 0;
}
def DDS_D : MyRISCVCustomR<0b0001100, 0b110, "pa.dds.d">;

let hasSideEffects = 1 in {
def TRAPEQ  : MyRISCVTrapR<0b000, "pa.trapeq">;
def TRAPNE  : MyRISCVTrapR<0b001, "pa.trapne">;
def TRAPAEQZ : MyRISCVTrapR<0b010, "pa.trapaeqz">;
def TRAPANEZ : MyRISCVTrapR<0b011, "pa.trapanez">;
def TRAPLT  : MyRISCVTrapR<0b100, "pa.traplt">;
def TRAPGE  : MyRISCVTrapR<0b101, "pa.trapge">;
def TRAPLTU : MyRISCVTrapR<0b110, "pa.trapltu">;
def TRAPGEU : MyRISCVTrapR<0b111, "pa.trapgeu">;
def TRAPEQI  : MyRISCVTrapI<0b000, "pa.trapeqi">;
def TRAPNEI  : MyRISCVTrapI<0b001, "pa.trapnei">;
def TRAPAEQZI : MyRISCVTrapI<0b010, "pa.trapaeqzi">;
def TRAPANEZI : MyRISCVTrapI<0b011, "pa.trapanezi">;
def TRAPLTI  : MyRISCVTrapI<0b100, "pa.traplti">;
def TRAPGEI  : MyRISCVTrapI<0b101, "pa.trapgei">;
def TRAPLTUI : MyRISCVTrapI<0b110, "pa.trapltui">;
def TRAPGEUI : MyRISCVTrapI<0b111, "pa.trapgeui">;
}
def : Pat<(int_riscv_myriscv_trap (i32 uimm5:$trapcode)),
          (TRAPEQ uimm5:$trapcode, (XLenVT X0), (XLenVT X0))>;

let hasSideEffects = 1, mayLoad = 0, mayStore = 0, Size = 4 in
def PseudoCTRAP : Pseudo<(outs), (ins uimm5:$trapcode, GPR:$rs1, GPR:$rs2,
                                    i32imm:$opcode, unknown:$context), []>;

def SHADDPC : MyRISCVShAddPc<0b0010000, "pa.shaddpc">;
def SHSUBPC : MyRISCVShAddPc<0b0110000, "pa.shsubpc">;
def LAI : MyRISCVLoadAddressImmediate<simm21_lai>, Sched<[WriteIALU]>;

defm LR_B  : LR_r_aq_rl<0b000, "lr.b">,
             Sched<[WriteAtomicLDW, ReadAtomicLDW]>;
defm LR_H  : LR_r_aq_rl<0b001, "lr.h">,
             Sched<[WriteAtomicLDW, ReadAtomicLDW]>;
defm LR_BU : LR_r_aq_rl<0b100, "lr.bu">,
             Sched<[WriteAtomicLDW, ReadAtomicLDW]>;
defm LR_HU : LR_r_aq_rl<0b101, "lr.hu">,
             Sched<[WriteAtomicLDW, ReadAtomicLDW]>;
defm SC_B  : SC_r_aq_rl<0b000, "sc.b">,
             Sched<[WriteAtomicSTW, ReadAtomicSTW, ReadAtomicSTW]>;
defm SC_H  : SC_r_aq_rl<0b001, "sc.h">,
             Sched<[WriteAtomicSTW, ReadAtomicSTW, ReadAtomicSTW]>;

def C_ECALL : RVInst16CR<0b1000, OPC_C2, (outs), (ins), "pa.c.ecall", "">,
              Sched<[]> {
  let rs1 = 0;
  let rs2 = 0;
  let hasSideEffects = 1;
  let mayLoad = 0;
  let mayStore = 0;
  let DecoderNamespace = "MyRISCV";
}

def : PatGpr<int_riscv_myriscv_clo, CLO>;
def : PatGpr<int_riscv_myriscv_cto, CTO>;
def : PatGpr<int_riscv_myriscv_cpopz, CPOPZ>;
def : Pat<(sub (shl GPR:$rs1, (i32 1)), GPR:$rs2),
          (SH1SUB GPR:$rs1, GPR:$rs2)>;
def : Pat<(sub (shl GPR:$rs1, (i32 2)), GPR:$rs2),
          (SH2SUB GPR:$rs1, GPR:$rs2)>;
def : Pat<(sub (shl GPR:$rs1, (i32 3)), GPR:$rs2),
          (SH3SUB GPR:$rs1, GPR:$rs2)>;
def : Pat<(riscv_packb GPR:$rs1, GPR:$rs2), (PACKB GPR:$rs1, GPR:$rs2)>;
// Prefer SLO to the equivalent Zbs BSET/ADDI sequence.
let AddedComplexity = 10 in
def : Pat<(XLenVT (not (shl -1, GPR:$rs2))),
          (SLO (XLenVT X0), GPR:$rs2)>;
def : Pat<(riscv_brcc (XLenVT (and GPR:$rs1, GPR:$rs2)), 0, SETEQ,
                       bb:$imm12),
          (BAEQZ GPR:$rs1, GPR:$rs2, bare_simm13_lsb0_bb:$imm12)>;
def : Pat<(riscv_brcc (XLenVT (and GPR:$rs1, GPR:$rs2)), 0, SETNE,
                       bb:$imm12),
          (BANEZ GPR:$rs1, GPR:$rs2, bare_simm13_lsb0_bb:$imm12)>;

let Predicates = [HasVendorXpaimy, IsRV32] in {
def : Pat<(riscv_extrui GPR:$rs1, txpaimy_uimm5:$shift,
                          txpaimy_uimm5:$width),
          (EXTRUI GPR:$rs1, $shift, $width)>;
def : Pat<(riscv_extrui GPR:$rs1, GPR:$shift, txpaimy_uimm5:$width),
          (EXTRU GPR:$rs1, GPR:$shift, $width)>;
def : Pat<(riscv_extrsi GPR:$rs1, txpaimy_uimm5:$shift,
                          txpaimy_uimm5:$width),
          (EXTRSI GPR:$rs1, $shift, $width)>;
def : Pat<(riscv_extrsi GPR:$rs1, GPR:$shift, txpaimy_uimm5:$width),
          (EXTRS GPR:$rs1, GPR:$shift, $width)>;
def : Pat<(sra (shl GPR:$rs1, uimmlog2xlen:$shift),
                uimmlog2xlen:$shift),
          (EXTRSI GPR:$rs1, 0, (ImmSubFromXLen $shift))>;
def : Pat<(sra (shl GPR:$rs1, (sub (i32 0), GPR:$rs2)),
                (sub (i32 0), GPR:$rs2)),
          (SEXT GPR:$rs1, GPR:$rs2)>;
def : Pat<(sra (shl GPR:$rs1, (sub (i32 32), GPR:$rs2)),
                (sub (i32 32), GPR:$rs2)),
          (SEXT GPR:$rs1, GPR:$rs2)>;
}

// Select the compare directly: deriving an unsigned comparison from the sign
// of a subtraction would be incorrect when that subtraction wraps.
def : Pat<(XLenVT (setge (XLenVT GPR:$rs1), (XLenVT GPR:$rs2))),
          (SGE GPR:$rs1, GPR:$rs2)>;
def : Pat<(XLenVT (setuge (XLenVT GPR:$rs1), (XLenVT GPR:$rs2))),
          (SGEU GPR:$rs1, GPR:$rs2)>;
def : Pat<(xor (XLenVT (setlt (XLenVT GPR:$rs1), (XLenVT GPR:$rs2))),
                (XLenVT 1)),
          (SGE GPR:$rs1, GPR:$rs2)>;
def : Pat<(xor (XLenVT (setult (XLenVT GPR:$rs1), (XLenVT GPR:$rs2))),
                (XLenVT 1)),
          (SGEU GPR:$rs1, GPR:$rs2)>;

// Match only compares against zero, which is precisely the sign test that
// CNEG and CNEGN implement.
def : Pat<(XLenVT (abs GPR:$rs1)), (CNEG GPR:$rs1, GPR:$rs1)>;
def : Pat<(sub (XLenVT 0), (XLenVT (abs GPR:$rs1))),
          (CNEGN GPR:$rs1, GPR:$rs1)>;
def : Pat<(riscv_selectcc (XLenVT GPR:$rs1), (XLenVT 0), SETLT,
                          (sub (XLenVT 0), GPR:$rs2), GPR:$rs2),
          (CNEG GPR:$rs1, GPR:$rs2)>;
def : Pat<(riscv_selectcc (XLenVT GPR:$rs1), (XLenVT 0), SETGE,
                          GPR:$rs2, (sub (XLenVT 0), GPR:$rs2)),
          (CNEG GPR:$rs1, GPR:$rs2)>;
def : Pat<(riscv_selectcc (XLenVT GPR:$rs1), (XLenVT 0), SETLT,
                          GPR:$rs2, (sub (XLenVT 0), GPR:$rs2)),
          (CNEGN GPR:$rs1, GPR:$rs2)>;
def : Pat<(riscv_selectcc (XLenVT GPR:$rs1), (XLenVT 0), SETGE,
                          (sub (XLenVT 0), GPR:$rs2), GPR:$rs2),
          (CNEGN GPR:$rs1, GPR:$rs2)>;
def : Pat<(riscv_selectcc (XLenVT GPR:$rs1), (XLenVT 0), SETLT,
                          (XLenVT -1), (XLenVT 1)),
          (CNEGI GPR:$rs1, 1)>;
def : Pat<(riscv_selectcc (XLenVT GPR:$rs1), (XLenVT 0), SETGE,
                          (XLenVT 1), (XLenVT -1)),
          (CNEGI GPR:$rs1, 1)>;
}

let Predicates = [HasVendorXpaimy, IsRV32], AddedComplexity = 1 in
def : Pat<(or (sra GPR:$rs1, (i32 31)), (i32 1)), (CNEGI GPR:$rs1, 1)>;

let Predicates = [HasVendorXpaimy, IsRV64], AddedComplexity = 1 in
def : Pat<(or (sra GPR:$rs1, (i64 63)), (i64 1)), (CNEGI GPR:$rs1, 1)>;

let hasSideEffects = 1, mayLoad = 0, mayStore = 0,
    Predicates = [HasVendorXpasmy] in {
class MyRISCVContextR<bits<2> kind, bits<3> funct3, string mnemonic>
    : RVInstR<0, funct3, OPC_CUSTOM_1, (outs GPR:$rd),
              (ins GPR:$rs1, GPR:$rs2, uimm5:$context), mnemonic,
              "$rd, $rs1, $rs2, $context"> {
  bits<5> context;
  let Inst{31-30} = kind;
  let Inst{29-25} = context;
  let DecoderNamespace = "MyRISCVMicro";
}
class MyRISCVSystemR<bits<7> funct7, bits<3> funct3, string mnemonic>
    : RVInstR<funct7, funct3, OPC_CUSTOM_1, (outs GPR:$rd),
              (ins GPR:$rs1, GPR:$rs2), mnemonic, "$rd, $rs1, $rs2"> {
  let DecoderNamespace = "MyRISCVMicro";
}
class MyRISCVSystemI<bits<3> funct3, string mnemonic>
    : RVInstI<funct3, OPC_CUSTOM_0, (outs GPR:$rd),
              (ins GPR:$rs1, simm12_lo:$imm12), mnemonic,
              "$rd, $rs1, $imm12"> {
  let DecoderNamespace = "MyRISCVMicro";
}
class MyRISCVMachineR<bits<2> kind, bits<3> funct3, string mnemonic>
    : RVInstR<0, funct3, OPC_CUSTOM_1, (outs GPR:$rd),
              (ins GPR:$rs1, GPR:$rs2), mnemonic, "$rd, $rs1, $rs2"> {
  let Inst{31-30} = kind;
  let Inst{29-25} = 0;
  let DecoderNamespace = "MyRISCVMicro";
  let isAsmParserOnly = 1;
}
class MyRISCVWaitFor
    : RVInstR<0b0001000, 0b000, OPC_SYSTEM, (outs GPR:$rd),
              (ins GPR:$rs1), "pa.wfi", "$rd, $rs1"> {
  let rs2 = 0b00101;
  let DecoderNamespace = "MyRISCVMicro";
}

def ADD_XU : MyRISCVSystemR<0b0000000, 0b000, "pa.add.xu">;
def ADD_XUI : MyRISCVSystemI<0b000, "pa.add.xu">;
def SUB_XU : MyRISCVSystemR<0b0100000, 0b000, "pa.sub.xu">;
def ADD_UX : MyRISCVSystemR<0b0000000, 0b010, "pa.add.ux">;
def ADD_UXI : MyRISCVSystemI<0b010, "pa.add.ux">;
def SUB_UX : MyRISCVSystemR<0b0100000, 0b010, "pa.sub.ux">;
def ADD_XC : MyRISCVContextR<0b10, 0b000, "pa.add.xc">;
def SUB_XC : MyRISCVContextR<0b11, 0b000, "pa.sub.xc">;
def ADD_CX : MyRISCVContextR<0b10, 0b010, "pa.add.cx">;
def SUB_CX : MyRISCVContextR<0b11, 0b010, "pa.sub.cx">;
def ADD_SU : MyRISCVSystemR<0b0000000, 0b011, "pa.add.su">;
def ADD_SUI : MyRISCVSystemI<0b011, "pa.add.su">;
def SUB_SU : MyRISCVSystemR<0b0100000, 0b011, "pa.sub.su">;
def ADD_SC : MyRISCVContextR<0b10, 0b011, "pa.add.sc">;
def SUB_SC : MyRISCVContextR<0b11, 0b011, "pa.sub.sc">;
def ADD_SM : MyRISCVMachineR<0b10, 0b011, "pa.add.sm">;
def SUB_SM : MyRISCVMachineR<0b11, 0b011, "pa.sub.sm">;
def WFI_MYRISCV : MyRISCVWaitFor, Sched<[]>;
}
