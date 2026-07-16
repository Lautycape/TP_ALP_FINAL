module Main where

import Text.Megaparsec (parse, errorBundlePretty)
import Control.Concurrent (threadDelay)
import System.Process (system)
import System.Random (randomRIO)
import Control.Monad (foldM)
import qualified Data.Map as Map

import AST
import Parser
import Evaluador
import Tablero

generarTableroAleatorio :: ConfigAutomata -> IO Tablero
generarTableroAleatorio config = do
  let todasLasCoords = [ (x, y) | x <- [1 .. columnas config], y <- [1 .. filas config] ]
  foldM (\tablero coord -> do
    prob <- randomRIO (1 :: Int, 100)
    let estadoAsignado = decidirEstado prob (densidades config) (head (estadosPosibles config))
    return (Map.insert coord estadoAsignado tablero)
    ) Map.empty todasLasCoords
  where
    decidirEstado _ [] def = def
    decidirEstado prob ((est, porcentaje):resto) def
      | prob <= porcentaje = est
      | otherwise          = decidirEstado (prob - porcentaje) resto def

loopSimulacion :: ConfigAutomata -> Tablero -> IO ()
loopSimulacion config tablero = do
  _ <- system "clear"
  putStrLn $ renderizar config tablero
  threadDelay 150000
  let nuevoTablero = siguientePaso config tablero
  loopSimulacion config nuevoTablero

main :: IO ()
main = do
  let archivoFijo = "config.cel"
  putStrLn $ "Leyendo automata desde el archivo: " ++ archivoFijo
  contenidoDSL <- readFile archivoFijo

  case parse pConfigAutomata archivoFijo contenidoDSL of
    Left err -> putStrLn $ errorBundlePretty err
    Right ast -> do
      putStrLn "¡DSL Parseado con éxito!"
      print ast
      tableroInicial <- generarTableroAleatorio ast
      threadDelay 2000000
      loopSimulacion ast tableroInicial