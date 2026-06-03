NOP
#PRNAME cnn_features
#NUBITS 32
#NBMANT 23
#NBEXPO 8
#NDSTAC 64
#SDEPTH 16
#NUIOIN 1
#NUIOOU 1
#NUGAIN 128
#arrays conv1_W 2 160 "conv1_W.txt"
#arrays conv1_b 2 32 "conv1_b.txt"
#arrays conv2_W 2 1536 "conv2_W.txt"
#arrays conv2_b 2 16 "conv2_b.txt"
#array in_buf 2 7
#array buf_conv1 2 224
LOD 32
SET buf_conv1_arr_size
#array buf_conv2 2 112
LOD 16
SET buf_conv2_arr_size
JMP main
@conv1_layer LOD 0
SET pos
@Lwh1 LOD 7
LES pos
JIZ Lwh1end
LOD 0
SET fx
@Lwh2 LOD 32
LES fx
JIZ Lwh2end
LOD fx
LDI conv1_b
SET acc
LOD 0
SET kx
@Lwh3 LOD 5
LES kx
JIZ Lwh3end
LOD pos
ADD kx
P_NEG_M 2
S_ADD
SET src
LOD 0
LES src
LIN
P_LOD 7
LES src
S_LAN
JIZ Lif1else
LOD src
LDI in_buf
P_LOD fx
MLT 5
ADD kx
LDI conv1_W
SF_MLT
SET tmp
LOD acc
F_ADD tmp
SET acc
@Lif1else LOD kx
ADD 1
SET kx
JMP Lwh3
@Lwh3end LOD  pos
MLT  buf_conv1_arr_size
ADD  fx
PF_PST_M acc
STI buf_conv1
LOD fx
ADD 1
SET fx
JMP Lwh2
@Lwh2end LOD pos
ADD 1
SET pos
JMP Lwh1
@Lwh1end RET
@conv2_layer LOD 0
SET pos
@Lwh4 LOD 7
LES pos
JIZ Lwh4end
LOD 0
SET fx
@Lwh5 LOD 16
LES fx
JIZ Lwh5end
LOD fx
LDI conv2_b
SET acc
LOD 0
SET kx
@Lwh6 LOD 3
LES kx
JIZ Lwh6end
LOD pos
ADD kx
P_NEG_M 1
S_ADD
SET src
LOD 0
LES src
LIN
P_LOD 7
LES src
S_LAN
JIZ Lif2else
LOD 0
SET cx
@Lwh7 LOD 32
LES cx
JIZ Lwh7end
LOD src
MLT buf_conv1_arr_size
ADD cx
LDI buf_conv1
P_LOD fx
MLT 3
ADD kx
MLT 32
ADD cx
LDI conv2_W
SF_MLT
SET tmp
LOD acc
F_ADD tmp
SET acc
LOD cx
ADD 1
SET cx
JMP Lwh7
@Lwh7end @Lif2else LOD kx
ADD 1
SET kx
JMP Lwh6
@Lwh6end LOD  pos
MLT  buf_conv2_arr_size
ADD  fx
PF_PST_M acc
STI buf_conv2
LOD fx
ADD 1
SET fx
JMP Lwh5
@Lwh5end LOD pos
ADD 1
SET pos
JMP Lwh4
@Lwh4end RET
@main @Lwh8 LOD 1
JIZ Lwh8end
LOD 0
SET ii
@Lwh9 LOD 7
LES ii
JIZ Lwh9end
LOD ii
PF_INN 0
STI in_buf
LOD ii
ADD 1
SET ii
JMP Lwh9
@Lwh9end CAL conv1_layer
CAL conv2_layer
LOD 0
SET px
@Lwh10 LOD 7
LES px
JIZ Lwh10end
LOD 0
SET jx
@Lwh11 LOD 16
LES jx
JIZ Lwh11end
LOD px
MLT buf_conv2_arr_size
ADD jx
LDI buf_conv2
F2I
OUT 0
LOD jx
ADD 1
SET jx
JMP Lwh11
@Lwh11end LOD px
ADD 1
SET px
JMP Lwh10
@Lwh10end JMP Lwh8
@Lwh8end @fim JMP fim
