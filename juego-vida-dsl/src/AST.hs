module AST where

type Estado = String

-- Expresiones para evaluar el vecindario
data Expr = Const Int
          | CantidadVecinos Estado  
          | Igual Expr Expr
          | MayorIgual Expr Expr
          | MenorIgual Expr Expr
          | And Expr Expr
          | Or Expr Expr
          deriving (Show, Eq)

-- Árbol condicional: si (expresión) pasa a (Estado), sino evaluar resto
data Condicion = Si Expr Estado Condicion
               | Sino Estado
               deriving (Show, Eq)

-- Asocia un estado actual con su regla de transición
data Comportamiento = Comportamiento Estado Condicion
  deriving (Show, Eq)

data TipoVecindad = Moore | VonNeumann
  deriving (Show, Eq)

-- El AST genérico de configuración
data ConfigAutomata = ConfigAutomata
  { filas           :: Int
  , columnas        :: Int
  , tipoVecindad    :: TipoVecindad
  , estadosPosibles :: [Estado]
  , densidades      :: [(Estado, Int)] -- Qué porcentaje inicial tiene cada estado
  , reglas          :: [Comportamiento]
  } deriving (Show, Eq)