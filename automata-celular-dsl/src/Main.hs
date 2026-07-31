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

inicializarTablero :: ConfigAutomata -> IO Tablero
inicializarTablero config = case inicializacion config of
  InicialAleatorio dens -> generarTableroAleatorio config dens
  InicialManual cargas  -> return (generarTableroManual config cargas)

generarTableroAleatorio :: ConfigAutomata -> [(Estado, Int)] -> IO Tablero
generarTableroAleatorio config densidades = do
  let todasLasCoords = [ (x, y) | x <- [1 .. columnas config], y <- [1 .. filas config] ]
  let estadoPorDefecto = safeHead (estadosPosibles config) "Muerto"
  foldM (\tablero coord -> do
    prob <- randomRIO (1 :: Int, 100)
    let estadoAsignado = decidirEstado prob densidades estadoPorDefecto
    return (Map.insert coord estadoAsignado tablero)
    ) Map.empty todasLasCoords
  where
    decidirEstado _ [] def = def
    decidirEstado prob ((est, porcentaje):resto) def
      | prob <= porcentaje = est
      | otherwise          = decidirEstado (prob - porcentaje) resto def

generarTableroManual :: ConfigAutomata -> [(Estado, [Coordenada])] -> Tablero
generarTableroManual config cargas =
  let todasLasCoords = [ (x, y) | x <- [1 .. columnas config], y <- [1 .. filas config] ]
      estadoDefecto  = safeHead (estadosPosibles config) "Muerto"
      
      mapaInicial = Map.fromList [ (coord, est) | (est, coords) <- cargas, coord <- coords ]
      
      tableroCompleto = Map.fromList 
        [ (coord, Map.findWithDefault estadoDefecto coord mapaInicial)
        | coord <- todasLasCoords
        ]
  in tableroCompleto

safeHead :: [a] -> a -> a
safeHead [] def = def
safeHead (x:_) _ = x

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
      tableroInicial <- inicializarTablero ast
      threadDelay 2000000
      loopSimulacion ast tableroInicial