TEXT main.runBranchLoop(SB) /Users/gengyang/Vir-3.0/tests/perf_contract/b06_bench.go
  b06_bench.go:110	0x1000a1390		f9400b90		MOVD 16(R28), R16			
  b06_bench.go:110	0x1000a1394		eb3063ff		CMP R16, RSP				
  b06_bench.go:110	0x1000a1398		54000489		BLS 36(PC)				
  b06_bench.go:110	0x1000a139c		f81d0ffe		MOVD.W R30, -48(RSP)			
  b06_bench.go:110	0x1000a13a0		f81f83fd		MOVD R29, -8(RSP)			
  b06_bench.go:110	0x1000a13a4		d10023fd		SUB $8, RSP, R29			
  b06_bench.go:94	0x1000a13a8		f9001fe0		MOVD R0, 56(RSP)			
  b06_bench.go:111	0x1000a13ac		97ffc935		CALL time.Now(SB)			
  b06_bench.go:112	0x1000a13b0		d503201f		NOOP					
  b06_bench.go:94	0x1000a13b4		f9401fe3		MOVD 56(RSP), R3			
  b06_bench.go:94	0x1000a13b8		b24003e4		ORR $1, ZR, R4				
  b06_bench.go:94	0x1000a13bc		aa1f03e5		MOVD ZR, R5				
  b06_bench.go:94	0x1000a13c0		14000003		JMP 3(PC)				
  b06_bench.go:105	0x1000a13c4		8b0700a5		ADD R7, R5, R5				
  b06_bench.go:94	0x1000a13c8		910004c4		ADD $1, R6, R4				
  b06_bench.go:94	0x1000a13cc		eb04007f		CMP R4, R3				
  b06_bench.go:94	0x1000a13d0		540001eb		BLT 15(PC)				
  b06_bench.go:94	0x1000a13d4		aa0403e6		MOVD R4, R6				
  b06_bench.go:97	0x1000a13d8		aa1f03e7		MOVD ZR, R7				
  b06_bench.go:97	0x1000a13dc		14000002		JMP 2(PC)				
  b06_bench.go:103	0x1000a13e0		910004e7		ADD $1, R7, R7				
  b06_bench.go:97	0x1000a13e4		f100049f		CMP $1, R4				
  b06_bench.go:97	0x1000a13e8		54fffeed		BLE -9(PC)				
  b06_bench.go:97	0x1000a13ec		f10190ff		CMP $100, R7				
  b06_bench.go:97	0x1000a13f0		54fffeaa		BGE -11(PC)				
  b06_bench.go:98	0x1000a13f4		37000064		TBNZ $0, R4, 3(PC)			
  b06_bench.go:98	0x1000a13f8		d341fc84		LSR $1, R4, R4				
  b06_bench.go:99	0x1000a13fc		17fffff9		JMP -7(PC)				
  b06_bench.go:101	0x1000a1400		8b040488		ADD R4<<1, R4, R8			
  b06_bench.go:101	0x1000a1404		91000504		ADD $1, R8, R4				
  b06_bench.go:101	0x1000a1408		17fffff6		JMP -10(PC)				
  b06_bench.go:94	0x1000a140c		f90013e5		MOVD R5, 32(RSP)			
  b06_bench.go:113	0x1000a1410		97ffb560		CALL time.Since(SB)			
  b06_bench.go:114	0x1000a1414		aa0003e1		MOVD R0, R1				
  b06_bench.go:114	0x1000a1418		f94013e0		MOVD 32(RSP), R0			
  b06_bench.go:114	0x1000a141c		f85f83fd		MOVD -8(RSP), R29			
  b06_bench.go:114	0x1000a1420		f84307fe		MOVD.P 48(RSP), R30			
  b06_bench.go:114	0x1000a1424		d65f03c0		RET					
  b06_bench.go:110	0x1000a1428		f90007e0		MOVD R0, 8(RSP)				
  b06_bench.go:110	0x1000a142c		aa1e03e3		MOVD R30, R3				
  b06_bench.go:110	0x1000a1430		97ff4e48		CALL runtime.morestack_noctxt.abi0(SB)	
  b06_bench.go:110	0x1000a1434		f94007e0		MOVD 8(RSP), R0				
  b06_bench.go:110	0x1000a1438		17ffffd6		JMP main.runBranchLoop(SB)		
  b06_bench.go:110	0x1000a143c		00000000		?					
