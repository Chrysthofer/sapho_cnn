#!/usr/bin/env python3
"""
export_sapho.py
================
Gera pesos aleatórios + stimuli de teste para a CNN portada para SAPHO.

Arquivos produzidos:
  cnn_features/
    conv1_W.txt   (160  floats, 32 filtros x 5 posicoes x 1 canal)
    conv1_b.txt   ( 32  floats)
    conv2_W.txt   (1536 floats, 16 filtros x 3 posicoes x 32 canais)
    conv2_b.txt   ( 16  floats)
  cnn_head/
    dense1_W.txt  (7168 floats, 112 x 64)
    dense1_b.txt  (  64 floats)
    dense2_W.txt  (2048 floats, 64 x 32)
    dense2_b.txt  (  32 floats)
    dense3_W.txt  (  32 floats, 32 x 1)
    dense3_b.txt  (   1 float)

E na raiz do projeto:
    test_input.txt     (N_TEST x 7 floats, uma janela por linha de 7)
    test_expected.txt  (N_TEST floats, predicao numpy)

Sem TensorFlow: numpy puro. A arquitetura ja considera BatchNorm
fundido nas convolucoes (que e a forma correta para inferencia em hardware).
"""

import os
import math
import struct
import numpy as np

# ----------------------------------------------------------------------------
# Configuracao
# ----------------------------------------------------------------------------
ROOT = os.path.dirname(os.path.abspath(__file__))
# .txt de pesos precisam ficar AO LADO do .cmm que os referencia.
# A Aurora coloca o .cmm em <proc>/Software/, entao os .txt vao no mesmo lugar.
FEAT_DIR = os.path.join(ROOT, "cnn_features", "Software")
HEAD_DIR = os.path.join(ROOT, "cnn_head", "Software")

N_WIN  = 7      # comprimento da janela de entrada
N_TEST = 20     # quantas amostras de teste gerar
SEED   = 42

os.makedirs(FEAT_DIR, exist_ok=True)
os.makedirs(HEAD_DIR, exist_ok=True)

rng = np.random.default_rng(SEED)

# ----------------------------------------------------------------------------
# Pesos aleatorios. Escalas pequenas para nao saturar ReLU.
# (BatchNorm ja foi fundida — entao estes sao W_fold, b_fold)
# ----------------------------------------------------------------------------
conv1_W = (rng.standard_normal((32, 5, 1))  * 0.20).astype(np.float32)
conv1_b = (rng.standard_normal( 32        ) * 0.05).astype(np.float32)

conv2_W = (rng.standard_normal((16, 3, 32)) * 0.10).astype(np.float32)
conv2_b = (rng.standard_normal( 16        ) * 0.05).astype(np.float32)

dense1_W = (rng.standard_normal((112, 64)) * 0.05).astype(np.float32)
dense1_b = (rng.standard_normal( 64       ) * 0.05).astype(np.float32)

dense2_W = (rng.standard_normal((64, 32))  * 0.05).astype(np.float32)
dense2_b = (rng.standard_normal( 32       ) * 0.05).astype(np.float32)

dense3_W = (rng.standard_normal((32, 1))   * 0.05).astype(np.float32)
dense3_b = (rng.standard_normal( 1        ) * 0.05).astype(np.float32)

# ----------------------------------------------------------------------------
# Forward em numpy (replica exatamente o que o CMM vai computar)
# ----------------------------------------------------------------------------
def relu(x):
    return np.maximum(0.0, x)

def conv1d_same(x, W, b):
    """
    x:  (in_len, in_ch)
    W:  (out_ch, ksize, in_ch)
    b:  (out_ch,)
    -> (in_len, out_ch)
    """
    in_len, in_ch = x.shape
    out_ch, ksize, _ = W.shape
    pad = ksize // 2
    y = np.zeros((in_len, out_ch), dtype=np.float32)
    for pos in range(in_len):
        for f in range(out_ch):
            acc = float(b[f])
            for k in range(ksize):
                src = pos + k - pad
                if 0 <= src < in_len:
                    for c in range(in_ch):
                        acc += float(x[src, c]) * float(W[f, k, c])
            y[pos, f] = acc
    return y

def dense(x, W, b):
    return x @ W + b

def cnn_forward(x_window):
    x = x_window.reshape(N_WIN, 1).astype(np.float32)
    x = relu(conv1d_same(x, conv1_W, conv1_b))          # (7, 32)
    x = relu(conv1d_same(x, conv2_W, conv2_b))          # (7, 16)
    x = x.flatten()                                     # (112,)
    x = relu(dense(x, dense1_W, dense1_b))              # (64,)
    x = relu(dense(x, dense2_W, dense2_b))              # (32,)
    x = dense(x, dense3_W, dense3_b)                    # (1,)
    return float(x[0])

# ----------------------------------------------------------------------------
# Helper de escrita: um valor por linha, decimal
# ----------------------------------------------------------------------------
def write_array(path, arr):
    flat = np.asarray(arr).flatten()
    with open(path, "w") as f:
        for v in flat:
            f.write(f"{float(v):.10f}\n")
    print(f"  {os.path.relpath(path, ROOT):40s}  {flat.size:6d} valores")

