# Etapa 2 (Python): lee el CSV producido por la etapa de R
import csv

edades = []
with open("resultado.csv", "r") as archivo:
    lector = csv.DictReader(archivo)
    for fila in lector:
        edades.append(int(fila["edad"]))

promedio = sum(edades) / len(edades)
print("Edades:", edades)
print("Edad promedio:", promedio)
