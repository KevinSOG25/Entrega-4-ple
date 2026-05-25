module verilang::AST

data Modulo = modulo(str nombre, Descripcion descripcion);

data Descripcion = descripcion(list[Importar] importar, list[Definicion] definicion);

data Importar = importar(str nombre);

data Definicion 
  = defEspacio(Espacio espacio) 
  | defOperador(Operador operador) 
  | defVariable(Variable variable)
  | defRegla(Regla regla) 
  | defExpresion(Expresion expresion) 
  | defRelacion(Relacion relacion) 
  | defEcuacion(Ecuacion ecuacion);

data Espacio 
  = espacio1(str nombre) 
  | espacio2(str nombre, str nombre2);

data Operador 
  = operador(str nombre, Tipo tipo);

data TipoBase
  = tipoInt()
  | tipoBool()
  | tipoChar()
  | tipoStr()
  | tipoNombre(str nombre);

data Tipo 
  = tipo(TipoBase nombre, list[TipoBase] resto)
  | tipoSimple(TipoBase nombre);

data Variable 
  = variable(FormaDeVariable forma, list[FormaDeVariable] resto);

data FormaDeVariable 
  = formaDeVariable(str nombre1, TipoBase tipo);

data Regla 
  = regla(Aplicacion izquierda, Aplicacion derecha);

data Aplicacion 
  = aplicacion(str nombre, list[Termino] terminos);

data Termino 
  = termino(str nombre) 
  | termino2(Aplicacion aplicacion);

data Expresion 
  = expresion(Estructura estructura) 
  | expresion2(Estructura estructura, Atributo atributo);

data Estructura 
  = estructura1(Cantidad cantidad, str nombre, str nombre2, Estructura estructura)
  | estructura2(Estructura izquierda, OperadorLogico operador, Estructura derecha) 
  | estructura3(Pertenece pertenece) 
  | estructura4(Estructura estructura);

data Pertenece 
  = pertenece(str nombre, OperadorIn op, str nombre2) 
  | pertenece2(str nombre, OperadorIn op, str nombre2, str nombre3, str nombre4);

data Cantidad 
  = forall() 
  | exists();

data OperadorLogico 
  = equiv() 
  | and() 
  | or();

data Relacion 
  = relacion(str nombre, Tipo tipo) 
  | relacion2(str nombre, Tipo tipo, Atributos atributos);

data Ecuacion 
  = ecuacion(str nombre, Tipo tipo) 
  | ecuacion2(str nombre, Tipo tipo, Atributos atributos);

data Atributos 
  = atributos(list[Atributo] atributos);

data Atributo 
  = atributo(str nombre) 
  | atributo2(str nombre, str nombre2);

data OperadorIn = opIn() | opIn2();
