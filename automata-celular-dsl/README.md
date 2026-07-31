# Automata Celular DSL

Intérprete en Haskell de un lenguaje específico de dominio (DSL) para definir y simular autómatas celulares bidimensionales. El proyecto incluye una configuración del **Juego de la Vida de Conway**, pero el lenguaje permite describir otros autómatas con distintos estados, vecindades y reglas.

La carpeta del proyecto se llama `automata-celular-dsl`. Por compatibilidad con la configuración original de Cabal, el paquete y el ejecutable se denominan técnicamente `tp`.

## Características

- Tableros bidimensionales de tamaño configurable.
- Vecindad de **Moore** (8 celdas adyacentes) o de **Von Neumann** (4 celdas ortogonales).
- Estados nombrados libremente, por ejemplo `Muerto`, `Vivo`, `Arbol` o `Fuego`.
- Inicialización aleatoria por porcentajes o inicialización manual por coordenadas.
- Reglas condicionales basadas en la cantidad de vecinos de cada estado.
- Simulación continua renderizada en la terminal.
- Comentarios de línea (`#`) y de bloque (`/* ... */`) en los archivos de configuración.

## Requisitos

- [GHC](https://www.haskell.org/ghc/), compilador de Haskell.
- [Stack](https://docs.haskellstack.org/en/stable/), administrador de compilación y dependencias.

La versión del compilador y de las dependencias se resuelve con el *snapshot* configurado en `stack.yaml`.

## Instalación y ejecución

Clonar el repositorio y entrar en la carpeta del proyecto:

```bash
git clone <URL-DEL-REPOSITORIO>
cd automata-celular-dsl
```

Compilar y ejecutar:

```bash
stack build
stack run
```

En la primera ejecución Stack puede descargar GHC y las bibliotecas requeridas. El programa lee siempre el archivo `config.cel` ubicado en el directorio actual, muestra el árbol sintáctico generado y luego actualiza la simulación aproximadamente cada 150 ms. Para detenerla, presionar `Ctrl+C`.

> La limpieza de pantalla se hace actualmente con el comando `clear`. En Windows conviene ejecutar desde Git Bash o WSL. Si se usa `cmd` o PowerShell, reemplazar `clear` por `cls` en `src/Main.hs`.

## Configuración del autómata

La simulación se define en `config.cel`. Su estructura básica es:

```cel
tablero: <filas> x <columnas>
vecindad: Moore | VonNeumann
estados: <estado1>, <estado2>, ...
inicial: <estado> <porcentaje>, ...

cuando <estado-actual>:
  si <expresion> -> <estado-siguiente>
  sino -> <estado-por-defecto>
```

El primer estado declarado se usa como estado por defecto: ocupa las celdas no especificadas y se representa en pantalla con `.`. Los restantes se muestran con la primera letra de su nombre.

> **Comportamiento actual de los bordes:** las posiciones fuera del tablero se consideran en estado `Muerto`. Por ello, mientras se mantenga la implementación actual, las configuraciones deben incluir un estado llamado `Muerto` para que el conteo de vecinos de las celdas de borde sea coherente. No se usa un tablero periódico: los bordes no se conectan entre sí.

### Ejemplo: Juego de la Vida

```cel
tablero: 40 x 100
vecindad: Moore
estados: Muerto, Vivo

inicial: Muerto 80, Vivo 20

cuando Vivo:
  si (vecinos Vivo == 2) or (vecinos Vivo == 3) -> Vivo
  sino -> Muerto

cuando Muerto:
  si vecinos Vivo == 3 -> Vivo
  sino -> Muerto
```

En este ejemplo, cada celda comienza con 80% de probabilidad de estar `Muerto` y 20% de estar `Vivo`. Las reglas son las originales de Conway: una célula viva sobrevive con dos o tres vecinas vivas y una célula muerta nace con exactamente tres.

### Inicialización manual

También se pueden indicar coordenadas de forma explícita:

```cel
inicial: Vivo en (3,4) (3,5) (3,6), Muerto en (1,1)
```

Las coordenadas se expresan como `(columna, fila)`. Las celdas que no aparezcan en la lista toman el primer estado declarado.

### Expresiones

Las condiciones admiten:

```cel
vecinos Vivo == 3
vecinos Fuego >= 1 and vecinos Arbol >= 1
(vecinos Vivo == 2) or (vecinos Vivo == 3)
```

Operadores disponibles:

| Tipo | Operadores |
| --- | --- |
| Comparación | `==`, `>=`, `<=` |
| Lógicos | `and`, `or` |
| Agrupación | `( ... )` |

`and` tiene mayor precedencia que `or`; se pueden usar paréntesis para modificar el orden de evaluación.

## Estructura del proyecto

```text
.
├── config.cel          # Configuración del autómata de ejemplo
├── src/
│   ├── AST.hs          # Tipos del árbol sintáctico abstracto
│   ├── Parser.hs       # Lexer y parser de la DSL
│   ├── Tablero.hs      # Tablero, vecindades y renderizado
│   ├── Evaluador.hs    # Evaluación de reglas y siguiente generación
│   └── Main.hs         # Punto de entrada y bucle de simulación
├── tp.cabal            # Paquete `tp`, dependencias y ejecutable
└── stack.yaml          # Entorno de construcción de Stack
```

## Dependencias

Las dependencias principales, declaradas en `tp.cabal`, son:

- [Megaparsec](https://hackage.haskell.org/package/megaparsec), para el análisis sintáctico.
- [containers](https://hackage.haskell.org/package/containers), para `Data.Map`, la representación del tablero.
- [random](https://hackage.haskell.org/package/random), para la inicialización aleatoria.
- [process](https://hackage.haskell.org/package/process), para invocar la limpieza de la terminal.

## Licencia

El proyecto se distribuye bajo la licencia BSD de tres cláusulas. Consultar [LICENSE](LICENSE).

## Limitaciones conocidas

- El nombre del archivo de configuración está fijado actualmente como `config.cel` en `src/Main.hs`.
- La simulación se ejecuta de manera continua y no ofrece todavía controles interactivos para pausarla o avanzar una generación.
- El borde del tablero utiliza el estado fijo `Muerto`, como se explica en la sección de configuración.
