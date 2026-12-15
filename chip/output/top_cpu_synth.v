/*
 * Created by 
   ../bin/Linux-x86_64-O/oasysGui 22.2-p002 on Fri Dec  4 19:37:04 2026
 * (C) Mentor Graphics Corporation
 */
/* CheckSum: 1782981984 */

module REGFILE(clk, rs_regfile, regwrite, rd_regfile, WD_regfile, rs_data, 
      rd_data);
   input clk;
   input [3:0]rs_regfile;
   input regwrite;
   input [3:0]rd_regfile;
   input [11:0]WD_regfile;
   output [11:0]rs_data;
   output [11:0]rd_data;

   wire [11:0]rf_1__ap;
   wire [11:0]rf_2__ap;
   wire [11:0]rf_3__ap;
   wire [11:0]rf_4__ap;
   wire [11:0]rf_5__ap;
   wire [11:0]rf_6__ap;
   wire [11:0]rf_7__ap;
   wire [11:0]rf_8__ap;
   wire [11:0]rf_9__ap;
   wire [11:0]rf_10__ap;
   wire n_0_0;
   wire n_0_1;
   wire n_0_2;
   wire n_0_3;
   wire n_0_4;
   wire n_0_5;
   wire n_0_6;
   wire n_0_7;
   wire n_0_8;
   wire n_0_9;
   wire n_0_10;
   wire n_0_11;
   wire n_0_12;
   wire n_0_13;
   wire n_0_14;
   wire n_0_15;
   wire n_0_16;
   wire n_0_17;
   wire n_0_18;
   wire n_0_19;
   wire n_0_20;
   wire n_0_21;
   wire n_0_22;
   wire n_0_23;
   wire n_0_24;
   wire n_0_25;
   wire n_0_26;
   wire n_0_27;
   wire n_0_28;
   wire n_0_29;
   wire n_0_30;
   wire n_0_31;
   wire n_0_32;
   wire n_0_33;
   wire n_0_34;
   wire n_0_35;
   wire n_0_36;
   wire n_0_37;
   wire n_0_38;
   wire n_0_39;
   wire n_0_40;
   wire n_0_41;
   wire n_0_42;
   wire n_0_43;
   wire n_0_44;
   wire n_0_45;
   wire n_0_46;
   wire n_0_47;
   wire n_0_48;
   wire n_0_49;
   wire n_0_50;
   wire n_0_51;
   wire n_0_52;
   wire n_0_53;
   wire n_0_54;
   wire n_0_55;
   wire n_0_56;
   wire n_0_57;
   wire n_0_58;
   wire n_0_59;
   wire n_0_60;
   wire n_0_61;
   wire n_0_62;
   wire n_0_63;
   wire n_0_64;
   wire n_0_65;
   wire n_0_66;
   wire n_0_67;
   wire n_0_68;
   wire n_0_69;
   wire n_0_70;
   wire n_0_71;
   wire n_0_72;
   wire n_0_73;
   wire n_0_74;
   wire n_0_75;
   wire n_0_76;
   wire n_0_77;
   wire n_0_78;
   wire n_0_79;
   wire n_0_80;
   wire n_0_81;
   wire n_0_82;
   wire n_0_83;
   wire n_0_84;
   wire n_0_85;
   wire n_0_86;
   wire n_0_87;
   wire n_0_88;
   wire n_0_89;
   wire n_0_90;
   wire n_0_91;
   wire n_0_92;
   wire n_0_93;
   wire n_0_94;
   wire n_0_95;
   wire n_0_96;
   wire n_0_97;
   wire n_0_98;
   wire n_0_99;
   wire n_0_100;
   wire n_0_101;
   wire n_0_102;
   wire n_0_103;
   wire n_0_104;
   wire n_0_105;
   wire n_0_106;
   wire n_0_107;
   wire n_0_108;
   wire n_0_109;
   wire n_0_110;
   wire n_0_111;
   wire n_0_112;
   wire n_0_113;
   wire n_0_114;
   wire n_0_115;
   wire n_0_116;
   wire n_0_117;
   wire n_0_118;
   wire n_0_119;
   wire n_0_120;
   wire n_0_121;
   wire n_0_122;
   wire n_0_123;
   wire n_0_124;
   wire n_0_125;
   wire n_0_126;
   wire n_0_127;
   wire n_0_128;
   wire n_0_129;
   wire n_0_130;
   wire n_0_131;
   wire n_0_132;
   wire n_0_133;
   wire n_0_134;
   wire n_0_135;
   wire n_0_136;
   wire n_0_137;
   wire n_0_138;
   wire n_0_139;
   wire n_0_140;
   wire n_0_141;
   wire n_0_142;
   wire n_0_143;
   wire n_0_144;
   wire n_0_145;
   wire n_0_146;
   wire n_0_147;
   wire n_0_148;
   wire n_0_149;
   wire n_0_150;
   wire n_0_151;
   wire n_0_152;
   wire n_0_153;
   wire n_0_154;
   wire n_0_155;
   wire n_0_156;
   wire n_0_157;
   wire n_0_158;
   wire n_0_159;
   wire n_0_160;
   wire n_0_161;
   wire n_0_162;
   wire n_0_163;
   wire n_0_164;
   wire n_0_165;
   wire n_0_166;
   wire n_0_167;
   wire n_0_168;
   wire n_0_169;
   wire n_0_170;
   wire n_0_171;
   wire n_0_172;
   wire n_0_173;
   wire n_0_174;
   wire n_0_175;
   wire n_0_176;
   wire n_0_177;
   wire n_0_178;
   wire n_0_179;
   wire n_0_180;
   wire n_0_181;
   wire n_0_182;
   wire n_0_183;
   wire n_0_184;
   wire n_0_185;
   wire n_0_186;
   wire n_0_187;
   wire n_0_188;
   wire n_0_189;
   wire n_0_190;
   wire n_0_191;
   wire n_0_192;
   wire n_0_193;
   wire n_0_194;
   wire n_0_195;
   wire n_0_196;
   wire n_0_197;
   wire n_0_198;
   wire n_0_199;
   wire n_0_200;
   wire n_0_201;
   wire n_0_202;
   wire n_0_203;
   wire n_0_204;
   wire n_0_205;
   wire n_0_206;
   wire n_0_207;
   wire n_0_208;
   wire n_0_209;
   wire n_0_210;
   wire n_0_211;
   wire n_0_212;
   wire n_0_213;
   wire n_0_214;
   wire n_0_215;
   wire n_0_216;
   wire n_0_217;
   wire n_0_218;
   wire n_0_219;
   wire n_0_220;
   wire n_0_221;
   wire n_0_222;
   wire n_0_223;
   wire n_0_224;
   wire n_0_225;
   wire n_0_226;
   wire n_0_227;
   wire n_0_228;
   wire n_0_229;
   wire n_0_230;
   wire n_0_231;
   wire n_0_232;
   wire n_0_233;
   wire n_0_234;
   wire n_0_235;
   wire n_0_236;
   wire n_0_237;
   wire n_0_238;
   wire n_0_239;
   wire n_0_240;
   wire n_0_241;
   wire n_0_242;
   wire n_0_243;
   wire n_0_244;
   wire n_0_245;
   wire n_0_246;
   wire n_0_247;
   wire n_0_248;
   wire n_0_249;
   wire n_0_250;
   wire n_0_251;
   wire n_0_252;
   wire n_0_253;
   wire n_0_254;
   wire n_0_255;
   wire n_0_256;
   wire n_0_257;
   wire n_0_258;
   wire n_0_259;
   wire n_0_260;
   wire n_0_261;
   wire n_0_262;
   wire n_0_263;
   wire n_0_264;
   wire n_0_265;
   wire n_0_266;
   wire n_0_267;
   wire n_0_268;
   wire n_0_269;
   wire n_0_270;
   wire n_0_271;
   wire n_0_272;
   wire n_0_273;
   wire n_0_274;
   wire n_0_275;
   wire n_0_276;
   wire n_0_277;
   wire n_0_278;
   wire n_0_279;
   wire n_0_280;
   wire n_0_281;
   wire n_0_282;
   wire n_0_283;
   wire n_0_284;
   wire n_0_285;
   wire n_0_286;
   wire n_0_287;
   wire n_0_288;
   wire n_0_289;
   wire n_0_290;
   wire n_0_291;
   wire n_0_292;
   wire n_0_293;
   wire n_0_294;
   wire n_0_295;
   wire n_0_296;
   wire n_0_297;
   wire n_0_298;
   wire n_0_299;
   wire n_0_300;
   wire n_0_301;
   wire n_0_302;
   wire n_0_303;
   wire n_0_304;
   wire n_0_305;
   wire n_0_306;
   wire n_0_307;
   wire n_0_308;
   wire n_0_309;
   wire n_0_310;
   wire n_0_311;
   wire n_0_312;
   wire n_0_313;
   wire n_0_314;
   wire n_0_315;
   wire n_0_316;
   wire n_0_317;
   wire n_0_318;
   wire n_0_319;
   wire n_0_320;
   wire n_0_321;
   wire n_0_322;
   wire n_0_323;
   wire n_0_324;
   wire n_0_325;
   wire n_0_326;
   wire n_0_327;
   wire n_0_328;
   wire n_0_329;
   wire n_0_330;
   wire n_0_331;

   INVX1 i_0_475 (.A(rd_regfile[1]), .Y(n_0_331));
   OR2X1 i_0_444 (.A(n_0_331), .B(rd_regfile[0]), .Y(n_0_312));
   NOR3X1 i_0_443 (.A(n_0_312), .B(rd_regfile[2]), .C(rd_regfile[3]), .Y(n_0_311));
   NAND2X1 i_0_442 (.A(regwrite), .B(n_0_311), .Y(n_0_310));
   MUX2X1 i_0_441 (.A(rf_2__ap[11]), .B(WD_regfile[11]), .S(n_0_310), .Y(n_0_309));
   INVX1 i_0_440 (.A(n_0_309), .Y(n_107));
   DFFPOSX1 \rf_reg[2][11]  (.CLK(clk), .D(n_107), .Q(rf_2__ap[11]));
   INVX1 i_0_472 (.A(rs_regfile[0]), .Y(n_0_328));
   NAND2X1 i_0_110 (.A(n_0_328), .B(rs_regfile[1]), .Y(n_0_98));
   NOR3X1 i_0_109 (.A(n_0_98), .B(rs_regfile[2]), .C(rs_regfile[3]), .Y(n_0_97));
   INVX1 i_0_473 (.A(rs_regfile[2]), .Y(n_0_329));
   OR2X1 i_0_106 (.A(n_0_329), .B(rs_regfile[3]), .Y(n_0_94));
   NOR3X1 i_0_105 (.A(n_0_94), .B(rs_regfile[0]), .C(rs_regfile[1]), .Y(n_0_93));
   INVX1 i_0_474 (.A(rd_regfile[3]), .Y(n_0_330));
   NAND2X1 i_0_390 (.A(n_0_330), .B(rd_regfile[2]), .Y(n_0_282));
   NOR3X1 i_0_389 (.A(n_0_282), .B(rd_regfile[0]), .C(rd_regfile[1]), .Y(n_0_281));
   NAND2X1 i_0_388 (.A(regwrite), .B(n_0_281), .Y(n_0_280));
   MUX2X1 i_0_387 (.A(rf_4__ap[11]), .B(WD_regfile[11]), .S(n_0_280), .Y(n_0_279));
   INVX1 i_0_386 (.A(n_0_279), .Y(n_83));
   DFFPOSX1 \rf_reg[4][11]  (.CLK(clk), .D(n_83), .Q(rf_4__ap[11]));
   AOI22X1 i_0_95 (.A(rf_2__ap[11]), .B(n_0_97), .C(n_0_93), .D(rf_4__ap[11]), 
      .Y(n_0_83));
   NAND2X1 i_0_471 (.A(n_0_331), .B(rd_regfile[0]), .Y(n_0_327));
   NOR3X1 i_0_470 (.A(n_0_327), .B(rd_regfile[2]), .C(rd_regfile[3]), .Y(n_0_326));
   NAND2X1 i_0_469 (.A(regwrite), .B(n_0_326), .Y(n_0_325));
   MUX2X1 i_0_468 (.A(rf_1__ap[11]), .B(WD_regfile[11]), .S(n_0_325), .Y(n_0_324));
   INVX1 i_0_467 (.A(n_0_324), .Y(n_119));
   DFFPOSX1 \rf_reg[1][11]  (.CLK(clk), .D(n_119), .Q(rf_1__ap[11]));
   OR2X1 i_0_104 (.A(n_0_328), .B(rs_regfile[1]), .Y(n_0_92));
   NOR3X1 i_0_102 (.A(n_0_92), .B(rs_regfile[2]), .C(rs_regfile[3]), .Y(n_0_90));
   NAND2X1 i_0_100 (.A(rs_regfile[1]), .B(rs_regfile[0]), .Y(n_0_88));
   NOR3X1 i_0_99 (.A(n_0_88), .B(rs_regfile[2]), .C(rs_regfile[3]), .Y(n_0_87));
   NAND2X1 i_0_417 (.A(rd_regfile[1]), .B(rd_regfile[0]), .Y(n_0_297));
   NOR3X1 i_0_416 (.A(n_0_297), .B(rd_regfile[2]), .C(rd_regfile[3]), .Y(n_0_296));
   NAND2X1 i_0_415 (.A(regwrite), .B(n_0_296), .Y(n_0_295));
   MUX2X1 i_0_414 (.A(rf_3__ap[11]), .B(WD_regfile[11]), .S(n_0_295), .Y(n_0_294));
   INVX1 i_0_413 (.A(n_0_294), .Y(n_95));
   DFFPOSX1 \rf_reg[3][11]  (.CLK(clk), .D(n_95), .Q(rf_3__ap[11]));
   AOI22X1 i_0_93 (.A(rf_1__ap[11]), .B(n_0_90), .C(n_0_87), .D(rf_3__ap[11]), 
      .Y(n_0_81));
   OR2X1 i_0_285 (.A(n_0_330), .B(rd_regfile[2]), .Y(n_0_225));
   NOR2X1 i_0_232 (.A(n_0_312), .B(n_0_225), .Y(n_0_196));
   NAND2X1 i_0_231 (.A(regwrite), .B(n_0_196), .Y(n_0_195));
   MUX2X1 i_0_230 (.A(rf_10__ap[11]), .B(WD_regfile[11]), .S(n_0_195), .Y(
      n_0_194));
   INVX1 i_0_229 (.A(n_0_194), .Y(n_11));
   DFFPOSX1 \rf_reg[10][11]  (.CLK(clk), .D(n_11), .Q(rf_10__ap[11]));
   NAND2X1 i_0_108 (.A(n_0_329), .B(rs_regfile[3]), .Y(n_0_96));
   NOR2X1 i_0_107 (.A(n_0_98), .B(n_0_96), .Y(n_0_95));
   NOR2X1 i_0_98 (.A(n_0_94), .B(n_0_88), .Y(n_0_86));
   NOR2X1 i_0_311 (.A(n_0_297), .B(n_0_282), .Y(n_0_239));
   NAND2X1 i_0_310 (.A(regwrite), .B(n_0_239), .Y(n_0_238));
   MUX2X1 i_0_309 (.A(rf_7__ap[11]), .B(WD_regfile[11]), .S(n_0_238), .Y(n_0_237));
   INVX1 i_0_308 (.A(n_0_237), .Y(n_47));
   DFFPOSX1 \rf_reg[7][11]  (.CLK(clk), .D(n_47), .Q(rf_7__ap[11]));
   AOI22X1 i_0_94 (.A(rf_10__ap[11]), .B(n_0_95), .C(n_0_86), .D(rf_7__ap[11]), 
      .Y(n_0_82));
   NOR3X1 i_0_284 (.A(n_0_225), .B(rd_regfile[0]), .C(rd_regfile[1]), .Y(n_0_224));
   NAND2X1 i_0_283 (.A(regwrite), .B(n_0_224), .Y(n_0_223));
   MUX2X1 i_0_282 (.A(rf_8__ap[11]), .B(WD_regfile[11]), .S(n_0_223), .Y(n_0_222));
   INVX1 i_0_281 (.A(n_0_222), .Y(n_35));
   DFFPOSX1 \rf_reg[8][11]  (.CLK(clk), .D(n_35), .Q(rf_8__ap[11]));
   NOR3X1 i_0_101 (.A(n_0_96), .B(rs_regfile[0]), .C(rs_regfile[1]), .Y(n_0_89));
   NOR2X1 i_0_97 (.A(n_0_96), .B(n_0_92), .Y(n_0_85));
   NOR2X1 i_0_258 (.A(n_0_327), .B(n_0_225), .Y(n_0_210));
   NAND2X1 i_0_257 (.A(regwrite), .B(n_0_210), .Y(n_0_209));
   MUX2X1 i_0_256 (.A(rf_9__ap[11]), .B(WD_regfile[11]), .S(n_0_209), .Y(n_0_208));
   INVX1 i_0_255 (.A(n_0_208), .Y(n_23));
   DFFPOSX1 \rf_reg[9][11]  (.CLK(clk), .D(n_23), .Q(rf_9__ap[11]));
   AOI22X1 i_0_92 (.A(rf_8__ap[11]), .B(n_0_89), .C(n_0_85), .D(rf_9__ap[11]), 
      .Y(n_0_80));
   NOR2X1 i_0_363 (.A(n_0_327), .B(n_0_282), .Y(n_0_267));
   NAND2X1 i_0_362 (.A(regwrite), .B(n_0_267), .Y(n_0_266));
   MUX2X1 i_0_361 (.A(rf_5__ap[11]), .B(WD_regfile[11]), .S(n_0_266), .Y(n_0_265));
   INVX1 i_0_360 (.A(n_0_265), .Y(n_71));
   DFFPOSX1 \rf_reg[5][11]  (.CLK(clk), .D(n_71), .Q(rf_5__ap[11]));
   NOR2X1 i_0_103 (.A(n_0_94), .B(n_0_92), .Y(n_0_91));
   NOR2X1 i_0_96 (.A(n_0_98), .B(n_0_94), .Y(n_0_84));
   NOR2X1 i_0_337 (.A(n_0_312), .B(n_0_282), .Y(n_0_253));
   NAND2X1 i_0_336 (.A(regwrite), .B(n_0_253), .Y(n_0_252));
   MUX2X1 i_0_335 (.A(rf_6__ap[11]), .B(WD_regfile[11]), .S(n_0_252), .Y(n_0_251));
   INVX1 i_0_334 (.A(n_0_251), .Y(n_59));
   DFFPOSX1 \rf_reg[6][11]  (.CLK(clk), .D(n_59), .Q(rf_6__ap[11]));
   AOI22X1 i_0_91 (.A(rf_5__ap[11]), .B(n_0_91), .C(n_0_84), .D(rf_6__ap[11]), 
      .Y(n_0_79));
   NAND3X1 i_0_90 (.A(n_0_82), .B(n_0_80), .C(n_0_79), .Y(n_0_78));
   INVX1 i_0_89 (.A(n_0_78), .Y(n_0_77));
   NAND3X1 i_0_88 (.A(n_0_83), .B(n_0_81), .C(n_0_77), .Y(rs_data[11]));
   MUX2X1 i_0_359 (.A(rf_5__ap[10]), .B(WD_regfile[10]), .S(n_0_266), .Y(n_0_264));
   INVX1 i_0_358 (.A(n_0_264), .Y(n_70));
   DFFPOSX1 \rf_reg[5][10]  (.CLK(clk), .D(n_70), .Q(rf_5__ap[10]));
   MUX2X1 i_0_466 (.A(rf_1__ap[10]), .B(WD_regfile[10]), .S(n_0_325), .Y(n_0_323));
   INVX1 i_0_465 (.A(n_0_323), .Y(n_118));
   DFFPOSX1 \rf_reg[1][10]  (.CLK(clk), .D(n_118), .Q(rf_1__ap[10]));
   AOI22X1 i_0_87 (.A(rf_5__ap[10]), .B(n_0_91), .C(n_0_90), .D(rf_1__ap[10]), 
      .Y(n_0_76));
   MUX2X1 i_0_228 (.A(rf_10__ap[10]), .B(WD_regfile[10]), .S(n_0_195), .Y(
      n_0_193));
   INVX1 i_0_227 (.A(n_0_193), .Y(n_10));
   DFFPOSX1 \rf_reg[10][10]  (.CLK(clk), .D(n_10), .Q(rf_10__ap[10]));
   MUX2X1 i_0_307 (.A(rf_7__ap[10]), .B(WD_regfile[10]), .S(n_0_238), .Y(n_0_236));
   INVX1 i_0_306 (.A(n_0_236), .Y(n_46));
   DFFPOSX1 \rf_reg[7][10]  (.CLK(clk), .D(n_46), .Q(rf_7__ap[10]));
   AOI22X1 i_0_86 (.A(rf_10__ap[10]), .B(n_0_95), .C(n_0_86), .D(rf_7__ap[10]), 
      .Y(n_0_75));
   MUX2X1 i_0_385 (.A(rf_4__ap[10]), .B(WD_regfile[10]), .S(n_0_280), .Y(n_0_278));
   INVX1 i_0_384 (.A(n_0_278), .Y(n_82));
   DFFPOSX1 \rf_reg[4][10]  (.CLK(clk), .D(n_82), .Q(rf_4__ap[10]));
   MUX2X1 i_0_333 (.A(rf_6__ap[10]), .B(WD_regfile[10]), .S(n_0_252), .Y(n_0_250));
   INVX1 i_0_332 (.A(n_0_250), .Y(n_58));
   DFFPOSX1 \rf_reg[6][10]  (.CLK(clk), .D(n_58), .Q(rf_6__ap[10]));
   AOI22X1 i_0_85 (.A(rf_4__ap[10]), .B(n_0_93), .C(n_0_84), .D(rf_6__ap[10]), 
      .Y(n_0_74));
   MUX2X1 i_0_439 (.A(rf_2__ap[10]), .B(WD_regfile[10]), .S(n_0_310), .Y(n_0_308));
   INVX1 i_0_438 (.A(n_0_308), .Y(n_106));
   DFFPOSX1 \rf_reg[2][10]  (.CLK(clk), .D(n_106), .Q(rf_2__ap[10]));
   MUX2X1 i_0_254 (.A(rf_9__ap[10]), .B(WD_regfile[10]), .S(n_0_209), .Y(n_0_207));
   INVX1 i_0_253 (.A(n_0_207), .Y(n_22));
   DFFPOSX1 \rf_reg[9][10]  (.CLK(clk), .D(n_22), .Q(rf_9__ap[10]));
   AOI22X1 i_0_84 (.A(rf_2__ap[10]), .B(n_0_97), .C(n_0_85), .D(rf_9__ap[10]), 
      .Y(n_0_73));
   MUX2X1 i_0_280 (.A(rf_8__ap[10]), .B(WD_regfile[10]), .S(n_0_223), .Y(n_0_221));
   INVX1 i_0_279 (.A(n_0_221), .Y(n_34));
   DFFPOSX1 \rf_reg[8][10]  (.CLK(clk), .D(n_34), .Q(rf_8__ap[10]));
   MUX2X1 i_0_412 (.A(rf_3__ap[10]), .B(WD_regfile[10]), .S(n_0_295), .Y(n_0_293));
   INVX1 i_0_411 (.A(n_0_293), .Y(n_94));
   DFFPOSX1 \rf_reg[3][10]  (.CLK(clk), .D(n_94), .Q(rf_3__ap[10]));
   AOI22X1 i_0_83 (.A(rf_8__ap[10]), .B(n_0_89), .C(n_0_87), .D(rf_3__ap[10]), 
      .Y(n_0_72));
   NAND3X1 i_0_82 (.A(n_0_74), .B(n_0_73), .C(n_0_72), .Y(n_0_71));
   INVX1 i_0_81 (.A(n_0_71), .Y(n_0_70));
   NAND3X1 i_0_80 (.A(n_0_76), .B(n_0_75), .C(n_0_70), .Y(rs_data[10]));
   MUX2X1 i_0_437 (.A(rf_2__ap[9]), .B(WD_regfile[9]), .S(n_0_310), .Y(n_0_307));
   INVX1 i_0_436 (.A(n_0_307), .Y(n_105));
   DFFPOSX1 \rf_reg[2][9]  (.CLK(clk), .D(n_105), .Q(rf_2__ap[9]));
   MUX2X1 i_0_383 (.A(rf_4__ap[9]), .B(WD_regfile[9]), .S(n_0_280), .Y(n_0_277));
   INVX1 i_0_382 (.A(n_0_277), .Y(n_81));
   DFFPOSX1 \rf_reg[4][9]  (.CLK(clk), .D(n_81), .Q(rf_4__ap[9]));
   AOI22X1 i_0_79 (.A(rf_2__ap[9]), .B(n_0_97), .C(n_0_93), .D(rf_4__ap[9]), 
      .Y(n_0_69));
   MUX2X1 i_0_464 (.A(rf_1__ap[9]), .B(WD_regfile[9]), .S(n_0_325), .Y(n_0_322));
   INVX1 i_0_463 (.A(n_0_322), .Y(n_117));
   DFFPOSX1 \rf_reg[1][9]  (.CLK(clk), .D(n_117), .Q(rf_1__ap[9]));
   MUX2X1 i_0_410 (.A(rf_3__ap[9]), .B(WD_regfile[9]), .S(n_0_295), .Y(n_0_292));
   INVX1 i_0_409 (.A(n_0_292), .Y(n_93));
   DFFPOSX1 \rf_reg[3][9]  (.CLK(clk), .D(n_93), .Q(rf_3__ap[9]));
   AOI22X1 i_0_78 (.A(rf_1__ap[9]), .B(n_0_90), .C(n_0_87), .D(rf_3__ap[9]), 
      .Y(n_0_68));
   MUX2X1 i_0_226 (.A(rf_10__ap[9]), .B(WD_regfile[9]), .S(n_0_195), .Y(n_0_192));
   INVX1 i_0_225 (.A(n_0_192), .Y(n_9));
   DFFPOSX1 \rf_reg[10][9]  (.CLK(clk), .D(n_9), .Q(rf_10__ap[9]));
   MUX2X1 i_0_305 (.A(rf_7__ap[9]), .B(WD_regfile[9]), .S(n_0_238), .Y(n_0_235));
   INVX1 i_0_304 (.A(n_0_235), .Y(n_45));
   DFFPOSX1 \rf_reg[7][9]  (.CLK(clk), .D(n_45), .Q(rf_7__ap[9]));
   AOI22X1 i_0_77 (.A(rf_10__ap[9]), .B(n_0_95), .C(n_0_86), .D(rf_7__ap[9]), 
      .Y(n_0_67));
   MUX2X1 i_0_278 (.A(rf_8__ap[9]), .B(WD_regfile[9]), .S(n_0_223), .Y(n_0_220));
   INVX1 i_0_277 (.A(n_0_220), .Y(n_33));
   DFFPOSX1 \rf_reg[8][9]  (.CLK(clk), .D(n_33), .Q(rf_8__ap[9]));
   MUX2X1 i_0_252 (.A(rf_9__ap[9]), .B(WD_regfile[9]), .S(n_0_209), .Y(n_0_206));
   INVX1 i_0_251 (.A(n_0_206), .Y(n_21));
   DFFPOSX1 \rf_reg[9][9]  (.CLK(clk), .D(n_21), .Q(rf_9__ap[9]));
   AOI22X1 i_0_76 (.A(rf_8__ap[9]), .B(n_0_89), .C(n_0_85), .D(rf_9__ap[9]), 
      .Y(n_0_66));
   MUX2X1 i_0_357 (.A(rf_5__ap[9]), .B(WD_regfile[9]), .S(n_0_266), .Y(n_0_263));
   INVX1 i_0_356 (.A(n_0_263), .Y(n_69));
   DFFPOSX1 \rf_reg[5][9]  (.CLK(clk), .D(n_69), .Q(rf_5__ap[9]));
   MUX2X1 i_0_331 (.A(rf_6__ap[9]), .B(WD_regfile[9]), .S(n_0_252), .Y(n_0_249));
   INVX1 i_0_330 (.A(n_0_249), .Y(n_57));
   DFFPOSX1 \rf_reg[6][9]  (.CLK(clk), .D(n_57), .Q(rf_6__ap[9]));
   AOI22X1 i_0_75 (.A(rf_5__ap[9]), .B(n_0_91), .C(n_0_84), .D(rf_6__ap[9]), 
      .Y(n_0_65));
   NAND3X1 i_0_74 (.A(n_0_67), .B(n_0_66), .C(n_0_65), .Y(n_0_64));
   INVX1 i_0_73 (.A(n_0_64), .Y(n_0_63));
   NAND3X1 i_0_72 (.A(n_0_69), .B(n_0_68), .C(n_0_63), .Y(rs_data[9]));
   MUX2X1 i_0_355 (.A(rf_5__ap[8]), .B(WD_regfile[8]), .S(n_0_266), .Y(n_0_262));
   INVX1 i_0_354 (.A(n_0_262), .Y(n_68));
   DFFPOSX1 \rf_reg[5][8]  (.CLK(clk), .D(n_68), .Q(rf_5__ap[8]));
   MUX2X1 i_0_276 (.A(rf_8__ap[8]), .B(WD_regfile[8]), .S(n_0_223), .Y(n_0_219));
   INVX1 i_0_275 (.A(n_0_219), .Y(n_32));
   DFFPOSX1 \rf_reg[8][8]  (.CLK(clk), .D(n_32), .Q(rf_8__ap[8]));
   AOI22X1 i_0_71 (.A(rf_5__ap[8]), .B(n_0_91), .C(n_0_89), .D(rf_8__ap[8]), 
      .Y(n_0_62));
   MUX2X1 i_0_435 (.A(rf_2__ap[8]), .B(WD_regfile[8]), .S(n_0_310), .Y(n_0_306));
   INVX1 i_0_434 (.A(n_0_306), .Y(n_104));
   DFFPOSX1 \rf_reg[2][8]  (.CLK(clk), .D(n_104), .Q(rf_2__ap[8]));
   MUX2X1 i_0_303 (.A(rf_7__ap[8]), .B(WD_regfile[8]), .S(n_0_238), .Y(n_0_234));
   INVX1 i_0_302 (.A(n_0_234), .Y(n_44));
   DFFPOSX1 \rf_reg[7][8]  (.CLK(clk), .D(n_44), .Q(rf_7__ap[8]));
   AOI22X1 i_0_70 (.A(rf_2__ap[8]), .B(n_0_97), .C(n_0_86), .D(rf_7__ap[8]), 
      .Y(n_0_61));
   MUX2X1 i_0_381 (.A(rf_4__ap[8]), .B(WD_regfile[8]), .S(n_0_280), .Y(n_0_276));
   INVX1 i_0_380 (.A(n_0_276), .Y(n_80));
   DFFPOSX1 \rf_reg[4][8]  (.CLK(clk), .D(n_80), .Q(rf_4__ap[8]));
   MUX2X1 i_0_329 (.A(rf_6__ap[8]), .B(WD_regfile[8]), .S(n_0_252), .Y(n_0_248));
   INVX1 i_0_328 (.A(n_0_248), .Y(n_56));
   DFFPOSX1 \rf_reg[6][8]  (.CLK(clk), .D(n_56), .Q(rf_6__ap[8]));
   AOI22X1 i_0_69 (.A(rf_4__ap[8]), .B(n_0_93), .C(n_0_84), .D(rf_6__ap[8]), 
      .Y(n_0_60));
   MUX2X1 i_0_224 (.A(rf_10__ap[8]), .B(WD_regfile[8]), .S(n_0_195), .Y(n_0_191));
   INVX1 i_0_223 (.A(n_0_191), .Y(n_8));
   DFFPOSX1 \rf_reg[10][8]  (.CLK(clk), .D(n_8), .Q(rf_10__ap[8]));
   MUX2X1 i_0_462 (.A(rf_1__ap[8]), .B(WD_regfile[8]), .S(n_0_325), .Y(n_0_321));
   INVX1 i_0_461 (.A(n_0_321), .Y(n_116));
   DFFPOSX1 \rf_reg[1][8]  (.CLK(clk), .D(n_116), .Q(rf_1__ap[8]));
   AOI22X1 i_0_68 (.A(rf_10__ap[8]), .B(n_0_95), .C(n_0_90), .D(rf_1__ap[8]), 
      .Y(n_0_59));
   MUX2X1 i_0_408 (.A(rf_3__ap[8]), .B(WD_regfile[8]), .S(n_0_295), .Y(n_0_291));
   INVX1 i_0_407 (.A(n_0_291), .Y(n_92));
   DFFPOSX1 \rf_reg[3][8]  (.CLK(clk), .D(n_92), .Q(rf_3__ap[8]));
   MUX2X1 i_0_250 (.A(rf_9__ap[8]), .B(WD_regfile[8]), .S(n_0_209), .Y(n_0_205));
   INVX1 i_0_249 (.A(n_0_205), .Y(n_20));
   DFFPOSX1 \rf_reg[9][8]  (.CLK(clk), .D(n_20), .Q(rf_9__ap[8]));
   AOI22X1 i_0_67 (.A(rf_3__ap[8]), .B(n_0_87), .C(n_0_85), .D(rf_9__ap[8]), 
      .Y(n_0_58));
   NAND3X1 i_0_66 (.A(n_0_60), .B(n_0_59), .C(n_0_58), .Y(n_0_57));
   INVX1 i_0_65 (.A(n_0_57), .Y(n_0_56));
   NAND3X1 i_0_64 (.A(n_0_62), .B(n_0_61), .C(n_0_56), .Y(rs_data[8]));
   MUX2X1 i_0_433 (.A(rf_2__ap[7]), .B(WD_regfile[7]), .S(n_0_310), .Y(n_0_305));
   INVX1 i_0_432 (.A(n_0_305), .Y(n_103));
   DFFPOSX1 \rf_reg[2][7]  (.CLK(clk), .D(n_103), .Q(rf_2__ap[7]));
   MUX2X1 i_0_379 (.A(rf_4__ap[7]), .B(WD_regfile[7]), .S(n_0_280), .Y(n_0_275));
   INVX1 i_0_378 (.A(n_0_275), .Y(n_79));
   DFFPOSX1 \rf_reg[4][7]  (.CLK(clk), .D(n_79), .Q(rf_4__ap[7]));
   AOI22X1 i_0_63 (.A(rf_2__ap[7]), .B(n_0_97), .C(n_0_93), .D(rf_4__ap[7]), 
      .Y(n_0_55));
   MUX2X1 i_0_460 (.A(rf_1__ap[7]), .B(WD_regfile[7]), .S(n_0_325), .Y(n_0_320));
   INVX1 i_0_459 (.A(n_0_320), .Y(n_115));
   DFFPOSX1 \rf_reg[1][7]  (.CLK(clk), .D(n_115), .Q(rf_1__ap[7]));
   MUX2X1 i_0_406 (.A(rf_3__ap[7]), .B(WD_regfile[7]), .S(n_0_295), .Y(n_0_290));
   INVX1 i_0_405 (.A(n_0_290), .Y(n_91));
   DFFPOSX1 \rf_reg[3][7]  (.CLK(clk), .D(n_91), .Q(rf_3__ap[7]));
   AOI22X1 i_0_61 (.A(rf_1__ap[7]), .B(n_0_90), .C(n_0_87), .D(rf_3__ap[7]), 
      .Y(n_0_53));
   MUX2X1 i_0_222 (.A(rf_10__ap[7]), .B(WD_regfile[7]), .S(n_0_195), .Y(n_0_190));
   INVX1 i_0_221 (.A(n_0_190), .Y(n_7));
   DFFPOSX1 \rf_reg[10][7]  (.CLK(clk), .D(n_7), .Q(rf_10__ap[7]));
   MUX2X1 i_0_301 (.A(rf_7__ap[7]), .B(WD_regfile[7]), .S(n_0_238), .Y(n_0_233));
   INVX1 i_0_300 (.A(n_0_233), .Y(n_43));
   DFFPOSX1 \rf_reg[7][7]  (.CLK(clk), .D(n_43), .Q(rf_7__ap[7]));
   AOI22X1 i_0_62 (.A(rf_10__ap[7]), .B(n_0_95), .C(n_0_86), .D(rf_7__ap[7]), 
      .Y(n_0_54));
   MUX2X1 i_0_274 (.A(rf_8__ap[7]), .B(WD_regfile[7]), .S(n_0_223), .Y(n_0_218));
   INVX1 i_0_273 (.A(n_0_218), .Y(n_31));
   DFFPOSX1 \rf_reg[8][7]  (.CLK(clk), .D(n_31), .Q(rf_8__ap[7]));
   MUX2X1 i_0_248 (.A(rf_9__ap[7]), .B(WD_regfile[7]), .S(n_0_209), .Y(n_0_204));
   INVX1 i_0_247 (.A(n_0_204), .Y(n_19));
   DFFPOSX1 \rf_reg[9][7]  (.CLK(clk), .D(n_19), .Q(rf_9__ap[7]));
   AOI22X1 i_0_60 (.A(rf_8__ap[7]), .B(n_0_89), .C(n_0_85), .D(rf_9__ap[7]), 
      .Y(n_0_52));
   MUX2X1 i_0_353 (.A(rf_5__ap[7]), .B(WD_regfile[7]), .S(n_0_266), .Y(n_0_261));
   INVX1 i_0_352 (.A(n_0_261), .Y(n_67));
   DFFPOSX1 \rf_reg[5][7]  (.CLK(clk), .D(n_67), .Q(rf_5__ap[7]));
   MUX2X1 i_0_327 (.A(rf_6__ap[7]), .B(WD_regfile[7]), .S(n_0_252), .Y(n_0_247));
   INVX1 i_0_326 (.A(n_0_247), .Y(n_55));
   DFFPOSX1 \rf_reg[6][7]  (.CLK(clk), .D(n_55), .Q(rf_6__ap[7]));
   AOI22X1 i_0_59 (.A(rf_5__ap[7]), .B(n_0_91), .C(n_0_84), .D(rf_6__ap[7]), 
      .Y(n_0_51));
   NAND3X1 i_0_58 (.A(n_0_54), .B(n_0_52), .C(n_0_51), .Y(n_0_50));
   INVX1 i_0_57 (.A(n_0_50), .Y(n_0_49));
   NAND3X1 i_0_56 (.A(n_0_55), .B(n_0_53), .C(n_0_49), .Y(rs_data[7]));
   MUX2X1 i_0_458 (.A(rf_1__ap[6]), .B(WD_regfile[6]), .S(n_0_325), .Y(n_0_319));
   INVX1 i_0_457 (.A(n_0_319), .Y(n_114));
   DFFPOSX1 \rf_reg[1][6]  (.CLK(clk), .D(n_114), .Q(rf_1__ap[6]));
   MUX2X1 i_0_272 (.A(rf_8__ap[6]), .B(WD_regfile[6]), .S(n_0_223), .Y(n_0_217));
   INVX1 i_0_271 (.A(n_0_217), .Y(n_30));
   DFFPOSX1 \rf_reg[8][6]  (.CLK(clk), .D(n_30), .Q(rf_8__ap[6]));
   AOI22X1 i_0_55 (.A(rf_1__ap[6]), .B(n_0_90), .C(n_0_89), .D(rf_8__ap[6]), 
      .Y(n_0_48));
   MUX2X1 i_0_246 (.A(rf_9__ap[6]), .B(WD_regfile[6]), .S(n_0_209), .Y(n_0_203));
   INVX1 i_0_245 (.A(n_0_203), .Y(n_18));
   DFFPOSX1 \rf_reg[9][6]  (.CLK(clk), .D(n_18), .Q(rf_9__ap[6]));
   MUX2X1 i_0_325 (.A(rf_6__ap[6]), .B(WD_regfile[6]), .S(n_0_252), .Y(n_0_246));
   INVX1 i_0_324 (.A(n_0_246), .Y(n_54));
   DFFPOSX1 \rf_reg[6][6]  (.CLK(clk), .D(n_54), .Q(rf_6__ap[6]));
   AOI22X1 i_0_54 (.A(rf_9__ap[6]), .B(n_0_85), .C(n_0_84), .D(rf_6__ap[6]), 
      .Y(n_0_47));
   MUX2X1 i_0_220 (.A(rf_10__ap[6]), .B(WD_regfile[6]), .S(n_0_195), .Y(n_0_189));
   INVX1 i_0_219 (.A(n_0_189), .Y(n_6));
   DFFPOSX1 \rf_reg[10][6]  (.CLK(clk), .D(n_6), .Q(rf_10__ap[6]));
   MUX2X1 i_0_299 (.A(rf_7__ap[6]), .B(WD_regfile[6]), .S(n_0_238), .Y(n_0_232));
   INVX1 i_0_298 (.A(n_0_232), .Y(n_42));
   DFFPOSX1 \rf_reg[7][6]  (.CLK(clk), .D(n_42), .Q(rf_7__ap[6]));
   AOI22X1 i_0_53 (.A(rf_10__ap[6]), .B(n_0_95), .C(n_0_86), .D(rf_7__ap[6]), 
      .Y(n_0_46));
   MUX2X1 i_0_351 (.A(rf_5__ap[6]), .B(WD_regfile[6]), .S(n_0_266), .Y(n_0_260));
   INVX1 i_0_350 (.A(n_0_260), .Y(n_66));
   DFFPOSX1 \rf_reg[5][6]  (.CLK(clk), .D(n_66), .Q(rf_5__ap[6]));
   MUX2X1 i_0_404 (.A(rf_3__ap[6]), .B(WD_regfile[6]), .S(n_0_295), .Y(n_0_289));
   INVX1 i_0_403 (.A(n_0_289), .Y(n_90));
   DFFPOSX1 \rf_reg[3][6]  (.CLK(clk), .D(n_90), .Q(rf_3__ap[6]));
   AOI22X1 i_0_52 (.A(rf_5__ap[6]), .B(n_0_91), .C(n_0_87), .D(rf_3__ap[6]), 
      .Y(n_0_45));
   MUX2X1 i_0_431 (.A(rf_2__ap[6]), .B(WD_regfile[6]), .S(n_0_310), .Y(n_0_304));
   INVX1 i_0_430 (.A(n_0_304), .Y(n_102));
   DFFPOSX1 \rf_reg[2][6]  (.CLK(clk), .D(n_102), .Q(rf_2__ap[6]));
   MUX2X1 i_0_377 (.A(rf_4__ap[6]), .B(WD_regfile[6]), .S(n_0_280), .Y(n_0_274));
   INVX1 i_0_376 (.A(n_0_274), .Y(n_78));
   DFFPOSX1 \rf_reg[4][6]  (.CLK(clk), .D(n_78), .Q(rf_4__ap[6]));
   AOI22X1 i_0_51 (.A(rf_2__ap[6]), .B(n_0_97), .C(n_0_93), .D(rf_4__ap[6]), 
      .Y(n_0_44));
   NAND3X1 i_0_50 (.A(n_0_46), .B(n_0_45), .C(n_0_44), .Y(n_0_43));
   INVX1 i_0_49 (.A(n_0_43), .Y(n_0_42));
   NAND3X1 i_0_48 (.A(n_0_48), .B(n_0_47), .C(n_0_42), .Y(rs_data[6]));
   MUX2X1 i_0_429 (.A(rf_2__ap[5]), .B(WD_regfile[5]), .S(n_0_310), .Y(n_0_303));
   INVX1 i_0_428 (.A(n_0_303), .Y(n_101));
   DFFPOSX1 \rf_reg[2][5]  (.CLK(clk), .D(n_101), .Q(rf_2__ap[5]));
   MUX2X1 i_0_375 (.A(rf_4__ap[5]), .B(WD_regfile[5]), .S(n_0_280), .Y(n_0_273));
   INVX1 i_0_374 (.A(n_0_273), .Y(n_77));
   DFFPOSX1 \rf_reg[4][5]  (.CLK(clk), .D(n_77), .Q(rf_4__ap[5]));
   AOI22X1 i_0_46 (.A(rf_2__ap[5]), .B(n_0_97), .C(n_0_93), .D(rf_4__ap[5]), 
      .Y(n_0_40));
   MUX2X1 i_0_456 (.A(rf_1__ap[5]), .B(WD_regfile[5]), .S(n_0_325), .Y(n_0_318));
   INVX1 i_0_455 (.A(n_0_318), .Y(n_113));
   DFFPOSX1 \rf_reg[1][5]  (.CLK(clk), .D(n_113), .Q(rf_1__ap[5]));
   MUX2X1 i_0_402 (.A(rf_3__ap[5]), .B(WD_regfile[5]), .S(n_0_295), .Y(n_0_288));
   INVX1 i_0_401 (.A(n_0_288), .Y(n_89));
   DFFPOSX1 \rf_reg[3][5]  (.CLK(clk), .D(n_89), .Q(rf_3__ap[5]));
   AOI22X1 i_0_44 (.A(rf_1__ap[5]), .B(n_0_90), .C(n_0_87), .D(rf_3__ap[5]), 
      .Y(n_0_38));
   MUX2X1 i_0_349 (.A(rf_5__ap[5]), .B(WD_regfile[5]), .S(n_0_266), .Y(n_0_259));
   INVX1 i_0_348 (.A(n_0_259), .Y(n_65));
   DFFPOSX1 \rf_reg[5][5]  (.CLK(clk), .D(n_65), .Q(rf_5__ap[5]));
   MUX2X1 i_0_323 (.A(rf_6__ap[5]), .B(WD_regfile[5]), .S(n_0_252), .Y(n_0_245));
   INVX1 i_0_322 (.A(n_0_245), .Y(n_53));
   DFFPOSX1 \rf_reg[6][5]  (.CLK(clk), .D(n_53), .Q(rf_6__ap[5]));
   AOI22X1 i_0_47 (.A(rf_5__ap[5]), .B(n_0_91), .C(n_0_84), .D(rf_6__ap[5]), 
      .Y(n_0_41));
   MUX2X1 i_0_218 (.A(rf_10__ap[5]), .B(WD_regfile[5]), .S(n_0_195), .Y(n_0_188));
   INVX1 i_0_217 (.A(n_0_188), .Y(n_5));
   DFFPOSX1 \rf_reg[10][5]  (.CLK(clk), .D(n_5), .Q(rf_10__ap[5]));
   MUX2X1 i_0_297 (.A(rf_7__ap[5]), .B(WD_regfile[5]), .S(n_0_238), .Y(n_0_231));
   INVX1 i_0_296 (.A(n_0_231), .Y(n_41));
   DFFPOSX1 \rf_reg[7][5]  (.CLK(clk), .D(n_41), .Q(rf_7__ap[5]));
   AOI22X1 i_0_45 (.A(rf_10__ap[5]), .B(n_0_95), .C(n_0_86), .D(rf_7__ap[5]), 
      .Y(n_0_39));
   MUX2X1 i_0_270 (.A(rf_8__ap[5]), .B(WD_regfile[5]), .S(n_0_223), .Y(n_0_216));
   INVX1 i_0_269 (.A(n_0_216), .Y(n_29));
   DFFPOSX1 \rf_reg[8][5]  (.CLK(clk), .D(n_29), .Q(rf_8__ap[5]));
   MUX2X1 i_0_244 (.A(rf_9__ap[5]), .B(WD_regfile[5]), .S(n_0_209), .Y(n_0_202));
   INVX1 i_0_243 (.A(n_0_202), .Y(n_17));
   DFFPOSX1 \rf_reg[9][5]  (.CLK(clk), .D(n_17), .Q(rf_9__ap[5]));
   AOI22X1 i_0_43 (.A(rf_8__ap[5]), .B(n_0_89), .C(n_0_85), .D(rf_9__ap[5]), 
      .Y(n_0_37));
   NAND3X1 i_0_42 (.A(n_0_41), .B(n_0_39), .C(n_0_37), .Y(n_0_36));
   INVX1 i_0_41 (.A(n_0_36), .Y(n_0_35));
   NAND3X1 i_0_40 (.A(n_0_40), .B(n_0_38), .C(n_0_35), .Y(rs_data[5]));
   MUX2X1 i_0_454 (.A(rf_1__ap[4]), .B(WD_regfile[4]), .S(n_0_325), .Y(n_0_317));
   INVX1 i_0_453 (.A(n_0_317), .Y(n_112));
   DFFPOSX1 \rf_reg[1][4]  (.CLK(clk), .D(n_112), .Q(rf_1__ap[4]));
   MUX2X1 i_0_268 (.A(rf_8__ap[4]), .B(WD_regfile[4]), .S(n_0_223), .Y(n_0_215));
   INVX1 i_0_267 (.A(n_0_215), .Y(n_28));
   DFFPOSX1 \rf_reg[8][4]  (.CLK(clk), .D(n_28), .Q(rf_8__ap[4]));
   AOI22X1 i_0_39 (.A(rf_1__ap[4]), .B(n_0_90), .C(n_0_89), .D(rf_8__ap[4]), 
      .Y(n_0_34));
   MUX2X1 i_0_427 (.A(rf_2__ap[4]), .B(WD_regfile[4]), .S(n_0_310), .Y(n_0_302));
   INVX1 i_0_426 (.A(n_0_302), .Y(n_100));
   DFFPOSX1 \rf_reg[2][4]  (.CLK(clk), .D(n_100), .Q(rf_2__ap[4]));
   MUX2X1 i_0_321 (.A(rf_6__ap[4]), .B(WD_regfile[4]), .S(n_0_252), .Y(n_0_244));
   INVX1 i_0_320 (.A(n_0_244), .Y(n_52));
   DFFPOSX1 \rf_reg[6][4]  (.CLK(clk), .D(n_52), .Q(rf_6__ap[4]));
   AOI22X1 i_0_38 (.A(rf_2__ap[4]), .B(n_0_97), .C(n_0_84), .D(rf_6__ap[4]), 
      .Y(n_0_33));
   MUX2X1 i_0_216 (.A(rf_10__ap[4]), .B(WD_regfile[4]), .S(n_0_195), .Y(n_0_187));
   INVX1 i_0_215 (.A(n_0_187), .Y(n_4));
   DFFPOSX1 \rf_reg[10][4]  (.CLK(clk), .D(n_4), .Q(rf_10__ap[4]));
   MUX2X1 i_0_295 (.A(rf_7__ap[4]), .B(WD_regfile[4]), .S(n_0_238), .Y(n_0_230));
   INVX1 i_0_294 (.A(n_0_230), .Y(n_40));
   DFFPOSX1 \rf_reg[7][4]  (.CLK(clk), .D(n_40), .Q(rf_7__ap[4]));
   AOI22X1 i_0_37 (.A(rf_10__ap[4]), .B(n_0_95), .C(n_0_86), .D(rf_7__ap[4]), 
      .Y(n_0_32));
   MUX2X1 i_0_347 (.A(rf_5__ap[4]), .B(WD_regfile[4]), .S(n_0_266), .Y(n_0_258));
   INVX1 i_0_346 (.A(n_0_258), .Y(n_64));
   DFFPOSX1 \rf_reg[5][4]  (.CLK(clk), .D(n_64), .Q(rf_5__ap[4]));
   MUX2X1 i_0_400 (.A(rf_3__ap[4]), .B(WD_regfile[4]), .S(n_0_295), .Y(n_0_287));
   INVX1 i_0_399 (.A(n_0_287), .Y(n_88));
   DFFPOSX1 \rf_reg[3][4]  (.CLK(clk), .D(n_88), .Q(rf_3__ap[4]));
   AOI22X1 i_0_36 (.A(rf_5__ap[4]), .B(n_0_91), .C(n_0_87), .D(rf_3__ap[4]), 
      .Y(n_0_31));
   MUX2X1 i_0_373 (.A(rf_4__ap[4]), .B(WD_regfile[4]), .S(n_0_280), .Y(n_0_272));
   INVX1 i_0_372 (.A(n_0_272), .Y(n_76));
   DFFPOSX1 \rf_reg[4][4]  (.CLK(clk), .D(n_76), .Q(rf_4__ap[4]));
   MUX2X1 i_0_242 (.A(rf_9__ap[4]), .B(WD_regfile[4]), .S(n_0_209), .Y(n_0_201));
   INVX1 i_0_241 (.A(n_0_201), .Y(n_16));
   DFFPOSX1 \rf_reg[9][4]  (.CLK(clk), .D(n_16), .Q(rf_9__ap[4]));
   AOI22X1 i_0_35 (.A(rf_4__ap[4]), .B(n_0_93), .C(n_0_85), .D(rf_9__ap[4]), 
      .Y(n_0_30));
   NAND3X1 i_0_34 (.A(n_0_32), .B(n_0_31), .C(n_0_30), .Y(n_0_29));
   INVX1 i_0_33 (.A(n_0_29), .Y(n_0_28));
   NAND3X1 i_0_32 (.A(n_0_34), .B(n_0_33), .C(n_0_28), .Y(rs_data[4]));
   MUX2X1 i_0_425 (.A(rf_2__ap[3]), .B(WD_regfile[3]), .S(n_0_310), .Y(n_0_301));
   INVX1 i_0_424 (.A(n_0_301), .Y(n_99));
   DFFPOSX1 \rf_reg[2][3]  (.CLK(clk), .D(n_99), .Q(rf_2__ap[3]));
   MUX2X1 i_0_371 (.A(rf_4__ap[3]), .B(WD_regfile[3]), .S(n_0_280), .Y(n_0_271));
   INVX1 i_0_370 (.A(n_0_271), .Y(n_75));
   DFFPOSX1 \rf_reg[4][3]  (.CLK(clk), .D(n_75), .Q(rf_4__ap[3]));
   AOI22X1 i_0_31 (.A(rf_2__ap[3]), .B(n_0_97), .C(n_0_93), .D(rf_4__ap[3]), 
      .Y(n_0_27));
   MUX2X1 i_0_452 (.A(rf_1__ap[3]), .B(WD_regfile[3]), .S(n_0_325), .Y(n_0_316));
   INVX1 i_0_451 (.A(n_0_316), .Y(n_111));
   DFFPOSX1 \rf_reg[1][3]  (.CLK(clk), .D(n_111), .Q(rf_1__ap[3]));
   MUX2X1 i_0_398 (.A(rf_3__ap[3]), .B(WD_regfile[3]), .S(n_0_295), .Y(n_0_286));
   INVX1 i_0_397 (.A(n_0_286), .Y(n_87));
   DFFPOSX1 \rf_reg[3][3]  (.CLK(clk), .D(n_87), .Q(rf_3__ap[3]));
   AOI22X1 i_0_29 (.A(rf_1__ap[3]), .B(n_0_90), .C(n_0_87), .D(rf_3__ap[3]), 
      .Y(n_0_25));
   MUX2X1 i_0_214 (.A(rf_10__ap[3]), .B(WD_regfile[3]), .S(n_0_195), .Y(n_0_186));
   INVX1 i_0_213 (.A(n_0_186), .Y(n_3));
   DFFPOSX1 \rf_reg[10][3]  (.CLK(clk), .D(n_3), .Q(rf_10__ap[3]));
   MUX2X1 i_0_293 (.A(rf_7__ap[3]), .B(WD_regfile[3]), .S(n_0_238), .Y(n_0_229));
   INVX1 i_0_292 (.A(n_0_229), .Y(n_39));
   DFFPOSX1 \rf_reg[7][3]  (.CLK(clk), .D(n_39), .Q(rf_7__ap[3]));
   AOI22X1 i_0_30 (.A(rf_10__ap[3]), .B(n_0_95), .C(n_0_86), .D(rf_7__ap[3]), 
      .Y(n_0_26));
   MUX2X1 i_0_266 (.A(rf_8__ap[3]), .B(WD_regfile[3]), .S(n_0_223), .Y(n_0_214));
   INVX1 i_0_265 (.A(n_0_214), .Y(n_27));
   DFFPOSX1 \rf_reg[8][3]  (.CLK(clk), .D(n_27), .Q(rf_8__ap[3]));
   MUX2X1 i_0_240 (.A(rf_9__ap[3]), .B(WD_regfile[3]), .S(n_0_209), .Y(n_0_200));
   INVX1 i_0_239 (.A(n_0_200), .Y(n_15));
   DFFPOSX1 \rf_reg[9][3]  (.CLK(clk), .D(n_15), .Q(rf_9__ap[3]));
   AOI22X1 i_0_28 (.A(rf_8__ap[3]), .B(n_0_89), .C(n_0_85), .D(rf_9__ap[3]), 
      .Y(n_0_24));
   MUX2X1 i_0_345 (.A(rf_5__ap[3]), .B(WD_regfile[3]), .S(n_0_266), .Y(n_0_257));
   INVX1 i_0_344 (.A(n_0_257), .Y(n_63));
   DFFPOSX1 \rf_reg[5][3]  (.CLK(clk), .D(n_63), .Q(rf_5__ap[3]));
   MUX2X1 i_0_319 (.A(rf_6__ap[3]), .B(WD_regfile[3]), .S(n_0_252), .Y(n_0_243));
   INVX1 i_0_318 (.A(n_0_243), .Y(n_51));
   DFFPOSX1 \rf_reg[6][3]  (.CLK(clk), .D(n_51), .Q(rf_6__ap[3]));
   AOI22X1 i_0_27 (.A(rf_5__ap[3]), .B(n_0_91), .C(n_0_84), .D(rf_6__ap[3]), 
      .Y(n_0_23));
   NAND3X1 i_0_26 (.A(n_0_26), .B(n_0_24), .C(n_0_23), .Y(n_0_22));
   INVX1 i_0_25 (.A(n_0_22), .Y(n_0_21));
   NAND3X1 i_0_24 (.A(n_0_27), .B(n_0_25), .C(n_0_21), .Y(rs_data[3]));
   MUX2X1 i_0_212 (.A(rf_10__ap[2]), .B(WD_regfile[2]), .S(n_0_195), .Y(n_0_185));
   INVX1 i_0_211 (.A(n_0_185), .Y(n_2));
   DFFPOSX1 \rf_reg[10][2]  (.CLK(clk), .D(n_2), .Q(rf_10__ap[2]));
   MUX2X1 i_0_291 (.A(rf_7__ap[2]), .B(WD_regfile[2]), .S(n_0_238), .Y(n_0_228));
   INVX1 i_0_290 (.A(n_0_228), .Y(n_38));
   DFFPOSX1 \rf_reg[7][2]  (.CLK(clk), .D(n_38), .Q(rf_7__ap[2]));
   AOI22X1 i_0_23 (.A(rf_10__ap[2]), .B(n_0_95), .C(n_0_86), .D(rf_7__ap[2]), 
      .Y(n_0_20));
   MUX2X1 i_0_369 (.A(rf_4__ap[2]), .B(WD_regfile[2]), .S(n_0_280), .Y(n_0_270));
   INVX1 i_0_368 (.A(n_0_270), .Y(n_74));
   DFFPOSX1 \rf_reg[4][2]  (.CLK(clk), .D(n_74), .Q(rf_4__ap[2]));
   MUX2X1 i_0_264 (.A(rf_8__ap[2]), .B(WD_regfile[2]), .S(n_0_223), .Y(n_0_213));
   INVX1 i_0_263 (.A(n_0_213), .Y(n_26));
   DFFPOSX1 \rf_reg[8][2]  (.CLK(clk), .D(n_26), .Q(rf_8__ap[2]));
   AOI22X1 i_0_22 (.A(rf_4__ap[2]), .B(n_0_93), .C(n_0_89), .D(rf_8__ap[2]), 
      .Y(n_0_19));
   MUX2X1 i_0_423 (.A(rf_2__ap[2]), .B(WD_regfile[2]), .S(n_0_310), .Y(n_0_300));
   INVX1 i_0_422 (.A(n_0_300), .Y(n_98));
   DFFPOSX1 \rf_reg[2][2]  (.CLK(clk), .D(n_98), .Q(rf_2__ap[2]));
   MUX2X1 i_0_343 (.A(rf_5__ap[2]), .B(WD_regfile[2]), .S(n_0_266), .Y(n_0_256));
   INVX1 i_0_342 (.A(n_0_256), .Y(n_62));
   DFFPOSX1 \rf_reg[5][2]  (.CLK(clk), .D(n_62), .Q(rf_5__ap[2]));
   AOI22X1 i_0_21 (.A(rf_2__ap[2]), .B(n_0_97), .C(n_0_91), .D(rf_5__ap[2]), 
      .Y(n_0_18));
   MUX2X1 i_0_396 (.A(rf_3__ap[2]), .B(WD_regfile[2]), .S(n_0_295), .Y(n_0_285));
   INVX1 i_0_395 (.A(n_0_285), .Y(n_86));
   DFFPOSX1 \rf_reg[3][2]  (.CLK(clk), .D(n_86), .Q(rf_3__ap[2]));
   MUX2X1 i_0_317 (.A(rf_6__ap[2]), .B(WD_regfile[2]), .S(n_0_252), .Y(n_0_242));
   INVX1 i_0_316 (.A(n_0_242), .Y(n_50));
   DFFPOSX1 \rf_reg[6][2]  (.CLK(clk), .D(n_50), .Q(rf_6__ap[2]));
   AOI22X1 i_0_20 (.A(rf_3__ap[2]), .B(n_0_87), .C(n_0_84), .D(rf_6__ap[2]), 
      .Y(n_0_17));
   MUX2X1 i_0_450 (.A(rf_1__ap[2]), .B(WD_regfile[2]), .S(n_0_325), .Y(n_0_315));
   INVX1 i_0_449 (.A(n_0_315), .Y(n_110));
   DFFPOSX1 \rf_reg[1][2]  (.CLK(clk), .D(n_110), .Q(rf_1__ap[2]));
   MUX2X1 i_0_238 (.A(rf_9__ap[2]), .B(WD_regfile[2]), .S(n_0_209), .Y(n_0_199));
   INVX1 i_0_237 (.A(n_0_199), .Y(n_14));
   DFFPOSX1 \rf_reg[9][2]  (.CLK(clk), .D(n_14), .Q(rf_9__ap[2]));
   AOI22X1 i_0_19 (.A(rf_1__ap[2]), .B(n_0_90), .C(n_0_85), .D(rf_9__ap[2]), 
      .Y(n_0_16));
   NAND3X1 i_0_18 (.A(n_0_18), .B(n_0_17), .C(n_0_16), .Y(n_0_15));
   INVX1 i_0_17 (.A(n_0_15), .Y(n_0_14));
   NAND3X1 i_0_16 (.A(n_0_20), .B(n_0_19), .C(n_0_14), .Y(rs_data[2]));
   MUX2X1 i_0_421 (.A(rf_2__ap[1]), .B(WD_regfile[1]), .S(n_0_310), .Y(n_0_299));
   INVX1 i_0_420 (.A(n_0_299), .Y(n_97));
   DFFPOSX1 \rf_reg[2][1]  (.CLK(clk), .D(n_97), .Q(rf_2__ap[1]));
   MUX2X1 i_0_367 (.A(rf_4__ap[1]), .B(WD_regfile[1]), .S(n_0_280), .Y(n_0_269));
   INVX1 i_0_366 (.A(n_0_269), .Y(n_73));
   DFFPOSX1 \rf_reg[4][1]  (.CLK(clk), .D(n_73), .Q(rf_4__ap[1]));
   AOI22X1 i_0_15 (.A(rf_2__ap[1]), .B(n_0_97), .C(n_0_93), .D(rf_4__ap[1]), 
      .Y(n_0_13));
   MUX2X1 i_0_448 (.A(rf_1__ap[1]), .B(WD_regfile[1]), .S(n_0_325), .Y(n_0_314));
   INVX1 i_0_447 (.A(n_0_314), .Y(n_109));
   DFFPOSX1 \rf_reg[1][1]  (.CLK(clk), .D(n_109), .Q(rf_1__ap[1]));
   MUX2X1 i_0_394 (.A(rf_3__ap[1]), .B(WD_regfile[1]), .S(n_0_295), .Y(n_0_284));
   INVX1 i_0_393 (.A(n_0_284), .Y(n_85));
   DFFPOSX1 \rf_reg[3][1]  (.CLK(clk), .D(n_85), .Q(rf_3__ap[1]));
   AOI22X1 i_0_14 (.A(rf_1__ap[1]), .B(n_0_90), .C(n_0_87), .D(rf_3__ap[1]), 
      .Y(n_0_12));
   MUX2X1 i_0_210 (.A(rf_10__ap[1]), .B(WD_regfile[1]), .S(n_0_195), .Y(n_0_184));
   INVX1 i_0_209 (.A(n_0_184), .Y(n_1));
   DFFPOSX1 \rf_reg[10][1]  (.CLK(clk), .D(n_1), .Q(rf_10__ap[1]));
   MUX2X1 i_0_289 (.A(rf_7__ap[1]), .B(WD_regfile[1]), .S(n_0_238), .Y(n_0_227));
   INVX1 i_0_288 (.A(n_0_227), .Y(n_37));
   DFFPOSX1 \rf_reg[7][1]  (.CLK(clk), .D(n_37), .Q(rf_7__ap[1]));
   AOI22X1 i_0_13 (.A(rf_10__ap[1]), .B(n_0_95), .C(n_0_86), .D(rf_7__ap[1]), 
      .Y(n_0_11));
   MUX2X1 i_0_262 (.A(rf_8__ap[1]), .B(WD_regfile[1]), .S(n_0_223), .Y(n_0_212));
   INVX1 i_0_261 (.A(n_0_212), .Y(n_25));
   DFFPOSX1 \rf_reg[8][1]  (.CLK(clk), .D(n_25), .Q(rf_8__ap[1]));
   MUX2X1 i_0_236 (.A(rf_9__ap[1]), .B(WD_regfile[1]), .S(n_0_209), .Y(n_0_198));
   INVX1 i_0_235 (.A(n_0_198), .Y(n_13));
   DFFPOSX1 \rf_reg[9][1]  (.CLK(clk), .D(n_13), .Q(rf_9__ap[1]));
   AOI22X1 i_0_12 (.A(rf_8__ap[1]), .B(n_0_89), .C(n_0_85), .D(rf_9__ap[1]), 
      .Y(n_0_10));
   MUX2X1 i_0_341 (.A(rf_5__ap[1]), .B(WD_regfile[1]), .S(n_0_266), .Y(n_0_255));
   INVX1 i_0_340 (.A(n_0_255), .Y(n_61));
   DFFPOSX1 \rf_reg[5][1]  (.CLK(clk), .D(n_61), .Q(rf_5__ap[1]));
   MUX2X1 i_0_315 (.A(rf_6__ap[1]), .B(WD_regfile[1]), .S(n_0_252), .Y(n_0_241));
   INVX1 i_0_314 (.A(n_0_241), .Y(n_49));
   DFFPOSX1 \rf_reg[6][1]  (.CLK(clk), .D(n_49), .Q(rf_6__ap[1]));
   AOI22X1 i_0_11 (.A(rf_5__ap[1]), .B(n_0_91), .C(n_0_84), .D(rf_6__ap[1]), 
      .Y(n_0_9));
   NAND3X1 i_0_10 (.A(n_0_11), .B(n_0_10), .C(n_0_9), .Y(n_0_8));
   INVX1 i_0_9 (.A(n_0_8), .Y(n_0_7));
   NAND3X1 i_0_8 (.A(n_0_13), .B(n_0_12), .C(n_0_7), .Y(rs_data[1]));
   MUX2X1 i_0_446 (.A(rf_1__ap[0]), .B(WD_regfile[0]), .S(n_0_325), .Y(n_0_313));
   INVX1 i_0_445 (.A(n_0_313), .Y(n_108));
   DFFPOSX1 \rf_reg[1][0]  (.CLK(clk), .D(n_108), .Q(rf_1__ap[0]));
   MUX2X1 i_0_260 (.A(rf_8__ap[0]), .B(WD_regfile[0]), .S(n_0_223), .Y(n_0_211));
   INVX1 i_0_259 (.A(n_0_211), .Y(n_24));
   DFFPOSX1 \rf_reg[8][0]  (.CLK(clk), .D(n_24), .Q(rf_8__ap[0]));
   AOI22X1 i_0_7 (.A(rf_1__ap[0]), .B(n_0_90), .C(n_0_89), .D(rf_8__ap[0]), 
      .Y(n_0_6));
   MUX2X1 i_0_234 (.A(rf_9__ap[0]), .B(WD_regfile[0]), .S(n_0_209), .Y(n_0_197));
   INVX1 i_0_233 (.A(n_0_197), .Y(n_12));
   DFFPOSX1 \rf_reg[9][0]  (.CLK(clk), .D(n_12), .Q(rf_9__ap[0]));
   MUX2X1 i_0_313 (.A(rf_6__ap[0]), .B(WD_regfile[0]), .S(n_0_252), .Y(n_0_240));
   INVX1 i_0_312 (.A(n_0_240), .Y(n_48));
   DFFPOSX1 \rf_reg[6][0]  (.CLK(clk), .D(n_48), .Q(rf_6__ap[0]));
   AOI22X1 i_0_6 (.A(rf_9__ap[0]), .B(n_0_85), .C(n_0_84), .D(rf_6__ap[0]), 
      .Y(n_0_5));
   MUX2X1 i_0_208 (.A(rf_10__ap[0]), .B(WD_regfile[0]), .S(n_0_195), .Y(n_0_183));
   INVX1 i_0_207 (.A(n_0_183), .Y(n_0));
   DFFPOSX1 \rf_reg[10][0]  (.CLK(clk), .D(n_0), .Q(rf_10__ap[0]));
   MUX2X1 i_0_287 (.A(rf_7__ap[0]), .B(WD_regfile[0]), .S(n_0_238), .Y(n_0_226));
   INVX1 i_0_286 (.A(n_0_226), .Y(n_36));
   DFFPOSX1 \rf_reg[7][0]  (.CLK(clk), .D(n_36), .Q(rf_7__ap[0]));
   AOI22X1 i_0_5 (.A(rf_10__ap[0]), .B(n_0_95), .C(n_0_86), .D(rf_7__ap[0]), 
      .Y(n_0_4));
   MUX2X1 i_0_339 (.A(rf_5__ap[0]), .B(WD_regfile[0]), .S(n_0_266), .Y(n_0_254));
   INVX1 i_0_338 (.A(n_0_254), .Y(n_60));
   DFFPOSX1 \rf_reg[5][0]  (.CLK(clk), .D(n_60), .Q(rf_5__ap[0]));
   MUX2X1 i_0_392 (.A(rf_3__ap[0]), .B(WD_regfile[0]), .S(n_0_295), .Y(n_0_283));
   INVX1 i_0_391 (.A(n_0_283), .Y(n_84));
   DFFPOSX1 \rf_reg[3][0]  (.CLK(clk), .D(n_84), .Q(rf_3__ap[0]));
   AOI22X1 i_0_4 (.A(rf_5__ap[0]), .B(n_0_91), .C(n_0_87), .D(rf_3__ap[0]), 
      .Y(n_0_3));
   MUX2X1 i_0_419 (.A(rf_2__ap[0]), .B(WD_regfile[0]), .S(n_0_310), .Y(n_0_298));
   INVX1 i_0_418 (.A(n_0_298), .Y(n_96));
   DFFPOSX1 \rf_reg[2][0]  (.CLK(clk), .D(n_96), .Q(rf_2__ap[0]));
   MUX2X1 i_0_365 (.A(rf_4__ap[0]), .B(WD_regfile[0]), .S(n_0_280), .Y(n_0_268));
   INVX1 i_0_364 (.A(n_0_268), .Y(n_72));
   DFFPOSX1 \rf_reg[4][0]  (.CLK(clk), .D(n_72), .Q(rf_4__ap[0]));
   AOI22X1 i_0_3 (.A(rf_2__ap[0]), .B(n_0_97), .C(n_0_93), .D(rf_4__ap[0]), 
      .Y(n_0_2));
   NAND3X1 i_0_2 (.A(n_0_4), .B(n_0_3), .C(n_0_2), .Y(n_0_1));
   INVX1 i_0_1 (.A(n_0_1), .Y(n_0_0));
   NAND3X1 i_0_0 (.A(n_0_6), .B(n_0_5), .C(n_0_0), .Y(rs_data[0]));
   AOI22X1 i_0_204 (.A(rf_8__ap[11]), .B(n_0_224), .C(n_0_196), .D(rf_10__ap[11]), 
      .Y(n_0_180));
   AOI22X1 i_0_206 (.A(rf_1__ap[11]), .B(n_0_326), .C(n_0_311), .D(rf_2__ap[11]), 
      .Y(n_0_182));
   AOI22X1 i_0_205 (.A(rf_3__ap[11]), .B(n_0_296), .C(n_0_281), .D(rf_4__ap[11]), 
      .Y(n_0_181));
   AOI22X1 i_0_203 (.A(rf_5__ap[11]), .B(n_0_267), .C(n_0_239), .D(rf_7__ap[11]), 
      .Y(n_0_179));
   NAND3X1 i_0_202 (.A(n_0_182), .B(n_0_181), .C(n_0_179), .Y(n_0_178));
   INVX1 i_0_201 (.A(n_0_178), .Y(n_0_177));
   AOI22X1 i_0_200 (.A(rf_6__ap[11]), .B(n_0_253), .C(n_0_210), .D(rf_9__ap[11]), 
      .Y(n_0_176));
   NAND3X1 i_0_199 (.A(n_0_180), .B(n_0_177), .C(n_0_176), .Y(rd_data[11]));
   AOI22X1 i_0_198 (.A(rf_4__ap[10]), .B(n_0_281), .C(n_0_210), .D(rf_9__ap[10]), 
      .Y(n_0_175));
   AOI22X1 i_0_197 (.A(rf_2__ap[10]), .B(n_0_311), .C(n_0_296), .D(rf_3__ap[10]), 
      .Y(n_0_174));
   AOI22X1 i_0_196 (.A(rf_7__ap[10]), .B(n_0_239), .C(n_0_224), .D(rf_8__ap[10]), 
      .Y(n_0_173));
   AOI22X1 i_0_195 (.A(rf_1__ap[10]), .B(n_0_326), .C(n_0_267), .D(rf_5__ap[10]), 
      .Y(n_0_172));
   AOI22X1 i_0_194 (.A(rf_6__ap[10]), .B(n_0_253), .C(n_0_196), .D(rf_10__ap[10]), 
      .Y(n_0_171));
   NAND3X1 i_0_193 (.A(n_0_173), .B(n_0_172), .C(n_0_171), .Y(n_0_170));
   INVX1 i_0_192 (.A(n_0_170), .Y(n_0_169));
   NAND3X1 i_0_191 (.A(n_0_175), .B(n_0_174), .C(n_0_169), .Y(rd_data[10]));
   AOI22X1 i_0_190 (.A(rf_3__ap[9]), .B(n_0_296), .C(n_0_210), .D(rf_9__ap[9]), 
      .Y(n_0_168));
   AOI22X1 i_0_189 (.A(rf_2__ap[9]), .B(n_0_311), .C(n_0_281), .D(rf_4__ap[9]), 
      .Y(n_0_167));
   AOI22X1 i_0_188 (.A(rf_7__ap[9]), .B(n_0_239), .C(n_0_224), .D(rf_8__ap[9]), 
      .Y(n_0_166));
   AOI22X1 i_0_187 (.A(rf_1__ap[9]), .B(n_0_326), .C(n_0_267), .D(rf_5__ap[9]), 
      .Y(n_0_165));
   AOI22X1 i_0_186 (.A(rf_6__ap[9]), .B(n_0_253), .C(n_0_196), .D(rf_10__ap[9]), 
      .Y(n_0_164));
   NAND3X1 i_0_185 (.A(n_0_166), .B(n_0_165), .C(n_0_164), .Y(n_0_163));
   INVX1 i_0_184 (.A(n_0_163), .Y(n_0_162));
   NAND3X1 i_0_183 (.A(n_0_168), .B(n_0_167), .C(n_0_162), .Y(rd_data[9]));
   AOI22X1 i_0_180 (.A(rf_8__ap[8]), .B(n_0_224), .C(n_0_196), .D(rf_10__ap[8]), 
      .Y(n_0_159));
   AOI22X1 i_0_182 (.A(rf_1__ap[8]), .B(n_0_326), .C(n_0_311), .D(rf_2__ap[8]), 
      .Y(n_0_161));
   AOI22X1 i_0_181 (.A(rf_3__ap[8]), .B(n_0_296), .C(n_0_281), .D(rf_4__ap[8]), 
      .Y(n_0_160));
   AOI22X1 i_0_179 (.A(rf_5__ap[8]), .B(n_0_267), .C(n_0_239), .D(rf_7__ap[8]), 
      .Y(n_0_158));
   NAND3X1 i_0_178 (.A(n_0_161), .B(n_0_160), .C(n_0_158), .Y(n_0_157));
   INVX1 i_0_177 (.A(n_0_157), .Y(n_0_156));
   AOI22X1 i_0_176 (.A(rf_6__ap[8]), .B(n_0_253), .C(n_0_210), .D(rf_9__ap[8]), 
      .Y(n_0_155));
   NAND3X1 i_0_175 (.A(n_0_159), .B(n_0_156), .C(n_0_155), .Y(rd_data[8]));
   AOI22X1 i_0_172 (.A(rf_3__ap[7]), .B(n_0_296), .C(n_0_239), .D(rf_7__ap[7]), 
      .Y(n_0_152));
   AOI22X1 i_0_174 (.A(rf_5__ap[7]), .B(n_0_267), .C(n_0_224), .D(rf_8__ap[7]), 
      .Y(n_0_154));
   AOI22X1 i_0_173 (.A(rf_1__ap[7]), .B(n_0_326), .C(n_0_281), .D(rf_4__ap[7]), 
      .Y(n_0_153));
   AOI22X1 i_0_171 (.A(rf_2__ap[7]), .B(n_0_311), .C(n_0_253), .D(rf_6__ap[7]), 
      .Y(n_0_151));
   NAND3X1 i_0_170 (.A(n_0_154), .B(n_0_153), .C(n_0_151), .Y(n_0_150));
   INVX1 i_0_169 (.A(n_0_150), .Y(n_0_149));
   AOI22X1 i_0_168 (.A(rf_9__ap[7]), .B(n_0_210), .C(n_0_196), .D(rf_10__ap[7]), 
      .Y(n_0_148));
   NAND3X1 i_0_167 (.A(n_0_152), .B(n_0_149), .C(n_0_148), .Y(rd_data[7]));
   AOI22X1 i_0_166 (.A(rf_4__ap[6]), .B(n_0_281), .C(n_0_196), .D(rf_10__ap[6]), 
      .Y(n_0_147));
   AOI22X1 i_0_165 (.A(rf_2__ap[6]), .B(n_0_311), .C(n_0_296), .D(rf_3__ap[6]), 
      .Y(n_0_146));
   AOI22X1 i_0_164 (.A(rf_7__ap[6]), .B(n_0_239), .C(n_0_224), .D(rf_8__ap[6]), 
      .Y(n_0_145));
   AOI22X1 i_0_163 (.A(rf_1__ap[6]), .B(n_0_326), .C(n_0_267), .D(rf_5__ap[6]), 
      .Y(n_0_144));
   AOI22X1 i_0_162 (.A(rf_6__ap[6]), .B(n_0_253), .C(n_0_210), .D(rf_9__ap[6]), 
      .Y(n_0_143));
   NAND3X1 i_0_161 (.A(n_0_145), .B(n_0_144), .C(n_0_143), .Y(n_0_142));
   INVX1 i_0_160 (.A(n_0_142), .Y(n_0_141));
   NAND3X1 i_0_159 (.A(n_0_147), .B(n_0_146), .C(n_0_141), .Y(rd_data[6]));
   AOI22X1 i_0_156 (.A(rf_8__ap[5]), .B(n_0_224), .C(n_0_196), .D(rf_10__ap[5]), 
      .Y(n_0_138));
   AOI22X1 i_0_158 (.A(rf_1__ap[5]), .B(n_0_326), .C(n_0_311), .D(rf_2__ap[5]), 
      .Y(n_0_140));
   AOI22X1 i_0_157 (.A(rf_3__ap[5]), .B(n_0_296), .C(n_0_281), .D(rf_4__ap[5]), 
      .Y(n_0_139));
   AOI22X1 i_0_155 (.A(rf_5__ap[5]), .B(n_0_267), .C(n_0_239), .D(rf_7__ap[5]), 
      .Y(n_0_137));
   NAND3X1 i_0_154 (.A(n_0_140), .B(n_0_139), .C(n_0_137), .Y(n_0_136));
   INVX1 i_0_153 (.A(n_0_136), .Y(n_0_135));
   AOI22X1 i_0_152 (.A(rf_6__ap[5]), .B(n_0_253), .C(n_0_210), .D(rf_9__ap[5]), 
      .Y(n_0_134));
   NAND3X1 i_0_151 (.A(n_0_138), .B(n_0_135), .C(n_0_134), .Y(rd_data[5]));
   AOI22X1 i_0_150 (.A(rf_3__ap[4]), .B(n_0_296), .C(n_0_210), .D(rf_9__ap[4]), 
      .Y(n_0_133));
   AOI22X1 i_0_149 (.A(rf_2__ap[4]), .B(n_0_311), .C(n_0_281), .D(rf_4__ap[4]), 
      .Y(n_0_132));
   AOI22X1 i_0_148 (.A(rf_7__ap[4]), .B(n_0_239), .C(n_0_224), .D(rf_8__ap[4]), 
      .Y(n_0_131));
   AOI22X1 i_0_147 (.A(rf_1__ap[4]), .B(n_0_326), .C(n_0_267), .D(rf_5__ap[4]), 
      .Y(n_0_130));
   AOI22X1 i_0_146 (.A(rf_6__ap[4]), .B(n_0_253), .C(n_0_196), .D(rf_10__ap[4]), 
      .Y(n_0_129));
   NAND3X1 i_0_145 (.A(n_0_131), .B(n_0_130), .C(n_0_129), .Y(n_0_128));
   INVX1 i_0_144 (.A(n_0_128), .Y(n_0_127));
   NAND3X1 i_0_143 (.A(n_0_133), .B(n_0_132), .C(n_0_127), .Y(rd_data[4]));
   AOI22X1 i_0_142 (.A(rf_4__ap[3]), .B(n_0_281), .C(n_0_196), .D(rf_10__ap[3]), 
      .Y(n_0_126));
   AOI22X1 i_0_141 (.A(rf_2__ap[3]), .B(n_0_311), .C(n_0_296), .D(rf_3__ap[3]), 
      .Y(n_0_125));
   AOI22X1 i_0_140 (.A(rf_7__ap[3]), .B(n_0_239), .C(n_0_224), .D(rf_8__ap[3]), 
      .Y(n_0_124));
   AOI22X1 i_0_139 (.A(rf_1__ap[3]), .B(n_0_326), .C(n_0_267), .D(rf_5__ap[3]), 
      .Y(n_0_123));
   AOI22X1 i_0_138 (.A(rf_6__ap[3]), .B(n_0_253), .C(n_0_210), .D(rf_9__ap[3]), 
      .Y(n_0_122));
   NAND3X1 i_0_137 (.A(n_0_124), .B(n_0_123), .C(n_0_122), .Y(n_0_121));
   INVX1 i_0_136 (.A(n_0_121), .Y(n_0_120));
   NAND3X1 i_0_135 (.A(n_0_126), .B(n_0_125), .C(n_0_120), .Y(rd_data[3]));
   AOI22X1 i_0_132 (.A(rf_4__ap[2]), .B(n_0_281), .C(n_0_239), .D(rf_7__ap[2]), 
      .Y(n_0_117));
   AOI22X1 i_0_134 (.A(rf_5__ap[2]), .B(n_0_267), .C(n_0_224), .D(rf_8__ap[2]), 
      .Y(n_0_119));
   AOI22X1 i_0_133 (.A(rf_1__ap[2]), .B(n_0_326), .C(n_0_296), .D(rf_3__ap[2]), 
      .Y(n_0_118));
   AOI22X1 i_0_131 (.A(rf_2__ap[2]), .B(n_0_311), .C(n_0_253), .D(rf_6__ap[2]), 
      .Y(n_0_116));
   NAND3X1 i_0_130 (.A(n_0_119), .B(n_0_118), .C(n_0_116), .Y(n_0_115));
   INVX1 i_0_129 (.A(n_0_115), .Y(n_0_114));
   AOI22X1 i_0_128 (.A(rf_9__ap[2]), .B(n_0_210), .C(n_0_196), .D(rf_10__ap[2]), 
      .Y(n_0_113));
   NAND3X1 i_0_127 (.A(n_0_117), .B(n_0_114), .C(n_0_113), .Y(rd_data[2]));
   AOI22X1 i_0_124 (.A(rf_8__ap[1]), .B(n_0_224), .C(n_0_196), .D(rf_10__ap[1]), 
      .Y(n_0_110));
   AOI22X1 i_0_126 (.A(rf_1__ap[1]), .B(n_0_326), .C(n_0_311), .D(rf_2__ap[1]), 
      .Y(n_0_112));
   AOI22X1 i_0_125 (.A(rf_3__ap[1]), .B(n_0_296), .C(n_0_281), .D(rf_4__ap[1]), 
      .Y(n_0_111));
   AOI22X1 i_0_123 (.A(rf_5__ap[1]), .B(n_0_267), .C(n_0_239), .D(rf_7__ap[1]), 
      .Y(n_0_109));
   NAND3X1 i_0_122 (.A(n_0_112), .B(n_0_111), .C(n_0_109), .Y(n_0_108));
   INVX1 i_0_121 (.A(n_0_108), .Y(n_0_107));
   AOI22X1 i_0_120 (.A(rf_6__ap[1]), .B(n_0_253), .C(n_0_210), .D(rf_9__ap[1]), 
      .Y(n_0_106));
   NAND3X1 i_0_119 (.A(n_0_110), .B(n_0_107), .C(n_0_106), .Y(rd_data[1]));
   AOI22X1 i_0_116 (.A(rf_8__ap[0]), .B(n_0_224), .C(n_0_196), .D(rf_10__ap[0]), 
      .Y(n_0_103));
   AOI22X1 i_0_118 (.A(rf_1__ap[0]), .B(n_0_326), .C(n_0_311), .D(rf_2__ap[0]), 
      .Y(n_0_105));
   AOI22X1 i_0_117 (.A(rf_3__ap[0]), .B(n_0_296), .C(n_0_281), .D(rf_4__ap[0]), 
      .Y(n_0_104));
   AOI22X1 i_0_115 (.A(rf_5__ap[0]), .B(n_0_267), .C(n_0_239), .D(rf_7__ap[0]), 
      .Y(n_0_102));
   NAND3X1 i_0_114 (.A(n_0_105), .B(n_0_104), .C(n_0_102), .Y(n_0_101));
   INVX1 i_0_113 (.A(n_0_101), .Y(n_0_100));
   AOI22X1 i_0_112 (.A(rf_6__ap[0]), .B(n_0_253), .C(n_0_210), .D(rf_9__ap[0]), 
      .Y(n_0_99));
   NAND3X1 i_0_111 (.A(n_0_103), .B(n_0_100), .C(n_0_99), .Y(rd_data[0]));
