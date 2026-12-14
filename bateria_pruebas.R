# BATERIA DE ESCENARIOS DE PRUEBA EN R (persona 3)
# Mismos escenarios que debe ejecutar Stata (persona 5).
# Genera pruebas/resultados_R.csv y pruebas/errores_R.csv
# para la comparativa de la persona 6.

library(diagnostico2x2)

# ---- 1. Escenarios con resultado (normales y casos limite) ----
escenarios <- data.frame(
  escenario = c("Caso clinico comun", "Prueba equilibrada", "FP = 0",
                "FN = 0", "VP = 0", "Sin enfermos", "Sin sanos",
                "Sin positivos", "Sin negativos"),
  VP = c(11, 80, 25, 20,  0,  0, 10,  0,  5),
  FP = c(34, 20,  0,  5, 10, 10,  0,  0, 95),
  FN = c( 2, 10,  5,  0,  5,  0,  5,  5,  0),
  VN = c(294, 90, 70, 75, 85, 90,  0, 95,  0)
)

resultados <- NULL
for (i in seq_len(nrow(escenarios))) {
  e <- escenarios[i, ]
  cat("\n==========", e$escenario, "==========")
  res <- withCallingHandlers(
    diagnostico_2x2(e$VP, e$FP, e$FN, e$VN),
    warning = function(w) {
      cat("Aviso:", conditionMessage(w), "\n")
      invokeRestart("muffleWarning")
    })
  resultados <- rbind(resultados, data.frame(
    escenario = e$escenario, indicador = rownames(res),
    estimador = round(res[, 1], 4), ic_inf = round(res[, 2], 4),
    ic_sup = round(res[, 3], 4), row.names = NULL))
}

# ---- 2. Errores controlados ----
errores <- list(
  "Negativo (VP = -5)"   = list(-5, 10, 2, 50),
  "Decimal (VP = 10.5)"  = list(10.5, 10, 2, 50),
  "Valor ausente (NA)"   = list(NA, 10, 2, 50),
  "Infinito (Inf)"       = list(10, 10, Inf, 50),
  "Texto ('50')"         = list(10, 10, 2, "50"),
  "Tabla vacia"          = list(0, 0, 0, 0)
)
tabla_errores <- data.frame(escenario = names(errores), mensaje = NA)
for (i in seq_along(errores)) {
  tabla_errores$mensaje[i] <- tryCatch(
    { do.call(diagnostico_2x2, errores[[i]]); "SIN ERROR (revisar)" },
    error = function(e) conditionMessage(e))
}
cat("\n========== Errores controlados ==========\n")
print(tabla_errores, right = FALSE)

# ---- 3. Guardar resultados ----
write.csv(resultados, "pruebas/resultados_R.csv", row.names = FALSE)
write.csv(tabla_errores, "pruebas/errores_R.csv", row.names = FALSE)
cat("\nGuardados pruebas/resultados_R.csv y pruebas/errores_R.csv\n")
