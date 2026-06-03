NOP
#PRNAME cnn_head
#NUBITS 32
#NBMANT 23
#NBEXPO 8
#NDSTAC 64
#SDEPTH 16
#NUIOIN 1
#NUIOOU 1
#NUGAIN 128
#arrays dense1_W 2 7168 "dense1_W.txt"
#arrays dense1_b 2 64 "dense1_b.txt"
#arrays dense2_W 2 2048 "dense2_W.txt"
#arrays dense2_b 2 32 "dense2_b.txt"
#arrays dense3_W 2 32 "dense3_W.txt"
#arrays dense3_b 2 1 "dense3_b.txt"
#array buf_flat 2 112
#array buf_d1 2 64
#array buf_d2 2 32
JMP main
@dense1_layer LOD 0
SET jx
@Lwh1 LOD 64
LES jx
JIZ Lwh1end
LOD jx
LDI dense1_b
SET acc
LOD 0
SET ii
@Lwh2 LOD 112
LES ii
JIZ Lwh2end
LOD ii
LDI buf_flat
P_LOD ii
MLT 64
ADD jx
LDI dense1_W
SF_MLT
SET tmp
LOD acc
F_ADD tmp
SET acc
LOD ii
ADD 1
SET ii
JMP Lwh2
@Lwh2end LOD jx
PF_PST_M acc
STI buf_d1
LOD jx
ADD 1
SET jx
JMP Lwh1
@Lwh1end RET
@dense2_layer LOD 0
SET jx
@Lwh3 LOD 32
LES jx
JIZ Lwh3end
LOD jx
LDI dense2_b
SET acc
LOD 0
SET ii
@Lwh4 LOD 64
LES ii
JIZ Lwh4end
LOD ii
LDI buf_d1
P_LOD ii
MLT 32
ADD jx
LDI dense2_W
SF_MLT
SET tmp
LOD acc
F_ADD tmp
SET acc
LOD ii
ADD 1
SET ii
JMP Lwh4
@Lwh4end LOD jx
PF_PST_M acc
STI buf_d2
LOD jx
ADD 1
SET jx
JMP Lwh3
@Lwh3end RET
@dense3_layer LOD 0
LDI dense3_b
SET acc
LOD 0
SET ii
@Lwh5 LOD 32
LES ii
JIZ Lwh5end
LOD ii
LDI buf_d2
P_LOD ii
LDI dense3_W
SF_MLT
SET tmp
LOD acc
F_ADD tmp
SET acc
LOD ii
ADD 1
SET ii
JMP Lwh5
@Lwh5end LOD acc
SET pred
RET
@main @Lwh6 LOD 1
JIZ Lwh6end
LOD 0
SET ii
@Lwh7 LOD 112
LES ii
JIZ Lwh7end
LOD ii
PF_INN 0
STI buf_flat
LOD ii
ADD 1
SET ii
JMP Lwh7
@Lwh7end CAL dense1_layer
CAL dense2_layer
CAL dense3_layer
F2I_M pred
OUT 0
JMP Lwh6
@Lwh6end @fim JMP fim
