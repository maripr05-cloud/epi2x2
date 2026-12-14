# CAPTURA DE PANTALLA EN SESION LIMPIA (persona 3)
# 1) En RStudio: Session > Restart R
# 2) Ejecuta estas lineas una a una y haz la captura al final.
#    Cambia USUARIO/REPOSITORIO por los del grupo.

install.packages("remotes")                       # solo si no lo tienes
remotes::install_github("USUARIO/REPOSITORIO")

library(diagnostico2x2)

# Caso clinico comun
diagnostico_2x2(VP = 11, FP = 34, FN = 2, VN = 294)

# Error controlado (recuento negativo)
diagnostico_2x2(VP = -5, FP = 10, FN = 2, VN = 50)