endmodule

module CORE(rst_n, clk, Mem_data, rs_data, rd_data, ALU_value, ALU_acc, 
      sram_addr, rs_regfile, rd_regfile, A_value, B_value, WD_regfile, inout_sw, 
      memwrite, regwrite, aluOp, Tx_data);
   input rst_n;
   input clk;
   input [11:0]Mem_data;
   input [11:0]rs_data;
   input [11:0]rd_data;
   input [11:0]ALU_value;
   input [11:0]ALU_acc;
   output [9:0]sram_addr;
   output [3:0]rs_regfile;
   output [3:0]rd_regfile;
   output [11:0]A_value;
   output [11:0]B_value;
   output [11:0]WD_regfile;
   output inout_sw;
   output memwrite;
   output regwrite;
   output [1:0]aluOp;
   output [11:0]Tx_data;

   wire ctrl_0_mul_row;
   wire ctrl_0_counter_ff;
   wire ctrl_0_mul_phase;
   wire ctrl_0_n_9;
   wire [8:0]PC;
   wire [11:0]instr;
   wire [3:0]ctrl_0_count_plus1;
   wire n_0_0;
   wire n_0_1;
   wire n_0_9;
   wire n_0_2;
   wire n_0_10;
   wire n_0_3;
   wire n_0_11;
   wire n_0_4;
   wire n_0_12;
   wire n_0_5;
   wire n_0_13;
   wire n_0_6;
   wire n_0_14;
   wire n_0_7;
   wire n_0_15;
   wire n_0_8;
   wire ctrl_0_n_12;
   wire ctrl_0_n_13;
   wire n_0_16;
   wire ctrl_0_n_14;
   wire n_0_17;
   wire n_0_19;
   wire n_0_20;
   wire n_0_21;
   wire n_0_22;
   wire n_0_23;
   wire n_0_24;
   wire n_0_25;
   wire n_0_26;
   wire n_0_27;
   wire n_0_28;
   wire n_0_29;
   wire n_0_30;
   wire n_0_31;
   wire n_0_32;
   wire n_0_33;
   wire n_0_34;
   wire n_0_35;
   wire n_0_36;
   wire n_0_37;
   wire n_0_38;
   wire n_0_39;
   wire n_0_40;
   wire n_0_41;
   wire n_0_42;
   wire n_0_43;
   wire n_0_44;
   wire n_0_47;
   wire n_0_48;
   wire n_0_49;
   wire n_0_50;
   wire n_0_51;
   wire n_0_52;
   wire n_0_53;
   wire n_0_54;
   wire n_0_55;
   wire n_0_56;
   wire n_0_57;
   wire n_0_58;
   wire n_0_59;
   wire n_0_60;
   wire n_0_61;
   wire n_0_62;
   wire n_0_63;
   wire n_0_64;
   wire n_0_65;
   wire n_0_66;
   wire n_0_67;
   wire n_0_68;
   wire n_0_69;
   wire n_0_70;
   wire n_0_71;
   wire n_0_72;
   wire n_0_73;
   wire n_0_74;
   wire n_0_75;
   wire n_0_76;
   wire n_0_77;
   wire n_0_78;
   wire n_0_79;
   wire n_0_80;
   wire n_0_81;
   wire n_0_82;
   wire n_0_83;
   wire n_0_84;
   wire n_0_85;
   wire n_0_86;
   wire n_0_87;
   wire n_0_88;
   wire n_0_89;
   wire n_0_90;
   wire n_0_91;
   wire n_0_92;
   wire n_0_93;
   wire n_0_94;
   wire n_0_95;
   wire n_0_96;
   wire n_0_97;
   wire n_0_98;
   wire n_0_99;
   wire n_0_100;
   wire n_0_101;
   wire n_0_102;
   wire n_0_103;
   wire n_0_104;
   wire n_0_105;
   wire n_0_106;
   wire n_0_107;
   wire n_0_108;
   wire n_0_109;
   wire n_0_110;
   wire n_0_111;
   wire n_0_112;
   wire n_0_113;
   wire n_0_114;
   wire n_0_115;
   wire n_0_116;
   wire n_0_117;
   wire n_0_118;
   wire n_0_119;
   wire n_0_120;
   wire n_0_121;
   wire n_0_122;
   wire n_0_123;
   wire n_0_124;
   wire n_0_125;
   wire n_0_126;
   wire n_0_127;
   wire n_0_128;
   wire n_0_129;
   wire n_0_130;
   wire n_0_131;
   wire n_0_132;
   wire n_0_133;
   wire n_0_134;
   wire n_0_135;
   wire n_0_136;
   wire n_0_138;
   wire n_0_139;
   wire n_0_140;
   wire n_0_141;
   wire n_0_142;
   wire n_0_143;
   wire n_0_144;
   wire n_0_145;
   wire n_0_146;
   wire n_0_147;
   wire n_0_149;
   wire n_0_151;
   wire n_0_152;
   wire n_0_154;
   wire n_0_155;
   wire ctrl_0_n_15;
   wire n_0_156;
   wire n_0_157;
   wire n_0_158;
   wire n_0_159;
   wire n_0_160;
   wire n_0_161;
   wire n_0_162;
   wire n_0_163;
   wire n_0_164;
   wire n_0_165;
   wire n_0_166;
   wire n_0_167;
   wire n_0_168;
   wire n_0_169;
   wire n_0_170;
   wire n_0_171;
   wire n_0_172;
   wire n_0_173;
   wire n_0_174;
   wire n_0_175;
   wire n_0_176;
   wire n_0_177;
   wire n_0_178;
   wire n_0_179;
   wire n_0_180;
   wire n_0_183;
   wire n_0_200;
   wire n_0_201;
   wire n_0_202;
   wire n_0_203;
   wire n_0_18;
   wire ctrl_0_n_11;
   wire n_0_45;
   wire n_0_46;
   wire n_0_137;
   wire n_0_148;
   wire n_0_150;
   wire n_0_153;
   wire n_0_181;
   wire n_0_182;
   wire n_0_184;
   wire n_0_185;
   wire n_0_186;
   wire n_0_187;
   wire n_0_188;
   wire n_0_189;
   wire n_0_190;
   wire n_0_191;
   wire n_0_192;
   wire n_0_193;
   wire n_0_194;
   wire n_0_195;
   wire n_0_196;
   wire n_0_197;
   wire n_0_198;
   wire n_0_199;
   wire n_0_204;
   wire n_0_205;
   wire n_0_206;
   wire n_0_207;
   wire n_0_208;
   wire n_0_209;
   wire n_0_210;

   INVX1 i_0_274 (.A(n_0_184), .Y(n_0_182));
   INVX1 i_0_60 (.A(n_0_137), .Y(n_0_44));
   NAND2X1 i_0_17 (.A(rst_n), .B(Mem_data[10]), .Y(n_0_29));
   AOI21X1 i_0_16 (.A(n_0_43), .B(n_0_29), .C(n_0_44), .Y(n_10));
   DFFPOSX1 \instr_reg[10]  (.CLK(clk), .D(n_10), .Q(instr[10]));
   INVX1 i_0_263 (.A(rst_n), .Y(n_0_203));
   NOR2X1 i_0_57 (.A(n_0_203), .B(n_0_42), .Y(n_0_41));
   AOI22X1 i_0_37 (.A(instr[11]), .B(n_0_42), .C(n_0_41), .D(Mem_data[11]), 
      .Y(n_0_30));
   INVX1 i_0_36 (.A(n_0_30), .Y(n_11));
   DFFPOSX1 \instr_reg[11]  (.CLK(clk), .D(n_11), .Q(instr[11]));
   NAND3X1 i_0_59 (.A(instr[10]), .B(instr[11]), .C(rst_n), .Y(n_0_43));
   NAND2X1 i_0_58 (.A(n_0_137), .B(n_0_43), .Y(n_0_42));
   AOI22X1 i_0_29 (.A(instr[6]), .B(n_0_42), .C(n_0_41), .D(Mem_data[6]), 
      .Y(n_0_25));
   INVX1 i_0_28 (.A(n_0_25), .Y(n_6));
   DFFPOSX1 \instr_reg[6]  (.CLK(clk), .D(n_6), .Q(instr[6]));
   INVX1 i_0_295 (.A(instr[6]), .Y(n_0_206));
   AOI22X1 i_0_27 (.A(instr[5]), .B(n_0_42), .C(n_0_41), .D(Mem_data[5]), 
      .Y(n_0_24));
   INVX1 i_0_26 (.A(n_0_24), .Y(n_5));
   DFFPOSX1 \instr_reg[5]  (.CLK(clk), .D(n_5), .Q(instr[5]));
   INVX1 i_0_297 (.A(instr[11]), .Y(n_0_208));
   NOR2X1 i_0_289 (.A(n_0_208), .B(instr[10]), .Y(n_0_197));
   INVX1 i_0_288 (.A(n_0_197), .Y(n_0_196));
   NOR2X1 i_0_273 (.A(instr[5]), .B(n_0_196), .Y(n_0_181));
   NAND2X1 i_0_272 (.A(n_0_206), .B(n_0_181), .Y(n_0_153));
   INVX1 i_0_294 (.A(ctrl_0_mul_phase), .Y(n_0_205));
   INVX1 i_0_293 (.A(ctrl_0_n_9), .Y(n_0_204));
   NOR2X1 i_0_270 (.A(n_0_205), .B(n_0_204), .Y(n_0_150));
   NOR2X1 i_0_269 (.A(n_0_153), .B(n_0_150), .Y(n_0_148));
   OAI21X1 i_0_268 (.A(n_0_182), .B(n_0_148), .C(rst_n), .Y(n_0_137));
   NAND2X1 i_0_287 (.A(n_0_206), .B(instr[5]), .Y(n_0_195));
   AOI22X1 i_0_25 (.A(instr[4]), .B(n_0_42), .C(n_0_41), .D(Mem_data[4]), 
      .Y(n_0_23));
   INVX1 i_0_24 (.A(n_0_23), .Y(n_4));
   DFFPOSX1 \instr_reg[4]  (.CLK(clk), .D(n_4), .Q(instr[4]));
   NOR3X1 i_0_286 (.A(n_0_196), .B(n_0_195), .C(instr[4]), .Y(n_0_194));
   NAND3X1 i_0_267 (.A(n_0_204), .B(n_0_194), .C(ctrl_0_mul_phase), .Y(n_0_46));
   OAI21X1 i_0_13 (.A(n_0_150), .B(n_0_45), .C(ctrl_0_counter_ff), .Y(n_0_17));
   NAND2X1 i_0_11 (.A(n_0_44), .B(n_0_17), .Y(n_0_16));
   NOR2X1 i_0_186 (.A(ctrl_0_counter_ff), .B(n_0_150), .Y(n_0_136));
   AOI21X1 i_0_10 (.A(n_0_136), .B(n_0_46), .C(n_0_16), .Y(ctrl_0_n_13));
   DFFPOSX1 \ctrl_0_counter_ff_reg[2]  (.CLK(clk), .D(ctrl_0_n_13), .Q(
      ctrl_0_counter_ff));
   INVX1 i_0_262 (.A(ctrl_0_mul_row), .Y(n_0_202));
   AOI21X1 i_0_12 (.A(n_0_17), .B(n_0_202), .C(n_0_137), .Y(ctrl_0_n_14));
   DFFPOSX1 \ctrl_0_counter_ff_reg[3]  (.CLK(clk), .D(ctrl_0_n_14), .Q(
      ctrl_0_mul_row));
   AOI21X1 i_0_266 (.A(ctrl_0_counter_ff), .B(ctrl_0_mul_row), .C(n_0_46), 
      .Y(n_0_45));
   NOR3X1 i_0_265 (.A(n_0_137), .B(n_0_45), .C(ctrl_0_n_9), .Y(ctrl_0_n_11));
   DFFPOSX1 \ctrl_0_counter_ff_reg[0]  (.CLK(clk), .D(ctrl_0_n_11), .Q(
      ctrl_0_n_9));
   HAX1 i_0_0 (.A(ctrl_0_mul_phase), .B(ctrl_0_n_9), .S(ctrl_0_count_plus1[1]), 
      .CO(n_0_0));
   INVX1 i_0_261 (.A(ctrl_0_count_plus1[1]), .Y(n_0_200));
   NOR3X1 i_0_9 (.A(n_0_200), .B(n_0_137), .C(n_0_45), .Y(ctrl_0_n_12));
   DFFPOSX1 \ctrl_0_counter_ff_reg[1]  (.CLK(clk), .D(ctrl_0_n_12), .Q(
      ctrl_0_mul_phase));
   INVX1 i_0_285 (.A(n_0_194), .Y(n_0_193));
   NOR2X1 i_0_280 (.A(ctrl_0_mul_phase), .B(n_0_193), .Y(aluOp[1]));
   AOI22X1 i_0_35 (.A(instr[9]), .B(n_0_42), .C(n_0_41), .D(Mem_data[9]), 
      .Y(n_0_28));
   INVX1 i_0_34 (.A(n_0_28), .Y(n_9));
   DFFPOSX1 \instr_reg[9]  (.CLK(clk), .D(n_9), .Q(instr[9]));
   INVX1 i_0_296 (.A(instr[10]), .Y(n_0_207));
   AOI22X1 i_0_33 (.A(instr[8]), .B(n_0_42), .C(n_0_41), .D(Mem_data[8]), 
      .Y(n_0_27));
   INVX1 i_0_32 (.A(n_0_27), .Y(n_8));
   DFFPOSX1 \instr_reg[8]  (.CLK(clk), .D(n_8), .Q(instr[8]));
   NOR2X1 i_0_292 (.A(instr[8]), .B(instr[11]), .Y(n_0_199));
   NAND3X1 i_0_291 (.A(instr[9]), .B(n_0_207), .C(n_0_199), .Y(n_0_198));
   NAND2X1 i_0_284 (.A(instr[6]), .B(n_0_197), .Y(n_0_192));
   INVX1 i_0_283 (.A(n_0_192), .Y(n_0_191));
   AND2X1 i_0_282 (.A(instr[5]), .B(n_0_191), .Y(n_0_190));
   NOR2X1 i_0_281 (.A(n_0_194), .B(n_0_190), .Y(n_0_189));
   AOI21X1 i_0_277 (.A(n_0_198), .B(n_0_189), .C(ctrl_0_n_9), .Y(n_0_186));
   INVX1 i_0_298 (.A(instr[8]), .Y(n_0_209));
   NOR2X1 i_0_279 (.A(n_0_209), .B(instr[11]), .Y(n_0_188));
   NAND3X1 i_0_278 (.A(instr[9]), .B(n_0_207), .C(n_0_188), .Y(n_0_187));
   OAI22X1 i_0_276 (.A(ctrl_0_mul_phase), .B(n_0_187), .C(ctrl_0_counter_ff), 
      .D(n_0_192), .Y(n_0_185));
   NOR3X1 i_0_275 (.A(aluOp[1]), .B(n_0_186), .C(n_0_185), .Y(n_0_184));
   NOR3X1 i_0_259 (.A(rd_data[0]), .B(rd_data[1]), .C(rd_data[2]), .Y(n_0_179));
   NOR3X1 i_0_257 (.A(rd_data[6]), .B(rd_data[7]), .C(rd_data[8]), .Y(n_0_178));
   AND2X1 i_0_255 (.A(n_0_179), .B(n_0_178), .Y(n_0_177));
   NOR3X1 i_0_254 (.A(rd_data[9]), .B(rd_data[10]), .C(rd_data[11]), .Y(n_0_176));
   NOR3X1 i_0_253 (.A(rd_data[3]), .B(rd_data[4]), .C(rd_data[5]), .Y(n_0_175));
   NAND3X1 i_0_252 (.A(n_0_177), .B(n_0_176), .C(n_0_175), .Y(n_0_174));
   NOR2X1 i_0_251 (.A(n_0_207), .B(instr[9]), .Y(n_0_173));
   NAND3X1 i_0_250 (.A(n_0_174), .B(n_0_173), .C(n_0_199), .Y(n_0_172));
   NAND2X1 i_0_249 (.A(n_0_184), .B(n_0_172), .Y(n_0_171));
   AND2X1 i_0_258 (.A(n_0_171), .B(ALU_value[9]), .Y(sram_addr[9]));
   AOI22X1 i_0_53 (.A(PC[7]), .B(n_0_42), .C(n_0_41), .D(n_0_15), .Y(n_0_38));
   INVX1 i_0_52 (.A(n_0_38), .Y(n_19));
   DFFPOSX1 \PC_reg[7]  (.CLK(clk), .D(n_19), .Q(PC[7]));
   MUX2X1 i_0_247 (.A(ALU_value[7]), .B(PC[7]), .S(n_0_171), .Y(n_0_169));
   INVX1 i_0_246 (.A(n_0_169), .Y(sram_addr[7]));
   AOI22X1 i_0_51 (.A(PC[6]), .B(n_0_42), .C(n_0_41), .D(n_0_14), .Y(n_0_37));
   INVX1 i_0_50 (.A(n_0_37), .Y(n_18));
   DFFPOSX1 \PC_reg[6]  (.CLK(clk), .D(n_18), .Q(PC[6]));
   MUX2X1 i_0_245 (.A(ALU_value[6]), .B(PC[6]), .S(n_0_171), .Y(n_0_168));
   INVX1 i_0_244 (.A(n_0_168), .Y(sram_addr[6]));
   AOI22X1 i_0_49 (.A(PC[5]), .B(n_0_42), .C(n_0_41), .D(n_0_13), .Y(n_0_36));
   INVX1 i_0_48 (.A(n_0_36), .Y(n_17));
   DFFPOSX1 \PC_reg[5]  (.CLK(clk), .D(n_17), .Q(PC[5]));
   MUX2X1 i_0_243 (.A(ALU_value[5]), .B(PC[5]), .S(n_0_171), .Y(n_0_167));
   INVX1 i_0_242 (.A(n_0_167), .Y(sram_addr[5]));
   AOI22X1 i_0_47 (.A(PC[4]), .B(n_0_42), .C(n_0_41), .D(n_0_12), .Y(n_0_35));
   INVX1 i_0_46 (.A(n_0_35), .Y(n_16));
   DFFPOSX1 \PC_reg[4]  (.CLK(clk), .D(n_16), .Q(PC[4]));
   MUX2X1 i_0_241 (.A(ALU_value[4]), .B(PC[4]), .S(n_0_171), .Y(n_0_166));
   INVX1 i_0_240 (.A(n_0_166), .Y(sram_addr[4]));
   AOI22X1 i_0_45 (.A(PC[3]), .B(n_0_42), .C(n_0_41), .D(n_0_11), .Y(n_0_34));
   INVX1 i_0_44 (.A(n_0_34), .Y(n_15));
   DFFPOSX1 \PC_reg[3]  (.CLK(clk), .D(n_15), .Q(PC[3]));
   MUX2X1 i_0_232 (.A(ALU_value[3]), .B(PC[3]), .S(n_0_171), .Y(n_0_165));
   INVX1 i_0_231 (.A(n_0_165), .Y(sram_addr[3]));
   AOI22X1 i_0_43 (.A(PC[2]), .B(n_0_42), .C(n_0_41), .D(n_0_10), .Y(n_0_33));
   INVX1 i_0_42 (.A(n_0_33), .Y(n_14));
   DFFPOSX1 \PC_reg[2]  (.CLK(clk), .D(n_14), .Q(PC[2]));
   MUX2X1 i_0_230 (.A(ALU_value[2]), .B(PC[2]), .S(n_0_171), .Y(n_0_164));
   INVX1 i_0_229 (.A(n_0_164), .Y(sram_addr[2]));
   AOI22X1 i_0_41 (.A(PC[1]), .B(n_0_42), .C(n_0_41), .D(n_0_9), .Y(n_0_32));
   INVX1 i_0_40 (.A(n_0_32), .Y(n_13));
   DFFPOSX1 \PC_reg[1]  (.CLK(clk), .D(n_13), .Q(PC[1]));
   MUX2X1 i_0_228 (.A(ALU_value[1]), .B(PC[1]), .S(n_0_171), .Y(n_0_163));
   INVX1 i_0_227 (.A(n_0_163), .Y(sram_addr[1]));
   AOI22X1 i_0_39 (.A(PC[0]), .B(n_0_42), .C(n_0_41), .D(n_0_162), .Y(n_0_31));
   INVX1 i_0_38 (.A(n_0_31), .Y(n_12));
   DFFPOSX1 \PC_reg[0]  (.CLK(clk), .D(n_12), .Q(PC[0]));
   MUX2X1 i_0_226 (.A(ALU_value[0]), .B(PC[0]), .S(n_0_171), .Y(n_0_162));
   INVX1 i_0_225 (.A(n_0_162), .Y(sram_addr[0]));
   HAX1 i_0_2 (.A(sram_addr[1]), .B(sram_addr[0]), .S(n_0_9), .CO(n_0_2));
   HAX1 i_0_3 (.A(sram_addr[2]), .B(n_0_2), .S(n_0_10), .CO(n_0_3));
   HAX1 i_0_4 (.A(sram_addr[3]), .B(n_0_3), .S(n_0_11), .CO(n_0_4));
   HAX1 i_0_5 (.A(sram_addr[4]), .B(n_0_4), .S(n_0_12), .CO(n_0_5));
   HAX1 i_0_6 (.A(sram_addr[5]), .B(n_0_5), .S(n_0_13), .CO(n_0_6));
   HAX1 i_0_7 (.A(sram_addr[6]), .B(n_0_6), .S(n_0_14), .CO(n_0_7));
   HAX1 i_0_8 (.A(sram_addr[7]), .B(n_0_7), .S(n_0_15), .CO(n_0_8));
   XNOR2X1 i_0_56 (.A(n_0_8), .B(n_0_170), .Y(n_0_40));
   AOI22X1 i_0_55 (.A(n_0_42), .B(PC[8]), .C(n_0_40), .D(n_0_41), .Y(n_0_39));
   INVX1 i_0_54 (.A(n_0_39), .Y(n_20));
   DFFPOSX1 \PC_reg[8]  (.CLK(clk), .D(n_20), .Q(PC[8]));
   MUX2X1 i_0_248 (.A(ALU_value[8]), .B(PC[8]), .S(n_0_171), .Y(n_0_170));
   INVX1 i_0_256 (.A(n_0_170), .Y(sram_addr[8]));
   OR2X1 i_0_187 (.A(ctrl_0_counter_ff), .B(ctrl_0_mul_phase), .Y(n_0_138));
   NOR2X1 i_0_208 (.A(n_0_204), .B(n_0_193), .Y(n_0_140));
   AOI22X1 i_0_23 (.A(instr[3]), .B(n_0_42), .C(n_0_41), .D(Mem_data[3]), 
      .Y(n_0_22));
   INVX1 i_0_22 (.A(n_0_22), .Y(n_3));
   DFFPOSX1 \instr_reg[3]  (.CLK(clk), .D(n_3), .Q(instr[3]));
   NOR3X1 i_0_218 (.A(n_0_196), .B(instr[5]), .C(instr[6]), .Y(n_0_149));
   NAND2X1 i_0_224 (.A(n_0_204), .B(ctrl_0_mul_phase), .Y(n_0_155));
   AOI21X1 i_0_191 (.A(n_0_155), .B(n_0_194), .C(n_0_149), .Y(n_0_139));
   AOI22X1 i_0_185 (.A(n_0_138), .B(n_0_140), .C(instr[3]), .D(n_0_139), 
      .Y(n_0_134));
   XOR2X1 i_0_209 (.A(ctrl_0_mul_row), .B(n_0_136), .Y(n_0_135));
   OAI21X1 i_0_207 (.A(n_0_135), .B(n_0_153), .C(n_0_134), .Y(rs_regfile[3]));
   HAX1 i_0_1 (.A(ctrl_0_counter_ff), .B(n_0_0), .S(ctrl_0_count_plus1[2]), 
      .CO(n_0_1));
   INVX1 i_0_290 (.A(ctrl_0_count_plus1[2]), .Y(n_0_201));
   AOI22X1 i_0_21 (.A(instr[2]), .B(n_0_42), .C(n_0_41), .D(Mem_data[2]), 
      .Y(n_0_21));
   INVX1 i_0_20 (.A(n_0_21), .Y(n_2));
   DFFPOSX1 \instr_reg[2]  (.CLK(clk), .D(n_2), .Q(instr[2]));
   AOI22X1 i_0_204 (.A(n_0_201), .B(n_0_149), .C(n_0_139), .D(instr[2]), 
      .Y(n_0_131));
   NAND3X1 i_0_206 (.A(n_0_205), .B(ctrl_0_counter_ff), .C(ctrl_0_n_9), .Y(
      n_0_133));
   NAND3X1 i_0_205 (.A(n_0_194), .B(n_0_155), .C(n_0_133), .Y(n_0_132));
   NAND2X1 i_0_203 (.A(n_0_131), .B(n_0_132), .Y(rs_regfile[2]));
   AOI22X1 i_0_19 (.A(instr[1]), .B(n_0_42), .C(n_0_41), .D(Mem_data[1]), 
      .Y(n_0_20));
   INVX1 i_0_18 (.A(n_0_20), .Y(n_1));
   DFFPOSX1 \instr_reg[1]  (.CLK(clk), .D(n_1), .Q(instr[1]));
   XOR2X1 i_0_202 (.A(ctrl_0_n_9), .B(ctrl_0_counter_ff), .Y(n_0_130));
   AOI22X1 i_0_201 (.A(instr[1]), .B(n_0_139), .C(n_0_130), .D(aluOp[1]), 
      .Y(n_0_129));
   OAI21X1 i_0_200 (.A(n_0_153), .B(n_0_200), .C(n_0_129), .Y(rs_regfile[1]));
   AOI22X1 i_0_15 (.A(instr[0]), .B(n_0_42), .C(n_0_41), .D(Mem_data[0]), 
      .Y(n_0_19));
   INVX1 i_0_14 (.A(n_0_19), .Y(n_0));
   DFFPOSX1 \instr_reg[0]  (.CLK(clk), .D(n_0), .Q(instr[0]));
   AOI22X1 i_0_199 (.A(n_0_204), .B(n_0_149), .C(n_0_139), .D(instr[0]), 
      .Y(n_0_128));
   OAI21X1 i_0_198 (.A(n_0_138), .B(n_0_193), .C(n_0_128), .Y(rs_regfile[0]));
   INVX1 i_0_264 (.A(n_0_190), .Y(n_0_18));
   MUX2X1 i_0_197 (.A(ctrl_0_count_plus1[2]), .B(ctrl_0_counter_ff), .S(n_0_18), 
      .Y(n_0_127));
   XOR2X1 i_0_196 (.A(instr[5]), .B(instr[4]), .Y(n_0_126));
   NOR3X1 i_0_195 (.A(n_0_192), .B(n_0_127), .C(n_0_126), .Y(n_0_125));
   NAND2X1 i_0_194 (.A(n_0_18), .B(n_0_1), .Y(n_0_124));
   XOR2X1 i_0_193 (.A(ctrl_0_mul_row), .B(n_0_124), .Y(n_0_123));
   XNOR2X1 i_0_190 (.A(n_0_125), .B(n_0_123), .Y(n_0_120));
   AOI21X1 i_0_179 (.A(instr[5]), .B(n_0_206), .C(n_0_196), .Y(n_0_121));
   NAND2X1 i_0_189 (.A(n_0_120), .B(n_0_121), .Y(n_0_119));
   NAND2X1 i_0_192 (.A(n_0_197), .B(n_0_195), .Y(n_0_122));
   AOI22X1 i_0_31 (.A(instr[7]), .B(n_0_42), .C(n_0_41), .D(Mem_data[7]), 
      .Y(n_0_26));
   INVX1 i_0_30 (.A(n_0_26), .Y(n_7));
   DFFPOSX1 \instr_reg[7]  (.CLK(clk), .D(n_7), .Q(instr[7]));
   NAND3X1 i_0_188 (.A(n_0_193), .B(n_0_122), .C(instr[7]), .Y(n_0_118));
   NAND2X1 i_0_171 (.A(instr[10]), .B(instr[9]), .Y(n_0_117));
   NOR3X1 i_0_169 (.A(n_0_209), .B(n_0_117), .C(instr[11]), .Y(n_0_115));
   AOI21X1 i_0_184 (.A(n_0_150), .B(n_0_194), .C(n_0_115), .Y(n_0_114));
   NAND3X1 i_0_183 (.A(n_0_119), .B(n_0_118), .C(n_0_114), .Y(rd_regfile[3]));
   NOR2X1 i_0_168 (.A(n_0_115), .B(n_0_121), .Y(n_0_110));
   NOR2X1 i_0_181 (.A(n_0_125), .B(n_0_122), .Y(n_0_112));
   OAI21X1 i_0_182 (.A(n_0_126), .B(n_0_192), .C(n_0_127), .Y(n_0_113));
   AOI22X1 i_0_178 (.A(instr[6]), .B(n_0_110), .C(n_0_112), .D(n_0_113), 
      .Y(n_0_109));
   OAI21X1 i_0_180 (.A(ctrl_0_mul_row), .B(ctrl_0_mul_phase), .C(n_0_140), 
      .Y(n_0_111));
   NAND2X1 i_0_177 (.A(n_0_109), .B(n_0_111), .Y(rd_regfile[2]));
   NAND2X1 i_0_175 (.A(n_0_192), .B(instr[5]), .Y(n_0_107));
   NOR2X1 i_0_238 (.A(ctrl_0_n_9), .B(ctrl_0_mul_row), .Y(n_0_160));
   AOI21X1 i_0_174 (.A(n_0_160), .B(n_0_194), .C(n_0_107), .Y(n_0_106));
   AOI21X1 i_0_173 (.A(n_0_106), .B(n_0_111), .C(n_0_115), .Y(n_0_105));
   MUX2X1 i_0_176 (.A(ctrl_0_count_plus1[1]), .B(ctrl_0_mul_phase), .S(n_0_18), 
      .Y(n_0_108));
   OAI21X1 i_0_172 (.A(n_0_108), .B(n_0_122), .C(n_0_105), .Y(rd_regfile[1]));
   AOI22X1 i_0_118 (.A(ctrl_0_n_9), .B(n_0_190), .C(n_0_110), .D(instr[4]), 
      .Y(n_0_102));
   OR2X1 i_0_153 (.A(n_0_205), .B(ctrl_0_counter_ff), .Y(n_0_104));
   AOI21X1 i_0_152 (.A(n_0_104), .B(n_0_194), .C(n_0_181), .Y(n_0_103));
   OAI21X1 i_0_103 (.A(n_0_103), .B(ctrl_0_n_9), .C(n_0_102), .Y(rd_regfile[0]));
   MUX2X1 i_0_167 (.A(ALU_acc[11]), .B(rd_data[11]), .S(n_0_194), .Y(n_0_101));
   NAND2X1 i_0_213 (.A(n_0_173), .B(n_0_209), .Y(n_0_143));
   INVX1 i_0_299 (.A(instr[9]), .Y(n_0_210));
   OAI21X1 i_0_212 (.A(n_0_210), .B(instr[10]), .C(n_0_143), .Y(n_0_142));
   AOI21X1 i_0_143 (.A(n_0_142), .B(n_0_208), .C(n_0_191), .Y(n_0_89));
   NAND2X1 i_0_142 (.A(n_0_89), .B(n_0_46), .Y(n_0_88));
   NOR2X1 i_0_140 (.A(n_0_101), .B(n_0_88), .Y(A_value[11]));
   MUX2X1 i_0_165 (.A(ALU_acc[10]), .B(rd_data[10]), .S(n_0_194), .Y(n_0_100));
   NOR2X1 i_0_139 (.A(n_0_100), .B(n_0_88), .Y(A_value[10]));
   MUX2X1 i_0_163 (.A(ALU_acc[9]), .B(rd_data[9]), .S(n_0_194), .Y(n_0_99));
   NOR2X1 i_0_138 (.A(n_0_99), .B(n_0_88), .Y(A_value[9]));
   MUX2X1 i_0_161 (.A(ALU_acc[8]), .B(rd_data[8]), .S(n_0_194), .Y(n_0_98));
   NOR2X1 i_0_137 (.A(n_0_98), .B(n_0_88), .Y(A_value[8]));
   MUX2X1 i_0_159 (.A(ALU_acc[7]), .B(rd_data[7]), .S(n_0_194), .Y(n_0_97));
   NOR2X1 i_0_136 (.A(n_0_97), .B(n_0_88), .Y(A_value[7]));
   MUX2X1 i_0_157 (.A(ALU_acc[6]), .B(rd_data[6]), .S(n_0_194), .Y(n_0_96));
   NOR2X1 i_0_135 (.A(n_0_96), .B(n_0_88), .Y(A_value[6]));
   MUX2X1 i_0_155 (.A(ALU_acc[5]), .B(rd_data[5]), .S(n_0_194), .Y(n_0_95));
   NOR2X1 i_0_134 (.A(n_0_95), .B(n_0_88), .Y(A_value[5]));
   MUX2X1 i_0_102 (.A(ALU_acc[4]), .B(rd_data[4]), .S(n_0_194), .Y(n_0_94));
   NOR2X1 i_0_133 (.A(n_0_94), .B(n_0_88), .Y(A_value[4]));
   NOR2X1 i_0_220 (.A(n_0_192), .B(instr[5]), .Y(n_0_145));
   NAND2X1 i_0_132 (.A(ctrl_0_mul_row), .B(n_0_145), .Y(n_0_86));
   MUX2X1 i_0_151 (.A(ALU_acc[3]), .B(rd_data[3]), .S(n_0_194), .Y(n_0_93));
   OAI21X1 i_0_131 (.A(n_0_88), .B(n_0_93), .C(n_0_86), .Y(A_value[3]));
   NAND2X1 i_0_130 (.A(ctrl_0_counter_ff), .B(n_0_145), .Y(n_0_85));
   MUX2X1 i_0_149 (.A(ALU_acc[2]), .B(rd_data[2]), .S(n_0_194), .Y(n_0_92));
   OAI21X1 i_0_129 (.A(n_0_88), .B(n_0_92), .C(n_0_85), .Y(A_value[2]));
   NOR2X1 i_0_223 (.A(n_0_193), .B(n_0_155), .Y(n_0_154));
   NOR3X1 i_0_128 (.A(n_0_18), .B(n_0_136), .C(ctrl_0_mul_row), .Y(n_0_84));
   OAI21X1 i_0_127 (.A(ctrl_0_mul_phase), .B(ctrl_0_n_9), .C(ctrl_0_counter_ff), 
      .Y(n_0_83));
   AOI22X1 i_0_126 (.A(ctrl_0_mul_row), .B(n_0_154), .C(n_0_84), .D(n_0_83), 
      .Y(n_0_82));
   MUX2X1 i_0_147 (.A(ALU_acc[1]), .B(rd_data[1]), .S(n_0_194), .Y(n_0_91));
   INVX1 i_0_146 (.A(n_0_91), .Y(Tx_data[1]));
   INVX1 i_0_141 (.A(n_0_88), .Y(n_0_87));
   AOI22X1 i_0_125 (.A(ctrl_0_mul_phase), .B(n_0_145), .C(Tx_data[1]), .D(n_0_87), 
      .Y(n_0_81));
   NAND2X1 i_0_124 (.A(n_0_82), .B(n_0_81), .Y(A_value[1]));
   MUX2X1 i_0_145 (.A(ALU_acc[0]), .B(rd_data[0]), .S(n_0_194), .Y(n_0_90));
   INVX1 i_0_144 (.A(n_0_90), .Y(Tx_data[0]));
   NAND2X1 i_0_123 (.A(Tx_data[0]), .B(n_0_87), .Y(n_0_80));
   XOR2X1 i_0_122 (.A(ctrl_0_counter_ff), .B(ctrl_0_mul_phase), .Y(n_0_79));
   NAND3X1 i_0_121 (.A(n_0_190), .B(n_0_160), .C(n_0_79), .Y(n_0_78));
   AOI22X1 i_0_120 (.A(ctrl_0_counter_ff), .B(n_0_154), .C(n_0_145), .D(
      ctrl_0_n_9), .Y(n_0_77));
   NAND3X1 i_0_119 (.A(n_0_80), .B(n_0_78), .C(n_0_77), .Y(A_value[0]));
   NAND2X1 i_0_64 (.A(n_0_188), .B(n_0_173), .Y(n_0_76));
   AND2X1 i_0_117 (.A(n_0_76), .B(rs_data[11]), .Y(B_value[11]));
   AND2X1 i_0_116 (.A(n_0_76), .B(rs_data[10]), .Y(B_value[10]));
   AND2X1 i_0_115 (.A(n_0_76), .B(rs_data[9]), .Y(B_value[9]));
   AND2X1 i_0_114 (.A(n_0_76), .B(rs_data[8]), .Y(B_value[8]));
   AND2X1 i_0_113 (.A(n_0_76), .B(rs_data[7]), .Y(B_value[7]));
   AND2X1 i_0_112 (.A(n_0_76), .B(rs_data[6]), .Y(B_value[6]));
   AND2X1 i_0_111 (.A(n_0_76), .B(rs_data[5]), .Y(B_value[5]));
   AND2X1 i_0_110 (.A(n_0_76), .B(rs_data[4]), .Y(B_value[4]));
   MUX2X1 i_0_109 (.A(rs_data[3]), .B(instr[3]), .S(n_0_76), .Y(n_0_75));
   INVX1 i_0_108 (.A(n_0_75), .Y(B_value[3]));
   MUX2X1 i_0_107 (.A(rs_data[2]), .B(instr[2]), .S(n_0_76), .Y(n_0_74));
   INVX1 i_0_106 (.A(n_0_74), .Y(B_value[2]));
   MUX2X1 i_0_105 (.A(rs_data[1]), .B(instr[1]), .S(n_0_76), .Y(n_0_73));
   INVX1 i_0_104 (.A(n_0_73), .Y(B_value[1]));
   MUX2X1 i_0_63 (.A(rs_data[0]), .B(instr[0]), .S(n_0_76), .Y(n_0_72));
   INVX1 i_0_62 (.A(n_0_72), .Y(B_value[0]));
   OAI21X1 i_0_214 (.A(instr[5]), .B(n_0_192), .C(n_0_198), .Y(n_0_144));
   NOR2X1 i_0_170 (.A(n_0_117), .B(instr[11]), .Y(n_0_116));
   NOR2X1 i_0_61 (.A(n_0_144), .B(n_0_116), .Y(n_0_71));
   AOI22X1 i_0_98 (.A(Mem_data[11]), .B(n_0_144), .C(n_0_71), .D(ALU_value[11]), 
      .Y(n_0_68));
   NOR3X1 i_0_100 (.A(n_0_117), .B(instr[11]), .C(instr[8]), .Y(n_0_70));
   NAND2X1 i_0_99 (.A(rd_data[11]), .B(n_0_70), .Y(n_0_69));
   NAND2X1 i_0_97 (.A(n_0_68), .B(n_0_69), .Y(WD_regfile[11]));
   AOI22X1 i_0_96 (.A(Mem_data[10]), .B(n_0_144), .C(n_0_71), .D(ALU_value[10]), 
      .Y(n_0_67));
   NAND2X1 i_0_95 (.A(n_0_67), .B(n_0_69), .Y(WD_regfile[10]));
   AOI22X1 i_0_94 (.A(instr[7]), .B(n_0_115), .C(n_0_70), .D(rd_data[10]), 
      .Y(n_0_66));
   AOI22X1 i_0_93 (.A(Mem_data[9]), .B(n_0_144), .C(n_0_71), .D(ALU_value[9]), 
      .Y(n_0_65));
   NAND2X1 i_0_92 (.A(n_0_66), .B(n_0_65), .Y(WD_regfile[9]));
   AOI22X1 i_0_91 (.A(instr[6]), .B(n_0_115), .C(n_0_70), .D(rd_data[9]), 
      .Y(n_0_64));
   AOI22X1 i_0_90 (.A(Mem_data[8]), .B(n_0_144), .C(n_0_71), .D(ALU_value[8]), 
      .Y(n_0_63));
   NAND2X1 i_0_89 (.A(n_0_64), .B(n_0_63), .Y(WD_regfile[8]));
   AOI22X1 i_0_88 (.A(instr[5]), .B(n_0_115), .C(n_0_70), .D(rd_data[8]), 
      .Y(n_0_62));
   AOI22X1 i_0_87 (.A(Mem_data[7]), .B(n_0_144), .C(n_0_71), .D(ALU_value[7]), 
      .Y(n_0_61));
   NAND2X1 i_0_86 (.A(n_0_62), .B(n_0_61), .Y(WD_regfile[7]));
   AOI22X1 i_0_85 (.A(instr[4]), .B(n_0_115), .C(n_0_70), .D(rd_data[7]), 
      .Y(n_0_60));
   AOI22X1 i_0_84 (.A(Mem_data[6]), .B(n_0_144), .C(n_0_71), .D(ALU_value[6]), 
      .Y(n_0_59));
   NAND2X1 i_0_83 (.A(n_0_60), .B(n_0_59), .Y(WD_regfile[6]));
   AOI22X1 i_0_82 (.A(instr[3]), .B(n_0_115), .C(n_0_70), .D(rd_data[6]), 
      .Y(n_0_58));
   AOI22X1 i_0_81 (.A(Mem_data[5]), .B(n_0_144), .C(n_0_71), .D(ALU_value[5]), 
      .Y(n_0_57));
   NAND2X1 i_0_80 (.A(n_0_58), .B(n_0_57), .Y(WD_regfile[5]));
   AOI22X1 i_0_79 (.A(instr[2]), .B(n_0_115), .C(n_0_70), .D(rd_data[5]), 
      .Y(n_0_56));
   AOI22X1 i_0_78 (.A(Mem_data[4]), .B(n_0_144), .C(n_0_71), .D(ALU_value[4]), 
      .Y(n_0_55));
   NAND2X1 i_0_77 (.A(n_0_56), .B(n_0_55), .Y(WD_regfile[4]));
   AOI22X1 i_0_76 (.A(instr[1]), .B(n_0_115), .C(n_0_70), .D(rd_data[4]), 
      .Y(n_0_54));
   AOI22X1 i_0_75 (.A(Mem_data[3]), .B(n_0_144), .C(n_0_71), .D(ALU_value[3]), 
      .Y(n_0_53));
   NAND2X1 i_0_74 (.A(n_0_54), .B(n_0_53), .Y(WD_regfile[3]));
   AOI22X1 i_0_73 (.A(instr[0]), .B(n_0_115), .C(n_0_70), .D(rd_data[3]), 
      .Y(n_0_52));
   AOI22X1 i_0_72 (.A(Mem_data[2]), .B(n_0_144), .C(n_0_71), .D(ALU_value[2]), 
      .Y(n_0_51));
   NAND2X1 i_0_71 (.A(n_0_52), .B(n_0_51), .Y(WD_regfile[2]));
   NAND2X1 i_0_70 (.A(ALU_value[1]), .B(n_0_71), .Y(n_0_50));
   AOI22X1 i_0_69 (.A(rd_data[2]), .B(n_0_70), .C(n_0_144), .D(Mem_data[1]), 
      .Y(n_0_49));
   NAND2X1 i_0_68 (.A(n_0_50), .B(n_0_49), .Y(WD_regfile[1]));
   NAND2X1 i_0_67 (.A(ALU_value[0]), .B(n_0_71), .Y(n_0_48));
   AOI22X1 i_0_66 (.A(rd_data[1]), .B(n_0_70), .C(n_0_144), .D(Mem_data[0]), 
      .Y(n_0_47));
   NAND2X1 i_0_65 (.A(n_0_48), .B(n_0_47), .Y(WD_regfile[0]));
   NAND3X1 i_0_239 (.A(inout_sw), .B(n_0_197), .C(n_0_189), .Y(n_0_161));
   NOR2X1 i_0_271 (.A(n_0_187), .B(ctrl_0_mul_phase), .Y(n_0_183));
   NAND2X1 i_0_237 (.A(n_0_183), .B(n_0_160), .Y(n_0_159));
   AOI21X1 i_0_236 (.A(n_0_18), .B(n_0_159), .C(ctrl_0_counter_ff), .Y(n_0_158));
   NAND3X1 i_0_235 (.A(ctrl_0_counter_ff), .B(ctrl_0_mul_phase), .C(
      ctrl_0_mul_row), .Y(n_0_157));
   AOI21X1 i_0_234 (.A(n_0_157), .B(n_0_194), .C(n_0_158), .Y(n_0_156));
   AOI21X1 i_0_233 (.A(n_0_161), .B(n_0_156), .C(n_0_203), .Y(ctrl_0_n_15));
   DFFPOSX1 ctrl_0_inout_sw_reg (.CLK(clk), .D(ctrl_0_n_15), .Q(inout_sw));
   NAND2X1 i_0_222 (.A(n_0_18), .B(n_0_187), .Y(n_0_152));
   AOI21X1 i_0_221 (.A(inout_sw), .B(n_0_152), .C(n_0_154), .Y(n_0_151));
   INVX1 i_0_219 (.A(n_0_151), .Y(memwrite));
   INVX1 i_0_260 (.A(n_0_184), .Y(n_0_180));
   AOI21X1 i_0_211 (.A(n_0_144), .B(n_0_180), .C(n_0_149), .Y(n_0_141));
   OAI21X1 i_0_210 (.A(n_0_142), .B(instr[11]), .C(n_0_141), .Y(regwrite));
   NOR2X1 i_0_217 (.A(instr[10]), .B(instr[9]), .Y(n_0_147));
   AOI22X1 i_0_216 (.A(instr[4]), .B(n_0_149), .C(n_0_147), .D(n_0_188), 
      .Y(n_0_146));
   INVX1 i_0_215 (.A(n_0_146), .Y(aluOp[0]));
   INVX1 i_0_166 (.A(n_0_101), .Y(Tx_data[11]));
   INVX1 i_0_164 (.A(n_0_100), .Y(Tx_data[10]));
   INVX1 i_0_162 (.A(n_0_99), .Y(Tx_data[9]));
   INVX1 i_0_160 (.A(n_0_98), .Y(Tx_data[8]));
   INVX1 i_0_158 (.A(n_0_97), .Y(Tx_data[7]));
   INVX1 i_0_156 (.A(n_0_96), .Y(Tx_data[6]));
   INVX1 i_0_154 (.A(n_0_95), .Y(Tx_data[5]));
   INVX1 i_0_101 (.A(n_0_94), .Y(Tx_data[4]));
   INVX1 i_0_150 (.A(n_0_93), .Y(Tx_data[3]));
   INVX1 i_0_148 (.A(n_0_92), .Y(Tx_data[2]));
