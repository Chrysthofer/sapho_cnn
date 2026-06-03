import numpy as np
import tensorflow as tf

# ==================== CARREGAR DADOS ====================
dataset_path = r"C:\Users\diogo\Desktop\Diogo(Estudos)\Mestrado\RedeNeuralConvolucionalFPGA\ManipulacaoDados\DadosConcatenados\janelamento_7\dataset_completo.npz"

data = np.load(dataset_path)
MatrizAmostras = data['MatrizAmostras']
AmplitudeAssociada = data['AmplitudeReal']
Ocupacao = data['Ocupacao']

N_JANELAMENTO = 7
VALIDATION_SPLIT = 0.1
BATCH_SIZE = 4096  
EPOCHS = 15

# ==================== MODELO ====================
def criar_cnn():
    model = tf.keras.Sequential([
        tf.keras.layers.Reshape((N_JANELAMENTO, 1), input_shape=(N_JANELAMENTO,)),
        tf.keras.layers.Conv1D(filters=32, kernel_size=5, activation='relu', padding='same', input_shape=(N_JANELAMENTO, 1)),
        tf.keras.layers.BatchNormalization(),
        tf.keras.layers.Conv1D(filters=16, kernel_size=3, activation='relu', padding='same'),
        tf.keras.layers.BatchNormalization(),
        tf.keras.layers.Flatten(),
        tf.keras.layers.Dense(64, activation='relu'),
        tf.keras.layers.Dropout(0.3),
        tf.keras.layers.Dense(32, activation='relu'),
        tf.keras.layers.Dropout(0.2),
        tf.keras.layers.Dense(1)
    ])
    model.compile(optimizer='adam', loss='mse', metrics=['mae'])
    return model

# ==================== TREINAR ====================
print("Treinando modelo...")
modelo = criar_cnn()
modelo.summary()

history = modelo.fit(
    MatrizAmostras, AmplitudeAssociada,
    epochs=EPOCHS,
    batch_size=BATCH_SIZE,
    validation_split=VALIDATION_SPLIT,
    verbose=1
)

# Salvar o modelo
modelo.save('cnn_trained.keras')
modelo.save('cnn_trained.h5')
print("Modelo salvo como 'cnn_trained.h5'")