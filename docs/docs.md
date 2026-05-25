# r-lox

R-lox es un caso mas de "Yet another implementation of lox" hecho en ruby basado en el libro crafting interpreters y las clases de lenguajes y compiladoresde la facultad de Ingenieria de la universidad de Buenos Aires

## Debugger

El interprete no agrega ninguna feature particular, tales como: programacion orientada objetos o alguna que otra azucar sintactica presente en algunos lenguajes de programacion modernos que facilitan la programacion. Sin embargo, para esta implementacion de lox se construye un debugger basado en la interfaz de [gdb](https://sourceware.org/gdb/) con algunas de sus funcionalidades para permitir a los usuarios debbugear sus programas en lox

### Por que un debugger ?

De manera muy resumida un interprete de un lenguaje de programacion esta compuesto de:

- un scanner: el cual convierte el texto de los archivos a ejecutar en tokens y valida reglas definidas del lenguaje
- un parser: que construye y valida los statements
- un interprete: que toma los statements y los ejecuta en el lenguaje anfitrion

Por lo tanto todo programa en tiempo de ejecucion se puede pensar como una lista de instrucciones que va a ser ejecutada una a una, haciendo que el elemento interno "el interprete" pueda ser pensado como un iterador.

```
┌─────────────┐      ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│ instruccion │ -->  │ instruccion │ --> │ instruccion │ --> │ instruccion │
└─────────────┘      └─────────────┘     └─────────────┘     └─────────────┘
                            ▲
                            │
                      [ interprete ]
```

Siguiendo esta idea, al agregar la posibilidad de que un este programa permita la intervencion del usuario mediante la entrada estandar, entonces se consigue la base necesaria para construir un debugger. Y apartir de alli otras cosas como breakpoints, da la posibilidad de visualizar el codigo el cual se esta por ejecutar, ver las variables y sus valores entre otras cosas, serian responsabilidad de esta nueva capa.


```
┌─────────────┐      ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│ instruccion │ -->  │ instruccion │ --> │ instruccion │ --> │ instruccion │
└─────────────┘      └─────────────┘     └─────────────┘     └─────────────┘
                            ▲
                            │

                      [ interprete ]

                            ▲
                            │

                       [ Debugger ]

                            ▲
                            │

                 [ Input del usuario ]
```

### Interfaz

El dubbuger de r-lox posee la siguiente interfaz y permite realizar las siguientes operaciones:

| Comando            | Abreviatura   | Argumento | Descripción                                                          |
| ------------------ | ------------- | --------- | -------------------------------------------------------------------- |
| `step`             | `s`           |           | Avanza al siguiente statement, entrando en las llamadas a funciones. |
| `next`             | `n`           |           | Avanza al siguiente statement, saltando las llamadas a funciones.    |
| `continue`         | `c`           |           | Ejecuta hasta que el programa termine o se alcance un breakpoint     |
| `break`            | `b`           | `<línea>` | Establece un breakpoint en el número de línea indicado.              |
| `delete`           | `d`           | `<línea>` | Elimina el breakpoint en el número de línea indicado.                |
| `info breakpoints` | `i b`         |           | Lista todos los breakpoints activos.                                 |
| `info locals`      | `il`          |           | Lista todas las variables locales del ámbito actual.                 |
| `list`             | `l`           |           | Muestra el código fuente alrededor de la línea actual.               |
| `backtrace`        | `bt`, `where` |           | Muestra la pila de llamadas actual.                                  |
| `quit`             | `q`           |           | Sale del depurador.                                                  |
| `help`             | `h`           |           | Muestra los comandos disponibles.                                    |

Para lo cual se necesita invocar la ejecucion del programa con el flag de debugging

    r-lox --debug <archivo>

