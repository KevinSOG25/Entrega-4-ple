module verilang::Interpreter

import verilang::Parser;
import verilang::AST;
import verilang::Checker;
import ParseTree;
import IO;

public void run(loc file) {
    tree = parseModulo(file);
    println("Parse OK");
    ast = implode(#Modulo, tree);
    verificar(ast);
}

void execute(Modulo m) {
    println("Ejecutando modulo");

    switch(m) {
        case modulo(_, descripcion(_, defs)): {
            for (d <- defs) {
                executeDef(d);
            }
        }
    }
}

void executeDef(Definicion d) {
    visit(d) {
        case defEspacio(_): println("Espacio");
        case defOperador(_): println("Operador");
        case defVariable(_): println("Variable");
        case defRegla(_): println("Regla");
        case defExpresion(_): println("Expresion");
        case defRelacion(_): println("Relacion");
        case defEcuacion(_): println("Ecuacion");
    }
}
