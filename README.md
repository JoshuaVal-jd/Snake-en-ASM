# Snake ASM

> Ensamblador x86-64 · GNU Assembler · Linux

**Propósito:** Juego Snake interactivo en una terminal de texto.

## Funcionamiento general

Guardar configuración terminal → inicializar tablero → esperar 180 ms → leer teclas → mover y verificar colisiones → dibujar → restaurar terminal al salir.

## Conocimientos aplicados

Arreglos, aritmética de índices, temporización, entrada no bloqueante, syscalls y estado de juego.

## Ejemplo de uso

Ejecutar ./snake; usar WASD para moverse, R para reiniciar y Q para salir. Cada alimento suma 10.

## Descripción y alcance del proyecto

Este es un proyecto personal nuevo en el que se busca recrear el juego Snake utilizando ensamblador. La idea es trabajar con la memoria, los movimientos de la serpiente y las colisiones sin depender de un motor de juegos.

## Qué se trabaja en este proyecto

Arreglos en memoria, control de flujo, detección de colisiones, temporización, entrada de teclado, números aleatorios y secuencias ANSI.

## Requisitos

- Linux x86-64 o WSL 2 x86-64.
- GNU Binutils (`as`, `ld`) y `make`.
- Python 3 para las pruebas.

El código utiliza GNU Assembler con sintaxis Intel y llamadas al sistema de Linux; no necesita bibliotecas de C.

## Cómo utilizarlo

```bash
make
./snake
```

Para ejecutar las pruebas:

```bash
make test
```

El [manual de uso](docs/MANUAL.md) explica el funcionamiento y la [revisión](docs/REVISION.md) detalla las pruebas y limitaciones.

## Sobre el proyecto

Desarrollo personal nuevo para ampliar el portafolio, preparado con asistencia de IA. No corresponde a una entrega universitaria anterior. Se recomienda revisar y comprender el código antes de presentarlo como experiencia propia.

## Documentación complementaria

- [Manual de usuario](docs/MANUAL.md)
- [Documentación técnica](docs/DOCUMENTACION_TECNICA.md)
- [Pruebas y limitaciones](docs/PRUEBAS.md)

**Estado de verificación:** Compilación y prueba de terminal virtual realizadas; victoria con tablero lleno y crecimiento exhaustivo pendientes.
