module AST where

type Estado = String
type Coordenada = (Int, Int)

data Expr = Const Int
          | CantidadVecinos Estado
          | Igual Expr Expr
          | MayorIgual Expr Expr
          | MenorIgual Expr Expr
          | And Expr Expr
          | Or Expr Expr
          deriving (Show, Eq)

data Condicion = Si Expr Estado Condicion
               | Sino Estado
               deriving (Show, Eq)

data Comportamiento = Comportamiento Estado Condicion
  deriving (Show, Eq)

data TipoVecindad = Moore | VonNeumann
  deriving (Show, Eq)

-- Inicialización elegante: o densidades porcentuales, o coordenadas para ciertos estados
data Inicializacion 
  = InicialAleatorio [(Estado, Int)]
  | InicialManual [(Estado, [Coordenada])]
  deriving (Show, Eq)

data ConfigAutomata = ConfigAutomata
  { filas           :: Int
  , columnas        :: Int
  , tipoVecindad    :: TipoVecindad
  , estadosPosibles :: [Estado]
  , inicializacion  :: Inicializacion
  , reglas          :: [Comportamiento]
  } deriving (Show, Eq)