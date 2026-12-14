*! version 1.0.0  12dec2026
*! epi2x2: Indicadores de rendimiento diagnostico y asociacion a partir de una tabla 2x2
*! Practica II (Temas 9 y 10) - Software para la Gestion de Bases de Datos

program define epi2x2, rclass
    version 14.0
    syntax [anything(name=args)] [, Level(real 95) HALdane]

    *--- 1. Validacion del nivel de confianza (en porcentaje: 10 a 99.99) ---
    if (missing(`level') | `level' < 10 | `level' > 99.99) {
        display as error "Error: level() debe estar entre 10 y 99.99 (porcentaje)."
        exit 198
    }

    *--- 2. Validacion del numero de argumentos ---
    local n_args : word count `args'
    if (`n_args' != 4) {
        display as error "Error: se requieren exactamente 4 argumentos (vp fp fn vn). Recibidos: `n_args'."
        exit 198
    }

    *--- 3. Validacion de tipo, missing, no negatividad y enteros ---
    local nombres "vp fp fn vn"
    tempname tp fp fn tn
    local sc_list "`tp' `fp' `fn' `tn'"

    forvalues i = 1/4 {
        local tok : word `i' of `args'
        local nom : word `i' of `nombres'
        local sc  : word `i' of `sc_list'

        capture confirm number `tok'
        if (_rc != 0) {
            display as error "Error: `nom' debe ser un numero entero no negativo (recibido: `tok')."
            exit 198
        }

        scalar `sc' = real("`tok'")
        if (missing(`sc')) {
            display as error "Error: `nom' contiene un valor perdido (recibido: `tok')."
            exit 198
        }
        if (`sc' < 0) {
            display as error "Error: `nom' no puede ser negativo (recibido: `tok')."
            exit 198
        }
        if (floor(`sc') != `sc') {
            display as error "Error: `nom' debe ser un numero entero (recibido: `tok')."
            exit 198
        }
    }

    *--- 4. Comprobar tabla vacia ---
    tempname n_tot n1 n0 t_pos t_neg z
    scalar `n_tot' = `tp' + `fp' + `fn' + `tn'
    if (`n_tot' == 0) {
        display as error "Error: la tabla esta vacia (los cuatro recuentos suman 0)."
        exit 198
    }

    scalar `n1'    = `tp' + `fn'
    scalar `n0'    = `fp' + `tn'
    scalar `t_pos' = `tp' + `fp'
    scalar `t_neg' = `fn' + `tn'
    scalar `z'     = invnormal(1 - (1 - `level'/100) / 2)

    *--- 5. Proporciones con IC de Wilson (sin redondeo intermedio) ---
    tempname se se_lb se_ub sp sp_lb sp_ub
    tempname ppv ppv_lb ppv_ub npv npv_lb npv_ub

    _epi2x2_wilson `tp' `n1' `z' "Sensibilidad"
    scalar `se'    = r(est)
    scalar `se_lb' = r(lb)
    scalar `se_ub' = r(ub)

    _epi2x2_wilson `tn' `n0' `z' "Especificidad"
    scalar `sp'    = r(est)
    scalar `sp_lb' = r(lb)
    scalar `sp_ub' = r(ub)

    _epi2x2_wilson `tp' `t_pos' `z' "VPP"
    scalar `ppv'    = r(est)
    scalar `ppv_lb' = r(lb)
    scalar `ppv_ub' = r(ub)

    _epi2x2_wilson `tn' `t_neg' `z' "VPN"
    scalar `npv'    = r(est)
    scalar `npv_lb' = r(lb)
    scalar `npv_ub' = r(ub)

    *--- 6. Indice de Youden (siempre con recuentos originales) ---
    tempname youden
    if (!missing(`se') & !missing(`sp')) {
        scalar `youden' = `se' + `sp' - 1
    }
    else {
        scalar `youden' = .
        display as text "Aviso: Indice de Youden (J) no definido (faltan enfermos o sanos)."
    }

    *--- 7. Preparacion para LR+, LR- y OR (opcion haldane) ---
    local hal_opt = ("`haldane'" != "")
    local has_zero = (`tp' == 0 | `fp' == 0 | `fn' == 0 | `tn' == 0)
    local hal_app = (`hal_opt' == 1 & `has_zero' == 1)

    tempname a b c d m1 m0
    if (`hal_app' == 1) {
        scalar `a' = `tp' + 0.5
        scalar `b' = `fp' + 0.5
        scalar `c' = `fn' + 0.5
        scalar `d' = `tn' + 0.5
        display as text "Aviso: aplicada correccion de Haldane-Anscombe (+0.5) para LR+, LR- y OR."
    }
    else {
        scalar `a' = `tp'
        scalar `b' = `fp'
        scalar `c' = `fn'
        scalar `d' = `tn'
    }
    scalar `m1' = `a' + `c'
    scalar `m0' = `b' + `d'

    *--- 8. LR+ e IC de Katz ---
    tempname lrp lrp_lb lrp_ub var_lrp se_lrp
    if (`m1' > 0 & `m0' > 0 & `b' > 0) {
        scalar `lrp' = (`a' / `m1') / (`b' / `m0')
        if (`a' > 0) {
            scalar `var_lrp' = max(0, 1/`a' - 1/`m1' + 1/`b' - 1/`m0')
            scalar `se_lrp'  = sqrt(`var_lrp')
            scalar `lrp_lb'  = exp(ln(`lrp') - `z' * `se_lrp')
            scalar `lrp_ub'  = exp(ln(`lrp') + `z' * `se_lrp')
        }
        else {
            scalar `lrp_lb' = .
            scalar `lrp_ub' = .
            display as text "Aviso: IC de LR+ no calculable (VP = 0)."
        }
    }
    else {
        scalar `lrp'    = .
        scalar `lrp_lb' = .
        scalar `lrp_ub' = .
        display as text "Aviso: LR+ no definido (denominador igual a 0)."
    }

    *--- 9. LR- e IC de Katz ---
    tempname lrn lrn_lb lrn_ub var_lrn se_lrn
    if (`m1' > 0 & `m0' > 0 & `d' > 0) {
        scalar `lrn' = (`c' / `m1') / (`d' / `m0')
        if (`c' > 0) {
            scalar `var_lrn' = max(0, 1/`c' - 1/`m1' + 1/`d' - 1/`m0')
            scalar `se_lrn'  = sqrt(`var_lrn')
            scalar `lrn_lb'  = exp(ln(`lrn') - `z' * `se_lrn')
            scalar `lrn_ub'  = exp(ln(`lrn') + `z' * `se_lrn')
        }
        else {
            scalar `lrn_lb' = .
            scalar `lrn_ub' = .
            display as text "Aviso: IC de LR- no calculable (FN = 0)."
        }
    }
    else {
        scalar `lrn'    = .
        scalar `lrn_lb' = .
        scalar `lrn_ub' = .
        display as text "Aviso: LR- no definido (denominador igual a 0)."
    }

    *--- 10. Odds Ratio diagnostico (DOR) e IC de Woolf ---
    tempname dor dor_lb dor_ub se_dor
    if (`b' > 0 & `c' > 0) {
        scalar `dor' = (`a' * `d') / (`b' * `c')
        if (`a' > 0 & `d' > 0) {
            scalar `se_dor' = sqrt(1/`a' + 1/`b' + 1/`c' + 1/`d')
            scalar `dor_lb' = exp(ln(`dor') - `z' * `se_dor')
            scalar `dor_ub' = exp(ln(`dor') + `z' * `se_dor')
        }
        else {
            scalar `dor_lb' = .
            scalar `dor_ub' = .
            display as text "Aviso: IC de OR diagnostico no calculable (VP = 0 o VN = 0)."
        }
    }
    else {
        scalar `dor'    = .
        scalar `dor_lb' = .
        scalar `dor_ub' = .
        display as text "Aviso: OR diagnostico no definido (FP = 0 o FN = 0)."
    }

    *--- 11. Salida formateada (4 decimales en pantalla; sin redondear en r()) ---
    local pct = trim(string(`level', "%6.2f"))
    display as text ""
    display as text "{hline 66}"
    display as text "  epi2x2  |  VP=" as result `tp' as text "  FP=" as result `fp' ///
        as text "  FN=" as result `fn' as text "  VN=" as result `tn' ///
        as text "  (N=" as result `n_tot' as text ", IC `pct'%)"
    display as text "{hline 66}"
    display as text "  Indicador                 Estimador      IC `pct'% (Inf - Sup)"
    display as text "{hline 66}"
    display as text "  Sensibilidad              " as result %10.4f `se'     "     [" %9.4f `se_lb'  ", " %9.4f `se_ub'  "]"
    display as text "  Especificidad             " as result %10.4f `sp'     "     [" %9.4f `sp_lb'  ", " %9.4f `sp_ub'  "]"
    display as text "  VPP                       " as result %10.4f `ppv'    "     [" %9.4f `ppv_lb' ", " %9.4f `ppv_ub' "]"
    display as text "  VPN                       " as result %10.4f `npv'    "     [" %9.4f `npv_lb' ", " %9.4f `npv_ub' "]"
    display as text "  LR+                       " as result %10.4f `lrp'    "     [" %9.4f `lrp_lb' ", " %9.4f `lrp_ub' "]"
    display as text "  LR-                       " as result %10.4f `lrn'    "     [" %9.4f `lrn_lb' ", " %9.4f `lrn_ub' "]"
    display as text "  OR diagnostico            " as result %10.4f `dor'    "     [" %9.4f `dor_lb' ", " %9.4f `dor_ub' "]"
    display as text "  Indice de Youden (J)      " as result %10.4f `youden'
    display as text "{hline 66}"

    *--- 12. Resultados almacenados en r() ---
    return scalar tp              = `tp'
    return scalar fp              = `fp'
    return scalar fn              = `fn'
    return scalar tn              = `tn'
    return scalar level           = `level'
    return scalar haldane         = `hal_opt'
    return scalar haldane_applied = `hal_app'

    return scalar se              = `se'
    return scalar se_lb           = `se_lb'
    return scalar se_ub           = `se_ub'

    return scalar sp              = `sp'
    return scalar sp_lb           = `sp_lb'
    return scalar sp_ub           = `sp_ub'

    return scalar ppv             = `ppv'
    return scalar ppv_lb          = `ppv_lb'
    return scalar ppv_ub          = `ppv_ub'

    return scalar npv             = `npv'
    return scalar npv_lb          = `npv_lb'
    return scalar npv_ub          = `npv_ub'

    return scalar lrp             = `lrp'
    return scalar lrp_lb          = `lrp_lb'
    return scalar lrp_ub          = `lrp_ub'

    return scalar lrn             = `lrn'
    return scalar lrn_lb          = `lrn_lb'
    return scalar lrn_ub          = `lrn_ub'

    return scalar dor             = `dor'
    return scalar dor_lb          = `dor_lb'
    return scalar dor_ub          = `dor_ub'

    return scalar youden          = `youden'
    return local  cmd             "epi2x2"
end

program define _epi2x2_wilson, rclass
    args x_sc n_sc z_sc nombre
    tempname x n z p d centro semi
    scalar `x' = scalar(`x_sc')
    scalar `n' = scalar(`n_sc')
    scalar `z' = scalar(`z_sc')

    if (`n' == 0) {
        display as text "Aviso: `nombre' no definido (denominador = 0)."
        return scalar est = .
        return scalar lb  = .
        return scalar ub  = .
        exit
    }

    scalar `p'      = `x' / `n'
    scalar `d'      = 1 + (`z'^2) / `n'
    scalar `centro' = (`p' + (`z'^2) / (2 * `n')) / `d'
    scalar `semi'   = `z' * sqrt(`p' * (1 - `p') / `n' + (`z'^2) / (4 * `n'^2)) / `d'

    return scalar est = `p'
    return scalar lb  = max(0, `centro' - `semi')
    return scalar ub  = min(1, `centro' + `semi')
end