# ----------------------------------------------------------------------------
# Gravar pesos
# ----------------------------------------------------------------------------
print("Pesos do cnn_features:")
write_array(os.path.join(FEAT_DIR, "conv1_W.txt"), conv1_W)
write_array(os.path.join(FEAT_DIR, "conv1_b.txt"), conv1_b)
write_array(os.path.join(FEAT_DIR, "conv2_W.txt"), conv2_W)
write_array(os.path.join(FEAT_DIR, "conv2_b.txt"), conv2_b)

print("\nPesos do cnn_head:")
write_array(os.path.join(HEAD_DIR, "dense1_W.txt"), dense1_W)
write_array(os.path.join(HEAD_DIR, "dense1_b.txt"), dense1_b)
write_array(os.path.join(HEAD_DIR, "dense2_W.txt"), dense2_W)
write_array(os.path.join(HEAD_DIR, "dense2_b.txt"), dense2_b)
write_array(os.path.join(HEAD_DIR, "dense3_W.txt"), dense3_W)
write_array(os.path.join(HEAD_DIR, "dense3_b.txt"), dense3_b)

# ----------------------------------------------------------------------------
# Gerar stimuli de teste + predicao de referencia
# ----------------------------------------------------------------------------
print("\nGerando dados de teste (referencia numpy):")
test_inputs = rng.standard_normal((N_TEST, N_WIN)).astype(np.float32)
test_outputs = np.array([cnn_forward(x) for x in test_inputs], dtype=np.float32)

write_array(os.path.join(ROOT, "test_input.txt"),    test_inputs)
write_array(os.path.join(ROOT, "test_expected.txt"), test_outputs)

# ----------------------------------------------------------------------------
# Codificacao SAPHO de float em 32 bits (sign[31] + exp[30:23] + mantissa[22:0]).
# Eh o formato lido pelo testbench Verilog via $fscanf("%d", ...).
#   value = (-1)^sign * mantissa * 2^exponent
#   mantissa: 23 bits unsigned, normalizada para [2^22, 2^23) p/ nao-zero
#   exponent: 8 bits two's complement (-128..127)
# ----------------------------------------------------------------------------
NBMANT = 23
NBEXPO = 8
MANT_MAX = 1 << NBMANT       # 2^23
MANT_MIN = 1 << (NBMANT - 1) # 2^22

def float_to_sapho_bits(v):
    if v == 0.0 or v == -0.0:
        return 0
    sign = 1 if v < 0 else 0
    a = abs(float(v))
    e = int(math.floor(math.log2(a))) - (NBMANT - 1)   # quer a/2^e em [2^22, 2^23)
    m = int(round(a / (2.0 ** e)))
    # Corrige overflow de arredondamento
    if m >= MANT_MAX:
        m >>= 1
        e += 1
    if m < MANT_MIN:                 # underflow de normalizacao
        m <<= 1
        e -= 1
    if e > 127:                      # overflow real -> satura
        e = 127
        m = MANT_MAX - 1
    if e < -128:                     # underflow real -> zero
        return 0
    raw = (sign << 31) | ((e & 0xFF) << 23) | (m & 0x7FFFFF)
    # Converter para signed 32-bit
    if raw & 0x80000000:
        raw -= 0x100000000
    return raw

def sapho_bits_to_float(raw):
    raw = int(raw) & 0xFFFFFFFF
    sign = (raw >> 31) & 1
    e_raw = (raw >> 23) & 0xFF
    m = raw & 0x7FFFFF
    e = e_raw if e_raw < 128 else e_raw - 256
    v = m * (2.0 ** e)
    return -v if sign else v

# ----------------------------------------------------------------------------
# Gravar test_input em formato SAPHO (inteiros decimais 32-bit signed)
# ----------------------------------------------------------------------------
print("\nGravando test_input_sapho.txt (formato inteiro 32-bit do testbench):")
with open(os.path.join(ROOT, "test_input_sapho.txt"), "w") as f:
    for v in test_inputs.flatten():
        f.write(f"{float_to_sapho_bits(float(v))}\n")
print(f"  test_input_sapho.txt                       {test_inputs.size} valores")

# Sanity check: round-trip de algumas amostras
print("\nSanity check do round-trip float<->SAPHO:")
for v in [1.0, -1.0, 0.0, 0.5, 3.14159, -0.001, 100.0]:
    bits = float_to_sapho_bits(v)
    back = sapho_bits_to_float(bits)
    print(f"  {v:+10.6f}  ->  bits={bits:>12d}  ->  {back:+10.6f}  err={abs(v-back):.2e}")

# ----------------------------------------------------------------------------
# Imprimir algumas predicoes para conferencia visual
# ----------------------------------------------------------------------------
print("\nPrimeiras 5 amostras (referencia):")
for i in range(min(5, N_TEST)):
    win = " ".join(f"{v:+.4f}" for v in test_inputs[i])
    print(f"  janela [{win}]  ->  {test_outputs[i]:+.6f}")

print("\nPronto. Use estes .txt no SAPHO/Aurora.")
