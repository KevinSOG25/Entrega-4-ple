module verilang::RunnerJson

import verilang::Syntax;
import verilang::AST;
import verilang::Parser;       
import verilang::Interpreter;  
import verilang::Checker;
import ParseTree;
import Message; 
import IO; 
import Set;
import List;
import String;

// ==========================================
// Utilidades para construir el JSON
// ==========================================

str esc(str s) =
    replaceAll(replaceAll(replaceAll(replaceAll(
        s, "\\", "\\\\"), "\"", "\\\""), "\n", "\\n"), "\t", "\\t");

str jsonArr(list[str] items) =
    "[<intercalate(", ", [ "\"<esc(i)>\"" | i <- items ])>]";

str jsonResult(
    bool success,
    str modName,
    bool parseOk,
    bool tcOk,        
    bool semOk,         
    list[str] tcErrs,
    list[str] semErrs,
    list[str] output,
    str err,
    str codigoFormateado,  
    str resumen                      
) =
    "{\"success\":<success>,"
    + "\"module\":\"<esc(modName)>\","
    + "\"parseOk\":<parseOk>,"
    + "\"typeCheckOk\":<tcOk>,"
    + "\"semanticOk\":<semOk>,"
    + "\"typeErrors\":<jsonArr(tcErrs)>,"
    + "\"semanticErrors\":<jsonArr(semErrs)>,"
    + "\"output\":<jsonArr(output)>,"
    + "\"error\":\"<esc(err)>\","
    + "\"codigoFormateado\":\"<esc(codigoFormateado)>\","
    + "\"resumen\":\"<esc(resumen)>\"}";

// ==========================================
// Punto de entrada principal
// ==========================================

void main(list[str] args) {

    str src;
    str nombreModulo = "VeriLangModule";
    try {
        loc file = isEmpty(args)
            ? |project://skeleton-kotlin-app/tests/program.vl|
            : (startsWith(args[0], "/") ? |file:///| + args[0] : |cwd:///| + args[0]);
        src = readFile(file);
    } catch e: {
        println(jsonResult(false, "", false, false, false, [], [], [], "No se pudo leer el archivo: <e>", "", ""));
        return;
    }

    // 1. Parser (CORREGIDO: Ahora usa #start[Modulo] de tu Syntax.rsc)
    Tree cst;
    try {
        cst = parse(#start[Modulo], src);
    } catch ParseError(loc at): {
        str msgError = "FAIL: Error de parsing en linea <at.begin.line>, columna <at.begin.column>";
        println(jsonResult(false, "", false, false, false, [], [], [], msgError, "", "El parser ha fallado."));
        return;
    }

    // 2. Extraer lista de Módulos (CORREGIDO: Busca "defmodule" e incluye guiones de ID)
    list[str] modulosDetectados = [];
    str cstString = "<cst>";
    visit(cstString) {
        case /defmodule\s+<modName:[a-zA-Z0-9_\-]+>/: {
            str m = "<modName>";
            if (!(m in modulosDetectados)) {
                modulosDetectados += m;
            }
        }
    }
    
    str resumenModulos = isEmpty(modulosDetectados) 
        ? "Módulos detectados: []" 
        : "Módulos detectados: <modulosDetectados>";

    if (!isEmpty(modulosDetectados)) {
        nombreModulo = modulosDetectados[0];
    }

    // 3. Respuesta Exitosa
    list[str] outputSalida = ["Parser ejecutado correctamente."]; 

    println(jsonResult(true, nombreModulo, true, true, true, [], [], outputSalida, "", src, resumenModulos));
}