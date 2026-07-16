{-# LANGUAGE CPP #-}
{-# LANGUAGE NoRebindableSyntax #-}
#if __GLASGOW_HASKELL__ >= 810
{-# OPTIONS_GHC -Wno-prepositive-qualified-module #-}
#endif
{-# OPTIONS_GHC -fno-warn-missing-import-lists #-}
{-# OPTIONS_GHC -w #-}
module Paths_juego_vida_dsl (
    version,
    getBinDir, getLibDir, getDynLibDir, getDataDir, getLibexecDir,
    getDataFileName, getSysconfDir
  ) where


import qualified Control.Exception as Exception
import qualified Data.List as List
import Data.Version (Version(..))
import System.Environment (getEnv)
import Prelude


#if defined(VERSION_base)

#if MIN_VERSION_base(4,0,0)
catchIO :: IO a -> (Exception.IOException -> IO a) -> IO a
#else
catchIO :: IO a -> (Exception.Exception -> IO a) -> IO a
#endif

#else
catchIO :: IO a -> (Exception.IOException -> IO a) -> IO a
#endif
catchIO = Exception.catch

version :: Version
version = Version [0,1,0,0] []

getDataFileName :: FilePath -> IO FilePath
getDataFileName name = do
  dir <- getDataDir
  return (dir `joinFileName` name)

getBinDir, getLibDir, getDynLibDir, getDataDir, getLibexecDir, getSysconfDir :: IO FilePath




bindir, libdir, dynlibdir, datadir, libexecdir, sysconfdir :: FilePath
bindir     = "/mnt/c/Users/Lautaro/Documents/GitHub/TP_ALP_FINAL/juego-vida-dsl/.stack-work/install/x86_64-linux/decd7b523aada3f362aa96b695b953dee0c78737bc32152f76e8ce68cb249be6/9.10.3/bin"
libdir     = "/mnt/c/Users/Lautaro/Documents/GitHub/TP_ALP_FINAL/juego-vida-dsl/.stack-work/install/x86_64-linux/decd7b523aada3f362aa96b695b953dee0c78737bc32152f76e8ce68cb249be6/9.10.3/lib/x86_64-linux-ghc-9.10.3-b4c3/juego-vida-dsl-0.1.0.0-K4fm2Vg8pKkLa19KVgNwG6-juego-vida-dsl"
dynlibdir  = "/mnt/c/Users/Lautaro/Documents/GitHub/TP_ALP_FINAL/juego-vida-dsl/.stack-work/install/x86_64-linux/decd7b523aada3f362aa96b695b953dee0c78737bc32152f76e8ce68cb249be6/9.10.3/lib/x86_64-linux-ghc-9.10.3-b4c3"
datadir    = "/mnt/c/Users/Lautaro/Documents/GitHub/TP_ALP_FINAL/juego-vida-dsl/.stack-work/install/x86_64-linux/decd7b523aada3f362aa96b695b953dee0c78737bc32152f76e8ce68cb249be6/9.10.3/share/x86_64-linux-ghc-9.10.3-b4c3/juego-vida-dsl-0.1.0.0"
libexecdir = "/mnt/c/Users/Lautaro/Documents/GitHub/TP_ALP_FINAL/juego-vida-dsl/.stack-work/install/x86_64-linux/decd7b523aada3f362aa96b695b953dee0c78737bc32152f76e8ce68cb249be6/9.10.3/libexec/x86_64-linux-ghc-9.10.3-b4c3/juego-vida-dsl-0.1.0.0"
sysconfdir = "/mnt/c/Users/Lautaro/Documents/GitHub/TP_ALP_FINAL/juego-vida-dsl/.stack-work/install/x86_64-linux/decd7b523aada3f362aa96b695b953dee0c78737bc32152f76e8ce68cb249be6/9.10.3/etc"

getBinDir     = catchIO (getEnv "juego_vida_dsl_bindir")     (\_ -> return bindir)
getLibDir     = catchIO (getEnv "juego_vida_dsl_libdir")     (\_ -> return libdir)
getDynLibDir  = catchIO (getEnv "juego_vida_dsl_dynlibdir")  (\_ -> return dynlibdir)
getDataDir    = catchIO (getEnv "juego_vida_dsl_datadir")    (\_ -> return datadir)
getLibexecDir = catchIO (getEnv "juego_vida_dsl_libexecdir") (\_ -> return libexecdir)
getSysconfDir = catchIO (getEnv "juego_vida_dsl_sysconfdir") (\_ -> return sysconfdir)



joinFileName :: String -> String -> FilePath
joinFileName ""  fname = fname
joinFileName "." fname = fname
joinFileName dir ""    = dir
joinFileName dir fname
  | isPathSeparator (List.last dir) = dir ++ fname
  | otherwise                       = dir ++ pathSeparator : fname

pathSeparator :: Char
pathSeparator = '/'

isPathSeparator :: Char -> Bool
isPathSeparator c = c == '/'
