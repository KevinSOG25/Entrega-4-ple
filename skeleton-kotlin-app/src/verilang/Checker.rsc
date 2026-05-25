module verilang::Checker

import verilang::AST;
import IO;

str tipoBaseStr(TipoBase tb) {
    switch(tb) {
        case tipoInt():     return "Integer";
        case tipoBool():    return "Boolean";
        case tipoChar():    return "Char";
        case tipoStr():     return "String";
        case tipoNombre(n): return n;
    }
    return "?";
}

bool tipoValido(TipoBase tb, set[str] espacios) {
    switch(tb) {
        case tipoInt():     return true;
        case tipoBool():    return true;
        case tipoChar():    return true;
        case tipoStr():     return true;
        case tipoNombre(n): return n in espacios;
    }
    return false;
}

list[TipoBase] basesEnTipo(Tipo t) {
    switch(t) {
        case tipo(base, resto):
            return [base] + resto;

        case tipoSimple(base):
            return [base];
    }

    return [];
}

set[str] recolectarEspacios(list[Definicion] defs) {

    set[str] espacios = {};

    for (d <- defs) {

        switch(d) {

            case defEspacio(espacio1(n)):
                espacios += {n};

            case defEspacio(espacio2(n, _)):
                espacios += {n};
        }
    }

    return espacios;
}

list[str] verificarPertenece(Pertenece p, set[str] espacios) {

    switch(p) {

       case pertenece(_, _, espacio): {

            if (!(espacio in espacios)) {
                return ["pertenece: espacio <espacio> no existe"];
            }
        }

        case pertenece2(_, _, _, _, espacio): {

            if (!(espacio in espacios)) {
                return ["pertenece: espacio <espacio> no existe"];
            }
        }
    }

    return [];
}

list[str] verificarEstructura(Estructura e, set[str] espacios) {

    list[str] errores = [];

    switch(e) {

        case estructura1(_, _, espacio, sub): {

            if (!(espacio in espacios)) {
                errores += ["estructura: espacio <espacio> no existe"];
            }

            errores += verificarEstructura(sub, espacios);
        }

       
        case estructura2(izq, _, der): {

            errores += verificarEstructura(izq, espacios);
            errores += verificarEstructura(der, espacios);
        }
    
        case estructura3(p): {

            errores += verificarPertenece(p, espacios);
        }

   
        case estructura4(sub): {

            errores += verificarEstructura(sub, espacios);
        }
    }

    return errores;
}


list[str] verificarDefs(list[Definicion] defs, set[str] espacios) {

    list[str] errores = [];

    for (d <- defs) {

        switch(d) {

            case defEspacio(espacio2(n, padre)):

                if (!(padre in espacios)) {
                    errores += [
                        "defspace <n>: espacio padre <padre> no está definido"
                    ];
                }

            case defOperador(operador(n, t)):

                for (tb <- basesEnTipo(t)) {

                    if (!tipoValido(tb, espacios)) {

                        errores += [
                            "defoperator <n>: tipo <tipoBaseStr(tb)> no está definido"
                        ];
                    }
                }

            case defVariable(variable(f, resto)):

                for (fi <- [f] + resto) {

                    switch(fi) {

                        case formaDeVariable(n, tb):

                            if (!tipoValido(tb, espacios)) {

                                errores += [
                                    "defvar <n>: tipo <tipoBaseStr(tb)> no está definido"
                                ];
                            }
                    }
                }

            case defRelacion(relacion(n, t)):

                for (tb <- basesEnTipo(t)) {

                    if (!tipoValido(tb, espacios)) {

                        errores += [
                            "defrelation <n>: tipo <tipoBaseStr(tb)> no está definido"
                        ];
                    }
                }

            case defRelacion(relacion2(n, t, _)):

                for (tb <- basesEnTipo(t)) {

                    if (!tipoValido(tb, espacios)) {

                        errores += [
                            "defrelation <n>: tipo <tipoBaseStr(tb)> no está definido"
                        ];
                    }
                }

            case defEcuacion(ecuacion(n, t)):

                for (tb <- basesEnTipo(t)) {

                    if (!tipoValido(tb, espacios)) {

                        errores += [
                            "defequation <n>: tipo <tipoBaseStr(tb)> no está definido"
                        ];
                    }
                }

            case defEcuacion(ecuacion2(n, t, _)):

                for (tb <- basesEnTipo(t)) {

                    if (!tipoValido(tb, espacios)) {

                        errores += [
                            "defequation <n>: tipo <tipoBaseStr(tb)> no está definido"
                        ];
                    }
                }
            case defExpresion(expresion(e)):

                errores += verificarEstructura(e, espacios);

            case defExpresion(expresion2(e, _)):

                errores += verificarEstructura(e, espacios);
        }
    }

    return errores;
}

public void verificar(Modulo m) {

    switch(m) {

        case modulo(nombre, descripcion(_, defs)): {

            set[str] espacios = recolectarEspacios(defs);

            println("Módulo: <nombre>");
            println("Espacios definidos: <espacios>");

            list[str] errores = verificarDefs(defs, espacios);

            if (errores == []) {

                println("OK: todos los tipos y estructuras son válidos.");
            }
            else {
                println("Errores encontrados:");
                for (e <- errores) {
                    println(" - <e>");
                }
            }
        }
    }
}
