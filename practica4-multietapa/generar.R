# Etapa 1 (R): genera resultado.csv
datos <- data.frame(
  nombre = c("Ana", "Carlos", "Laura"),
  edad = c(25, 31, 28)
)
datos$edad_doble <- datos$edad * 2
write.csv(datos, "resultado.csv", row.names = FALSE)
print("resultado.csv creado correctamente")
