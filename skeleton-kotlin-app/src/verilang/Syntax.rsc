module verilang::Syntax

layout Layout = Whitespace* !>> [\ \t\n\r];
lexical Whitespace = [\ \t\n\r];

start syntax Modulo = modulo: "defmodule" Nombre Descripcion "end";

syntax Nombre = ID;

syntax Descripcion = descripcion: Importar* Definicion+;

syntax Importar = importar: "using" Nombre ".";

syntax Definicion 
  = defEspacio: Espacio 
  | defOperador: Operador 
  | defVariable: Variable 
  | defRegla: Regla 
  | defExpresion: Expresion 
  | defRelacion: Relacion
  | defEcuacion: Ecuacion;

syntax Espacio 
  = espacio1: "defspace" Nombre "end" 
  | espacio2: "defspace" Nombre "\<" Nombre "end";

syntax Operador 
  = operador: "defoperator" Nombre ":" Tipo "end";

syntax TipoBase
  = tipoInt:  "Integer"
  | tipoBool: "Boolean"
  | tipoChar: "Char"
  | tipoStr:  "String"
  | tipoNombre: Nombre;

syntax Tipo 
  = tipo: TipoBase ("-\>" TipoBase)+
  | tipoSimple: TipoBase;

syntax Variable 
  = variable: "defvar" FormaDeVariable ("," FormaDeVariable)* "end";

syntax FormaDeVariable 
  = formaDeVariable: Nombre ":" TipoBase;

syntax Regla 
  = regla: "defrule" Aplicacion "-\>" Aplicacion "end";

syntax Aplicacion 
  = aplicacion: "(" Nombre Termino* ")";

syntax Termino 
  = termino: Nombre 
  | termino2: Aplicacion;

syntax Expresion 
  = expresion: "defexpression" Estructura "end" 
  | expresion2: "defexpression" Estructura Atributo "end";

syntax Estructura 
  = estructura1: Cantidad Nombre "in" Nombre "." Estructura 
  | estructura2: "(" Estructura OperadorLogico Estructura ")"
  | estructura3: Pertenece 
  | estructura4: "(" Estructura ")";

syntax Pertenece 
  = pertenece: Nombre OperadorIn Nombre 
  | pertenece2: Nombre OperadorIn "(" Nombre Nombre Nombre ")";

syntax OperadorIn = opIn: "isIn" | opIn2: "in";

syntax Cantidad = forall: "forall" | exists: "exists";

syntax OperadorLogico = equiv: "≡" | and: "and" | or: "or";

syntax Relacion 
  = relacion: "defrelation" Nombre ":" Tipo "end" 
  | relacion2: "defrelation" Nombre ":" Tipo Atributos "end";

syntax Ecuacion 
  = ecuacion: "defequation" Nombre ":" Tipo "end" 
  | ecuacion2: "defequation" Nombre ":" Tipo Atributos "end";

syntax Atributos 
  = atributos: "[" Atributo* "]";

syntax Atributo 
  = atributo: Nombre 
  | atributo2: Nombre ":" Nombre;

lexical ID = ([a-zA-Z][a-zA-Z0-9\-]* !>> [a-zA-Z0-9\-]) \ Reserved;

keyword Reserved = 
  "defmodule" | "using" | "defspace" | "defoperator" |
  "defvar" | "defrule" | "defexpression" |
  "defrelation" | "defequation" | 
  "forall" | "exists" | "isIn" | "in" |
  "and" | "or" | "end" |
  "Integer" | "Boolean" | "Char" | "String";