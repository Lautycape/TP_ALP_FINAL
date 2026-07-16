module Parser where

import Text.Megaparsec
import Text.Megaparsec.Char
import qualified Text.Megaparsec.Char.Lexer as L
import Control.Monad.Combinators.Expr
import Data.Void
import AST

type Parser = Parsec Void String

sc :: Parser ()
sc = L.space space1 (L.skipLineComment "#") empty

lexema :: Parser a -> Parser a
lexema = L.lexeme sc

simbolo :: String -> Parser String
simbolo = L.symbol sc

pEntero :: Parser Int
pEntero = lexema L.decimal

pIdentificador :: Parser String
pIdentificador = lexema ((:) <$> letterChar <*> many alphaNumChar)

pVecindad :: Parser TipoVecindad
pVecindad = (simbolo "Moore" >> return Moore) <|> (simbolo "VonNeumann" >> return VonNeumann)

pExpr :: Parser Expr
pExpr = do
  _ <- simbolo "("
  e1 <- pTermino
  op <- choice [simbolo "==", simbolo ">=", simbolo "<="]
  e2 <- pTermino
  _ <- simbolo ")"
  case op of
    "==" -> return (Igual e1 e2)
    ">=" -> return (MayorIgual e1 e2)
    "<=" -> return (MenorIgual e1 e2)
    _    -> fail "Operador no soportado"

pTermino :: Parser Expr
pTermino = choice
  [ try $ do
      _ <- simbolo "vecinos"
      est <- pIdentificador
      return (CantidadVecinos est)
  , Const <$> pEntero
  , between (simbolo "(") (simbolo ")") pExpr  
  ]

pCondicion :: Parser Condicion
pCondicion = choice
  [ try $ do                  
      _ <- simbolo "sino"
      _ <- simbolo "->"
      est <- pIdentificador
      return (Sino est)
  , do
      _ <- simbolo "si"
      cond <- pExpr
      _ <- simbolo "->"
      est <- pIdentificador
      resto <- pCondicion
      return (Si cond est resto)
  ]

pComportamiento :: Parser Comportamiento
pComportamiento = do
  _ <- simbolo "cuando"
  estActual <- pIdentificador
  _ <- simbolo ":"
  cond <- pCondicion
  return (Comportamiento estActual cond)

pDensidad :: Parser (Estado, Int)
pDensidad = do
  est <- pIdentificador
  porc <- pEntero
  return (est, porc)

pConfigAutomata :: Parser ConfigAutomata
pConfigAutomata = do
  _ <- simbolo "tablero:"
  f <- pEntero
  _ <- simbolo "x"
  c <- pEntero

  _ <- simbolo "vecindad:"
  vec <- pVecindad

  _ <- simbolo "estados:"
  ests <- sepBy1 pIdentificador (simbolo ",")

  _ <- simbolo "inicial:"
  dens <- sepBy1 pDensidad (simbolo ",")

  regs <- many pComportamiento

  return (ConfigAutomata f c vec ests dens regs)