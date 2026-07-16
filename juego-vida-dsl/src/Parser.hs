module Parser where

import Text.Megaparsec
import Text.Megaparsec.Char
import qualified Text.Megaparsec.Char.Lexer as L
import Data.Void

import AST

type Parser = Parsec Void String

-- =========================================================================
-- COMBINADORES BÁSICOS Y LEXER
-- =========================================================================

espacio :: Parser ()
espacio = L.space space1 (L.skipLineComment "#") (L.skipBlockComment "/*" "*/")

lexema :: Parser a -> Parser a
lexema = L.lexeme espacio

simbolo :: String -> Parser String
simbolo = L.symbol espacio

pEntero :: Parser Int
pEntero = lexema L.decimal

reservada :: String -> Parser ()
reservada w = lexema $ try $ do
  _ <- string w
  notFollowedBy alphaNumChar

pIdentificador :: Parser String
pIdentificador = lexema $ try $ do
  nombre <- some (alphaNumChar <|> char '_')
  if nombre `elem` ["si", "sino", "cuando", "vecinos", "and", "or", "Moore", "VonNeumann", "en"]
    then fail $ "La palabra reservada '" ++ nombre ++ "' no puede usarse como identificador"
    else return nombre

pVecindad :: Parser TipoVecindad
pVecindad = (Moore <$ simbolo "Moore") <|> (VonNeumann <$ simbolo "VonNeumann")

-- =========================================================================
-- EXPRESIONES
-- =========================================================================

pFactor :: Parser Expr
pFactor = choice
  [ try $ do
      _ <- reservada "vecinos"
      est <- pIdentificador
      return (CantidadVecinos est)
  , Const <$> pEntero
  , between (simbolo "(") (simbolo ")") pExpr
  ]

pComparacion :: Parser Expr
pComparacion = do
  izq <- pFactor
  mismoNivel izq <|> return izq
  where
    mismoNivel izq = do
      op <- choice [ Igual <$ simbolo "=="
                   , MayorIgual <$ simbolo ">="
                   , MenorIgual <$ simbolo "<="
                   ]
      der <- pFactor
      return (op izq der)

pAnd :: Parser Expr
pAnd = do
  izq <- pComparacion
  resto izq
  where
    resto izq = (do
      _ <- reservada "and"
      der <- pComparacion
      resto (And izq der)) <|> return izq

pExpr :: Parser Expr
pExpr = do
  izq <- pAnd
  resto izq
  where
    resto izq = (do
      _ <- reservada "or"
      der <- pAnd
      resto (Or izq der)) <|> return izq

-- =========================================================================
-- CONDICIONES Y COMPORTAMIENTOS
-- =========================================================================

pCondicion :: Parser Condicion
pCondicion = pSi <|> pSino
  where
    pSi = do
      _ <- reservada "si"
      expr <- pExpr
      _ <- simbolo "->"
      estSiguiente <- pIdentificador
      resto <- pCondicion
      return (Si expr estSiguiente resto)

    pSino = do
      _ <- reservada "sino"
      _ <- simbolo "->"
      estDefault <- pIdentificador
      return (Sino estDefault)

pComportamiento :: Parser Comportamiento
pComportamiento = do
  _ <- reservada "cuando"
  estActual <- pIdentificador
  _ <- simbolo ":"
  conds <- pCondicion
  return (Comportamiento estActual conds)

-- =========================================================================
-- INICIALIZACIÓN 
-- =========================================================================

pCoordenada :: Parser Coordenada
pCoordenada = between (simbolo "(") (simbolo ")") $ do
  x <- pEntero
  _ <- simbolo ","
  y <- pEntero
  return (x, y)

pCargasManuales :: Parser (Estado, [Coordenada])
pCargasManuales = do
  est <- pIdentificador
  _ <- reservada "en"
  coords <- some pCoordenada
  return (est, coords)

pInicializacion :: Parser Inicializacion
pInicializacion = do
  _ <- simbolo "inicial:"
  choice
    [ try (InicialAleatorio <$> sepBy1 pDensidad (simbolo ","))
    , InicialManual <$> sepBy1 pCargasManuales (simbolo ",")
    ]
  where
    pDensidad = do
      est <- pIdentificador
      porc <- pEntero
      return (est, porc)

-- =========================================================================
-- CONFIGURACIÓN GENERAL
-- =========================================================================

pConfigAutomata :: Parser ConfigAutomata
pConfigAutomata = do
  espacio
  _ <- simbolo "tablero:"
  f <- pEntero
  _ <- simbolo "x"
  c <- pEntero
  _ <- simbolo "vecindad:"
  vec <- pVecindad
  _ <- simbolo "estados:"
  ests <- sepBy1 pIdentificador (simbolo ",")
  ini <- pInicializacion
  regs <- many pComportamiento
  eof
  return (ConfigAutomata f c vec ests ini regs)