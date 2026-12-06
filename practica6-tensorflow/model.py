import sys
import numpy as np
import tensorflow as tf

if len(sys.argv) < 2:
    print("Uso: python model.py <ruta_imagen>")
    sys.exit(1)

ruta_imagen = sys.argv[1]

print("Cargando modelo...")
# MobileNetV2 preentrenado en ImageNet (los pesos se descargan la primera vez)
model = tf.keras.applications.MobileNetV2(weights="imagenet")

print("Cargando imagen:", ruta_imagen)
img = tf.keras.utils.load_img(ruta_imagen, target_size=(224, 224))
img_array = tf.keras.utils.img_to_array(img)
img_array = np.expand_dims(img_array, axis=0)
img_array = tf.keras.applications.mobilenet_v2.preprocess_input(img_array)

predicciones = model.predict(img_array)
resultados = tf.keras.applications.mobilenet_v2.decode_predictions(predicciones, top=3)[0]

print("\nPredicciones:")
for _, nombre, probabilidad in resultados:
    print(f"{nombre}: {probabilidad * 100:.2f}%")
