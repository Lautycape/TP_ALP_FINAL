module Evaluador where

import AST
import Tablero
import qualified Data.Map as Map

evaluarExpr :: Expr -> (Estado -> Int) -> Int
evaluarExpr (Const n) _ = n
evaluarExpr (CantidadVecinos est) contador = contador est
evaluarExpr (Igual e1 e2) contador = if evaluarExpr e1 contador == evaluarExpr e2 contador then 1 else 0
evaluarExpr (MayorIgual e1 e2) contador = if evaluarExpr e1 contador >= evaluarExpr e2 contador then 1 else 0
evaluarExpr (MenorIgual e1 e2) contador = if evaluarExpr e1 contador <= evaluarExpr e2 contador then 1 else 0
evaluarExpr (And e1 e2) contador = if evaluarExpr e1 contador /= 0 && evaluarExpr e2 contador /= 0 then 1 else 0
evaluarExpr (Or e1 e2) contador = if evaluarExpr e1 contador /= 0 || evaluarExpr e2 contador /= 0 then 1 else 0

evaluarCondicion :: Condicion -> (Estado -> Int) -> Estado
evaluarCondicion (Sino estDefault) _ = estDefault
evaluarCondicion (Si expr estSiguiente resto) contador =
  if evaluarExpr expr contador /= 0 -- Evaluado como True si no es 0
     then estSiguiente
     else evaluarCondicion resto contador

evaluarCelda :: ConfigAutomata -> Estado -> (Estado -> Int) -> Estado
evaluarCelda config estadoActual contador =
  case lookupRegla estadoActual (reglas config) of
    Just cond -> evaluarCondicion cond contador
    Nothing   -> estadoActual
  where
    lookupRegla _ [] = Nothing
    lookupRegla est (Comportamiento e cond : rs)
      | est == e  = Just cond
      | otherwise = lookupRegla est rs

siguientePaso :: ConfigAutomata -> Tablero -> Tablero
siguientePaso config tableroActual = Map.fromList
  [ ((x, y), nuevoEstado)
  | x <- [1 .. columnas config]
  , y <- [1 .. filas config]
  , let estadoActual = Map.findWithDefault (primerEstado (estadosPosibles config)) (x, y) tableroActual
  , let contadorEstado est = contarVecinosEnEstado tableroActual (tipoVecindad config) (x, y) est
  , let nuevoEstado = evaluarCelda config estadoActual contadorEstado
  ]
  where
    -- Reemplazo seguro para 'head' que evita el warning de GHC
    primerEstado [] = "Muerto"
    primerEstado (x:_) = x