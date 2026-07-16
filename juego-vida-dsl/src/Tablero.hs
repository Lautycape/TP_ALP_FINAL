module Tablero where

import AST
import Data.Map (Map)
import qualified Data.Map as Map

type Tablero = Map Coordenada Estado

-- Obtiene coordenadas vecinas relativas
obtenerVecinos :: TipoVecindad -> Coordenada -> [Coordenada]
obtenerVecinos Moore (x, y) =
  [ (x + dx, y + dy) | dx <- [-1..1], dy <- [-1..1], (dx, dy) /= (0,0) ]
obtenerVecinos VonNeumann (x, y) =
  [ (x, y + 1), (x, y - 1), (x - 1, y), (x + 1, y) ]

-- Cuenta cuántos vecinos están en un estado específico
contarVecinosEnEstado :: Tablero -> TipoVecindad -> Coordenada -> Estado -> Int
contarVecinosEnEstado tablero tipoVec (x, y) estadoBuscado =
  let vecinosCoords = obtenerVecinos tipoVec (x, y)
      -- Si se sale del borde, se asume el estado base (primer estado de la lista)
      estadosVecinos = map (\c -> Map.findWithDefault "Muerto" c tablero) vecinosCoords
  in length (filter (== estadoBuscado) estadosVecinos)

-- Renderiza dinámicamente el mapa de celdas
renderizar :: ConfigAutomata -> Tablero -> String
renderizar config tablero = unlines
  [ [ representar (Map.findWithDefault (primerEstado (estadosPosibles config)) (x, y) tablero)
    | x <- [1 .. columnas config] ]
  | y <- [1 .. filas config] ]
  where
    -- El primer estado mapea a '.' (vacío), los demás usan su letra inicial (ej. 'V', 'F')
    representar :: Estado -> Char
    representar est
      | est == primerEstado (estadosPosibles config) = '.'
      | otherwise = primerCaracter est

    -- Reemplazo seguro para 'head' con listas de Estados (Strings)
    primerEstado :: [Estado] -> Estado
    primerEstado [] = "Muerto"
    primerEstado (x:_) = x

    -- Reemplazo seguro para 'head' al extraer el primer Char de un Estado
    primerCaracter :: Estado -> Char
    primerCaracter [] = '?'
    primerCaracter (x:_) = x