endmodule

module top_cpu_synth(clk, rst_n, data_in, data_out, sram_addr, memwrite, 
      inout_sw);
   input clk;
   input rst_n;
   input [11:0]data_in;
   output [11:0]data_out;
   output [9:0]sram_addr;
   output memwrite;
   output inout_sw;

   wire [11:0]rd_data;
   wire [11:0]rs_data;
   wire [11:0]alu_product;
   wire alu_m_0_n_0;
   wire alu_m_0_d5;
   wire alu_m_0_n_1;
   wire alu_m_0_d11;
   wire alu_m_0_n_2;
   wire alu_m_0_d19;
   wire alu_m_0_n_3;
   wire alu_m_0_d3;
   wire alu_m_0_n_4;
   wire alu_m_0_d4;
   wire alu_m_0_d10;
   wire alu_m_0_n_5;
   wire alu_m_0_d18;
   wire alu_m_0_n_6;
   wire alu_m_0_d1;
   wire alu_m_0_n_7;
   wire alu_m_0_n_8;
   wire alu_m_0_d2;
   wire alu_m_0_d9;
   wire alu_m_0_n_9;
   wire alu_m_0_d17;
   wire alu_m_0_n_10;
   wire alu_m_0_n_11;
   wire alu_m_0_d0;
   wire alu_m_0_d8;
   wire alu_m_0_n_12;
   wire alu_m_0_n_13;
   wire alu_m_0_d16;
   wire alu_m_0_n_14;
   wire alu_m_0_d7;
   wire alu_m_0_n_15;
   wire alu_m_0_d15;
   wire alu_m_0_n_16;
   wire alu_m_0_n_17;
   wire alu_m_0_d6;
   wire alu_m_0_d14;
   wire alu_m_0_n_18;
   wire alu_m_0_d13;
   wire alu_m_0_n_19;
   wire alu_m_0_n_20;
   wire alu_m_0_d12;
   wire alu_m_0_n_55;
   wire alu_m_0_n_56;
   wire alu_m_0_n_57;
   wire alu_m_0_n_58;
   wire alu_m_0_n_59;
   wire alu_m_0_n_60;
   wire alu_m_0_n_61;
   wire alu_m_0_n_62;
   wire alu_m_0_carry;
   wire alu_a_0_n_1;
   wire [11:0]ALU_value;
   wire alu_a_0_n_2;
   wire alu_a_0_n_3;
   wire alu_a_0_n_4;
   wire alu_a_0_n_5;
   wire alu_a_0_n_6;
   wire alu_a_0_n_7;
   wire alu_a_0_n_8;
   wire alu_a_0_n_9;
   wire alu_a_0_carry;
   wire [11:0]ALU_acc;
   wire [1:0]aluOp;
   wire regwrite;
   wire [11:0]WD_regfile;
   wire [11:0]B_value;
   wire [11:0]A_value;
   wire [3:0]rd_regfile;
   wire [3:0]rs_regfile;
   wire alu_m_0_n_54;
   wire alu_m_0_n_53;
   wire alu_m_0_n_52;
   wire alu_m_0_n_51;
   wire alu_m_0_n_50;
   wire alu_m_0_n_49;
   wire alu_m_0_n_48;
   wire alu_m_0_n_47;
   wire alu_m_0_n_46;
   wire alu_m_0_n_45;
   wire alu_m_0_n_44;
   wire alu_m_0_n_43;
   wire alu_m_0_n_42;
   wire alu_m_0_n_41;
   wire alu_m_0_n_40;
   wire alu_m_0_n_39;
   wire alu_m_0_n_38;
   wire alu_m_0_n_37;
   wire alu_m_0_n_36;
   wire alu_m_0_n_35;
   wire alu_m_0_n_34;
   wire alu_m_0_n_33;
   wire alu_m_0_n_32;
   wire alu_m_0_n_31;
   wire alu_m_0_pp;
   wire alu_m_0_n_30;
   wire alu_m_0_n_29;
   wire alu_m_0_n_28;
   wire alu_m_0_n_27;
   wire alu_m_0_n_26;
   wire alu_m_0_n_25;
   wire alu_m_0_n_24;
   wire alu_m_0_n_23;
   wire alu_m_0_n_22;
   wire alu_m_0_n_21;
   wire alu_n_0;
   wire alu_n_1;
   wire alu_n_2;
   wire alu_n_3;
   wire alu_n_4;
   wire alu_n_5;
   wire alu_n_6;
   wire alu_n_7;
   wire alu_n_8;
   wire alu_n_9;
   wire alu_n_10;
   wire alu_n_11;
   wire n_0_1_0;
   wire n_0_1_1;
   wire n_0_1_2;
   wire alu_a_0_n_19;
   wire n_0_1_3;
   wire alu_a_0_n_18;
   wire n_0_1_4;
   wire alu_a_0_n_17;
   wire n_0_1_5;
   wire alu_a_0_n_16;
   wire n_0_1_6;
   wire alu_a_0_n_15;
   wire n_0_1_7;
   wire alu_a_0_n_14;
   wire n_0_1_8;
   wire alu_a_0_n_13;
   wire n_0_1_9;
   wire alu_a_0_n_12;
   wire n_0_1_10;
   wire alu_a_0_n_11;
   wire n_0_1_11;
   wire alu_a_0_n_10;
   wire n_0_1_12;
   wire alu_a_0_n_0;
   wire n_0_1_13;
   wire n_0_1_14;
   wire n_0_1_15;

   REGFILE regfile (.clk(clk), .rs_regfile(rs_regfile), .regwrite(regwrite), 
      .rd_regfile(rd_regfile), .WD_regfile(WD_regfile), .rs_data(rs_data), 
      .rd_data(rd_data));
   NAND2X1 i_0_1_29 (.A(B_value[2]), .B(rd_data[5]), .Y(alu_m_0_n_26));
   AND2X1 i_0_1_0 (.A(B_value[3]), .B(rd_data[4]), .Y(alu_m_0_n_54));
   AND2X1 i_0_1_6 (.A(B_value[4]), .B(rd_data[3]), .Y(alu_m_0_n_48));
   FAX1 alu_m_0_u_d5 (.A(alu_m_0_n_26), .B(alu_m_0_n_54), .CI(alu_m_0_n_48), 
      .S(alu_m_0_n_1), .CO(alu_m_0_d5));
   NAND2X1 i_0_1_1 (.A(B_value[3]), .B(rd_data[5]), .Y(alu_m_0_n_53));
   AND2X1 i_0_1_7 (.A(B_value[4]), .B(rd_data[4]), .Y(alu_m_0_n_47));
   FAX1 alu_m_0_u_d11 (.A(alu_m_0_d5), .B(alu_m_0_n_53), .CI(alu_m_0_n_47), 
      .S(alu_m_0_n_2), .CO(alu_m_0_d11));
   NAND2X1 i_0_1_8 (.A(B_value[4]), .B(rd_data[5]), .Y(alu_m_0_n_46));
   NAND2X1 i_0_1_12 (.A(B_value[5]), .B(rd_data[4]), .Y(alu_m_0_n_42));
   FAX1 alu_m_0_u_d19 (.A(alu_m_0_d11), .B(alu_m_0_n_46), .CI(alu_m_0_n_42), 
      .S(alu_m_0_n_3), .CO(alu_m_0_d19));
   AND2X1 i_0_1_13 (.A(B_value[5]), .B(rd_data[5]), .Y(alu_m_0_n_41));
   NAND2X1 i_0_1_18 (.A(B_value[1]), .B(rd_data[5]), .Y(alu_m_0_n_36));
   AND2X1 i_0_1_30 (.A(B_value[2]), .B(rd_data[4]), .Y(alu_m_0_n_25));
   AND2X1 i_0_1_2 (.A(B_value[3]), .B(rd_data[3]), .Y(alu_m_0_n_52));
   FAX1 alu_m_0_u_d3 (.A(alu_m_0_n_36), .B(alu_m_0_n_25), .CI(alu_m_0_n_52), 
      .S(alu_m_0_n_4), .CO(alu_m_0_d3));
   AND2X1 i_0_1_9 (.A(B_value[4]), .B(rd_data[2]), .Y(alu_m_0_n_45));
   NAND2X1 i_0_1_14 (.A(B_value[5]), .B(rd_data[1]), .Y(alu_m_0_n_40));
   OR2X1 alu_m_0_u_d4_c (.A(alu_m_0_n_45), .B(alu_m_0_n_40), .Y(alu_m_0_d4));
   FAX1 alu_m_0_u_d10 (.A(alu_m_0_d3), .B(alu_m_0_d4), .CI(alu_m_0_n_1), 
      .S(alu_m_0_n_5), .CO(alu_m_0_d10));
   NAND2X1 i_0_1_15 (.A(B_value[5]), .B(rd_data[3]), .Y(alu_m_0_n_39));
   FAX1 alu_m_0_u_d18 (.A(alu_m_0_d10), .B(alu_m_0_n_2), .CI(alu_m_0_n_39), 
      .S(alu_m_0_n_6), .CO(alu_m_0_d18));
   NAND2X1 i_0_1_24 (.A(B_value[0]), .B(rd_data[5]), .Y(alu_m_0_pp));
   AND2X1 i_0_1_19 (.A(B_value[1]), .B(rd_data[4]), .Y(alu_m_0_n_35));
   AND2X1 i_0_1_31 (.A(B_value[2]), .B(rd_data[3]), .Y(alu_m_0_n_24));
   FAX1 alu_m_0_u_d1 (.A(alu_m_0_pp), .B(alu_m_0_n_35), .CI(alu_m_0_n_24), 
      .S(alu_m_0_n_7), .CO(alu_m_0_d1));
   AND2X1 i_0_1_3 (.A(B_value[3]), .B(rd_data[2]), .Y(alu_m_0_n_51));
   AND2X1 i_0_1_10 (.A(B_value[4]), .B(rd_data[1]), .Y(alu_m_0_n_44));
   HAX1 alu_m_0_u_d2 (.A(alu_m_0_n_51), .B(alu_m_0_n_44), .S(alu_m_0_n_8), 
      .CO(alu_m_0_d2));
   FAX1 alu_m_0_u_d9 (.A(alu_m_0_d1), .B(alu_m_0_d2), .CI(alu_m_0_n_4), .S(
      alu_m_0_n_9), .CO(alu_m_0_d9));
   NAND2X1 i_0_1_16 (.A(B_value[5]), .B(rd_data[2]), .Y(alu_m_0_n_38));
   FAX1 alu_m_0_u_d17 (.A(alu_m_0_d9), .B(alu_m_0_n_5), .CI(alu_m_0_n_38), 
      .S(alu_m_0_n_10), .CO(alu_m_0_d17));
   AND2X1 i_0_1_25 (.A(B_value[0]), .B(rd_data[4]), .Y(alu_m_0_n_30));
   AND2X1 i_0_1_20 (.A(B_value[1]), .B(rd_data[3]), .Y(alu_m_0_n_34));
   HAX1 alu_m_0_u_d0 (.A(alu_m_0_n_30), .B(alu_m_0_n_34), .S(alu_m_0_n_11), 
      .CO(alu_m_0_d0));
   FAX1 alu_m_0_u_d8 (.A(alu_m_0_d0), .B(alu_m_0_n_7), .CI(alu_m_0_n_8), 
      .S(alu_m_0_n_12), .CO(alu_m_0_d8));
   XNOR2X1 alu_m_0_u_d4_s (.A(alu_m_0_n_45), .B(alu_m_0_n_40), .Y(alu_m_0_n_13));
   FAX1 alu_m_0_u_d16 (.A(alu_m_0_d8), .B(alu_m_0_n_9), .CI(alu_m_0_n_13), 
      .S(alu_m_0_n_14), .CO(alu_m_0_d16));
   AND2X1 i_0_1_32 (.A(B_value[2]), .B(rd_data[2]), .Y(alu_m_0_n_23));
   AND2X1 i_0_1_4 (.A(B_value[3]), .B(rd_data[1]), .Y(alu_m_0_n_50));
   FAX1 alu_m_0_u_d7 (.A(alu_m_0_n_11), .B(alu_m_0_n_23), .CI(alu_m_0_n_50), 
      .S(alu_m_0_n_15), .CO(alu_m_0_d7));
   NAND2X1 i_0_1_17 (.A(rd_data[0]), .B(B_value[5]), .Y(alu_m_0_n_37));
   FAX1 alu_m_0_u_d15 (.A(alu_m_0_d7), .B(alu_m_0_n_12), .CI(alu_m_0_n_37), 
      .S(alu_m_0_n_16), .CO(alu_m_0_d15));
   AND2X1 i_0_1_26 (.A(B_value[0]), .B(rd_data[3]), .Y(alu_m_0_n_29));
   AND2X1 i_0_1_21 (.A(B_value[1]), .B(rd_data[2]), .Y(alu_m_0_n_33));
   HAX1 alu_m_0_u_d6 (.A(alu_m_0_n_29), .B(alu_m_0_n_33), .S(alu_m_0_n_17), 
      .CO(alu_m_0_d6));
   AND2X1 i_0_1_11 (.A(rd_data[0]), .B(B_value[4]), .Y(alu_m_0_n_43));
   FAX1 alu_m_0_u_d14 (.A(alu_m_0_d6), .B(alu_m_0_n_15), .CI(alu_m_0_n_43), 
      .S(alu_m_0_n_18), .CO(alu_m_0_d14));
   AND2X1 i_0_1_33 (.A(B_value[2]), .B(rd_data[1]), .Y(alu_m_0_n_22));
   AND2X1 i_0_1_5 (.A(rd_data[0]), .B(B_value[3]), .Y(alu_m_0_n_49));
   FAX1 alu_m_0_u_d13 (.A(alu_m_0_n_17), .B(alu_m_0_n_22), .CI(alu_m_0_n_49), 
      .S(alu_m_0_n_19), .CO(alu_m_0_d13));
   AND2X1 i_0_1_27 (.A(B_value[0]), .B(rd_data[2]), .Y(alu_m_0_n_28));
   AND2X1 i_0_1_22 (.A(B_value[1]), .B(rd_data[1]), .Y(alu_m_0_n_32));
   HAX1 alu_m_0_u_d12 (.A(alu_m_0_n_28), .B(alu_m_0_n_32), .S(alu_m_0_n_20), 
      .CO(alu_m_0_d12));
   AND2X1 i_0_1_34 (.A(rd_data[0]), .B(B_value[2]), .Y(alu_m_0_n_21));
   AND2X1 i_0_1_28 (.A(B_value[0]), .B(rd_data[1]), .Y(alu_m_0_n_27));
   AND2X1 i_0_1_23 (.A(rd_data[0]), .B(B_value[1]), .Y(alu_m_0_n_31));
   HAX1 alu_m_0_u_final1 (.A(alu_m_0_n_27), .B(alu_m_0_n_31), .S(alu_product[1]), 
      .CO(alu_m_0_n_0));
   FAX1 alu_m_0_final_carry_2_u_fa (.A(alu_m_0_n_20), .B(alu_m_0_n_21), .CI(
      alu_m_0_n_0), .S(alu_product[2]), .CO(alu_m_0_n_55));
   FAX1 alu_m_0_final_carry_3_u_fa (.A(alu_m_0_d12), .B(alu_m_0_n_19), .CI(
      alu_m_0_n_55), .S(alu_product[3]), .CO(alu_m_0_n_56));
   FAX1 alu_m_0_final_carry_4_u_fa (.A(alu_m_0_d13), .B(alu_m_0_n_18), .CI(
      alu_m_0_n_56), .S(alu_product[4]), .CO(alu_m_0_n_57));
   FAX1 alu_m_0_final_carry_5_u_fa (.A(alu_m_0_d14), .B(alu_m_0_n_16), .CI(
      alu_m_0_n_57), .S(alu_product[5]), .CO(alu_m_0_n_58));
   FAX1 alu_m_0_final_carry_6_u_fa (.A(alu_m_0_d15), .B(alu_m_0_n_14), .CI(
      alu_m_0_n_58), .S(alu_product[6]), .CO(alu_m_0_n_59));
   FAX1 alu_m_0_final_carry_7_u_fa (.A(alu_m_0_d16), .B(alu_m_0_n_10), .CI(
      alu_m_0_n_59), .S(alu_product[7]), .CO(alu_m_0_n_60));
   FAX1 alu_m_0_final_carry_8_u_fa (.A(alu_m_0_d17), .B(alu_m_0_n_6), .CI(
      alu_m_0_n_60), .S(alu_product[8]), .CO(alu_m_0_n_61));
   FAX1 alu_m_0_final_carry_9_u_fa (.A(alu_m_0_d18), .B(alu_m_0_n_3), .CI(
      alu_m_0_n_61), .S(alu_product[9]), .CO(alu_m_0_n_62));
   FAX1 alu_m_0_final_carry_10_u_fa (.A(alu_m_0_d19), .B(alu_m_0_n_41), .CI(
      alu_m_0_n_62), .S(alu_product[10]), .CO(alu_m_0_carry));
   INVX1 i_0_0 (.A(alu_m_0_carry), .Y(alu_product[11]));
   MUX2X1 i_0_1_51 (.A(alu_product[11]), .B(B_value[11]), .S(aluOp[1]), .Y(
      n_0_1_2));
   MUX2X1 i_0_1_71 (.A(alu_product[10]), .B(B_value[10]), .S(aluOp[1]), .Y(
      n_0_1_12));
   XNOR2X1 i_0_1_70 (.A(aluOp[0]), .B(n_0_1_12), .Y(alu_a_0_n_10));
   MUX2X1 i_0_1_69 (.A(alu_product[9]), .B(B_value[9]), .S(aluOp[1]), .Y(
      n_0_1_11));
   XNOR2X1 i_0_1_68 (.A(aluOp[0]), .B(n_0_1_11), .Y(alu_a_0_n_11));
   MUX2X1 i_0_1_67 (.A(alu_product[8]), .B(B_value[8]), .S(aluOp[1]), .Y(
      n_0_1_10));
   XNOR2X1 i_0_1_66 (.A(aluOp[0]), .B(n_0_1_10), .Y(alu_a_0_n_12));
   MUX2X1 i_0_1_65 (.A(alu_product[7]), .B(B_value[7]), .S(aluOp[1]), .Y(n_0_1_9));
   XNOR2X1 i_0_1_64 (.A(aluOp[0]), .B(n_0_1_9), .Y(alu_a_0_n_13));
   MUX2X1 i_0_1_63 (.A(alu_product[6]), .B(B_value[6]), .S(aluOp[1]), .Y(n_0_1_8));
   XNOR2X1 i_0_1_62 (.A(aluOp[0]), .B(n_0_1_8), .Y(alu_a_0_n_14));
   MUX2X1 i_0_1_61 (.A(alu_product[5]), .B(B_value[5]), .S(aluOp[1]), .Y(n_0_1_7));
   XNOR2X1 i_0_1_60 (.A(aluOp[0]), .B(n_0_1_7), .Y(alu_a_0_n_15));
   MUX2X1 i_0_1_59 (.A(alu_product[4]), .B(B_value[4]), .S(aluOp[1]), .Y(n_0_1_6));
   XNOR2X1 i_0_1_58 (.A(aluOp[0]), .B(n_0_1_6), .Y(alu_a_0_n_16));
   MUX2X1 i_0_1_57 (.A(alu_product[3]), .B(B_value[3]), .S(aluOp[1]), .Y(n_0_1_5));
   XNOR2X1 i_0_1_56 (.A(aluOp[0]), .B(n_0_1_5), .Y(alu_a_0_n_17));
   MUX2X1 i_0_1_55 (.A(alu_product[2]), .B(B_value[2]), .S(aluOp[1]), .Y(n_0_1_4));
   XNOR2X1 i_0_1_54 (.A(aluOp[0]), .B(n_0_1_4), .Y(alu_a_0_n_18));
   MUX2X1 i_0_1_53 (.A(alu_product[1]), .B(B_value[1]), .S(aluOp[1]), .Y(n_0_1_3));
   XNOR2X1 i_0_1_52 (.A(aluOp[0]), .B(n_0_1_3), .Y(alu_a_0_n_19));
   INVX1 i_0_1_75 (.A(aluOp[1]), .Y(n_0_1_15));
   OAI21X1 i_0_1_74 (.A(rd_data[0]), .B(n_0_1_15), .C(B_value[0]), .Y(n_0_1_14));
   MUX2X1 i_0_1_73 (.A(aluOp[0]), .B(A_value[0]), .S(n_0_1_14), .Y(n_0_1_13));
   INVX1 i_0_1_72 (.A(n_0_1_13), .Y(alu_a_0_n_0));
   FAX1 alu_a_0_gen_add_1_u_fa (.A(A_value[1]), .B(alu_a_0_n_19), .CI(
      alu_a_0_n_0), .S(ALU_value[1]), .CO(alu_a_0_n_1));
   FAX1 alu_a_0_gen_add_2_u_fa (.A(A_value[2]), .B(alu_a_0_n_18), .CI(
      alu_a_0_n_1), .S(ALU_value[2]), .CO(alu_a_0_n_2));
   FAX1 alu_a_0_gen_add_3_u_fa (.A(A_value[3]), .B(alu_a_0_n_17), .CI(
      alu_a_0_n_2), .S(ALU_value[3]), .CO(alu_a_0_n_3));
   FAX1 alu_a_0_gen_add_4_u_fa (.A(A_value[4]), .B(alu_a_0_n_16), .CI(
      alu_a_0_n_3), .S(ALU_value[4]), .CO(alu_a_0_n_4));
   FAX1 alu_a_0_gen_add_5_u_fa (.A(A_value[5]), .B(alu_a_0_n_15), .CI(
      alu_a_0_n_4), .S(ALU_value[5]), .CO(alu_a_0_n_5));
   FAX1 alu_a_0_gen_add_6_u_fa (.A(A_value[6]), .B(alu_a_0_n_14), .CI(
      alu_a_0_n_5), .S(ALU_value[6]), .CO(alu_a_0_n_6));
   FAX1 alu_a_0_gen_add_7_u_fa (.A(A_value[7]), .B(alu_a_0_n_13), .CI(
      alu_a_0_n_6), .S(ALU_value[7]), .CO(alu_a_0_n_7));
   FAX1 alu_a_0_gen_add_8_u_fa (.A(A_value[8]), .B(alu_a_0_n_12), .CI(
      alu_a_0_n_7), .S(ALU_value[8]), .CO(alu_a_0_n_8));
   FAX1 alu_a_0_gen_add_9_u_fa (.A(A_value[9]), .B(alu_a_0_n_11), .CI(
      alu_a_0_n_8), .S(ALU_value[9]), .CO(alu_a_0_n_9));
   FAX1 alu_a_0_gen_add_10_u_fa (.A(A_value[10]), .B(alu_a_0_n_10), .CI(
      alu_a_0_n_9), .S(ALU_value[10]), .CO(alu_a_0_carry));
   XOR2X1 i_0_1_50 (.A(A_value[11]), .B(alu_a_0_carry), .Y(n_0_1_1));
   XOR2X1 i_0_1_49 (.A(aluOp[0]), .B(n_0_1_1), .Y(n_0_1_0));
   XNOR2X1 i_0_1_48 (.A(n_0_1_2), .B(n_0_1_0), .Y(ALU_value[11]));
   XNOR2X1 i_0_1_47 (.A(A_value[0]), .B(n_0_1_14), .Y(ALU_value[0]));
   AND2X1 i_0_1_46 (.A(aluOp[1]), .B(ALU_value[11]), .Y(alu_n_11));
   DFFPOSX1 \alu_ALU_acc_reg[11]  (.CLK(clk), .D(alu_n_11), .Q(ALU_acc[11]));
   AND2X1 i_0_1_45 (.A(aluOp[1]), .B(ALU_value[10]), .Y(alu_n_10));
   DFFPOSX1 \alu_ALU_acc_reg[10]  (.CLK(clk), .D(alu_n_10), .Q(ALU_acc[10]));
   AND2X1 i_0_1_44 (.A(aluOp[1]), .B(ALU_value[9]), .Y(alu_n_9));
   DFFPOSX1 \alu_ALU_acc_reg[9]  (.CLK(clk), .D(alu_n_9), .Q(ALU_acc[9]));
   AND2X1 i_0_1_43 (.A(aluOp[1]), .B(ALU_value[8]), .Y(alu_n_8));
   DFFPOSX1 \alu_ALU_acc_reg[8]  (.CLK(clk), .D(alu_n_8), .Q(ALU_acc[8]));
   AND2X1 i_0_1_42 (.A(aluOp[1]), .B(ALU_value[7]), .Y(alu_n_7));
   DFFPOSX1 \alu_ALU_acc_reg[7]  (.CLK(clk), .D(alu_n_7), .Q(ALU_acc[7]));
   AND2X1 i_0_1_41 (.A(aluOp[1]), .B(ALU_value[6]), .Y(alu_n_6));
   DFFPOSX1 \alu_ALU_acc_reg[6]  (.CLK(clk), .D(alu_n_6), .Q(ALU_acc[6]));
   AND2X1 i_0_1_40 (.A(aluOp[1]), .B(ALU_value[5]), .Y(alu_n_5));
   DFFPOSX1 \alu_ALU_acc_reg[5]  (.CLK(clk), .D(alu_n_5), .Q(ALU_acc[5]));
   AND2X1 i_0_1_39 (.A(aluOp[1]), .B(ALU_value[4]), .Y(alu_n_4));
   DFFPOSX1 \alu_ALU_acc_reg[4]  (.CLK(clk), .D(alu_n_4), .Q(ALU_acc[4]));
   AND2X1 i_0_1_38 (.A(aluOp[1]), .B(ALU_value[3]), .Y(alu_n_3));
   DFFPOSX1 \alu_ALU_acc_reg[3]  (.CLK(clk), .D(alu_n_3), .Q(ALU_acc[3]));
   AND2X1 i_0_1_37 (.A(aluOp[1]), .B(ALU_value[2]), .Y(alu_n_2));
   DFFPOSX1 \alu_ALU_acc_reg[2]  (.CLK(clk), .D(alu_n_2), .Q(ALU_acc[2]));
   AND2X1 i_0_1_36 (.A(aluOp[1]), .B(ALU_value[1]), .Y(alu_n_1));
   DFFPOSX1 \alu_ALU_acc_reg[1]  (.CLK(clk), .D(alu_n_1), .Q(ALU_acc[1]));
   AND2X1 i_0_1_35 (.A(ALU_value[0]), .B(aluOp[1]), .Y(alu_n_0));
   DFFPOSX1 \alu_ALU_acc_reg[0]  (.CLK(clk), .D(alu_n_0), .Q(ALU_acc[0]));
   CORE core (.rst_n(rst_n), .clk(clk), .Mem_data(data_in), .rs_data(rs_data), 
      .rd_data(rd_data), .ALU_value(ALU_value), .ALU_acc(ALU_acc), .sram_addr(
      sram_addr), .rs_regfile(rs_regfile), .rd_regfile(rd_regfile), .A_value(
      A_value), .B_value(B_value), .WD_regfile(WD_regfile), .inout_sw(inout_sw), 
      .memwrite(memwrite), .regwrite(regwrite), .aluOp(aluOp), .Tx_data(data_out));
endmodule
