# =====================================================================
# CAPTURA DE PANTALLA EN SESION LIMPIA (R) - Apartado 7.2
# =====================================================================
# 1) En RStudio: Session -> Restart R
# 2) Ejecuta estas lineas una a una y realiza la captura de pantalla
#    mostrando: instalacion desde GitHub, caso clinico comun y error.

if (!requireNamespace("remotes", quietly = TRUE)) {
  install.packages("remotes")
}
remotes::install_github("maripr05-cloud/epi2x2", force = TRUE)

library(epi2x2)
?epi2x2

# Caso clinico comun (VP = 11, FP = 34, FN = 2, VN = 294)
epi2x2(VP = 11, FP = 34, FN = 2, VN = 294)

# Error controlado (recuento negativo)
epi2x2(VP = -1, FP = 5, FN = 5, VN = 5)
