program define epi2x2, rclass

*--- Valores de ejemplo (sustituir por los datos reales) ---
scalar nivel = 0.95
scalar VP = 11
scalar FN = 2
scalar VN = 294
scalar FP =  34

*--- Proporción con IC de Wilson (sin redondear) ---
scalar z = invnormal(1 - (1 - nivel) / 2)

capture program drop wilson
program define wilson, rclass
    args x n nombre
    
    if (`n' == 0) {
        display as error "Aviso: `nombre' no definido: denominador 0."
        return scalar est = .
        return scalar inf = .
        return scalar sup = .
        exit
    }
    
    local p = `x' / `n'
    local d = 1 + (z^2) / `n'
    local centro = (`p' + (z^2) / (2 * `n')) / `d'
    local semi = z * sqrt(`p' * (1 - `p') / `n' + (z^2) / (4 * `n'^2)) / `d'
    
    return scalar est = `p'
    return scalar inf = max(0, `centro' - `semi')
    return scalar sup = min(1, `centro' + `semi')
end

* Ejecución para cada métrica y guardado en escalares
wilson `=VP' `=VP + FN' "Sensibilidad"
scalar se_est = r(est)
scalar se_inf = r(inf)
scalar se_sup = r(sup)

wilson `=VN' `=FP + VN' "Especificidad"
scalar sp_est = r(est)
scalar sp_inf = r(inf)
scalar sp_sup = r(sup)

wilson `=VP' `=VP + FP' "VPP"
scalar vpp_est = r(est)
scalar vpp_inf = r(inf)
scalar vpp_sup = r(sup)

wilson `=VN' `=FN + VN' "VPN"
scalar vpn_est = r(est)
scalar vpn_inf = r(inf)
scalar vpn_sup = r(sup)

* Comprobar si hay enfermos y sanos (equivale a !is.na)
scalar ok = !missing(se_est) & !missing(sp_est)

*--- LR, DOR (Woolf) y Youden ---
if (ok == 1 & sp_est < 1) {
    scalar lrp = se_est / (1 - sp_est)
}
else {
    scalar lrp = .
}

if (ok == 1 & sp_est > 0) {
    scalar lrn = (1 - se_est) / sp_est
}
else {
    scalar lrn = .
}

if (ok == 1 & inlist(sp_est, 0, 1)) {
    display as text "Aviso: Especificidad en el extremo (0 o 1), LR no calculable."
}

*--- Visualización de resultados ---
display "Sensibilidad: " se_est " (" se_inf " - " se_sup ")"
display "Especificidad: " sp_est " (" sp_inf " - " sp_sup ")"
display "VPP: " vpp_est " (" vpp_inf " - " vpp_sup ")"
display "VPN: " vpn_est " (" vpn_inf " - " vpn_sup ")"
display "LR+: " lrp " | LR-: " lrn

end
