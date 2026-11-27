# Documentación técnica — Snake ASM

## Propósito y alcance

Juego Snake interactivo en una terminal de texto.

## Arquitectura y organización

src/main.s utiliza W=20, H=10; body guarda índices de casillas de 32 bits, board contiene caracteres y screen prepara la salida ANSI. direction y pending guardan desplazamientos; status distingue juego, derrota y victoria. reset, place_food y render son subrutinas.

## Flujo de ejecución

Guardar configuración terminal → inicializar tablero → esperar 180 ms → leer teclas → mover y verificar colisiones → dibujar → restaurar terminal al salir.

## Conceptos aplicados

Arreglos, aritmética de índices, temporización, entrada no bloqueante, syscalls y estado de juego.

## Ejemplo para revisar el comportamiento

Ejecutar ./snake; usar WASD para moverse, R para reiniciar y Q para salir. Cada alimento suma 10.

## Límites y verificación

Compilación y prueba de terminal virtual realizadas; victoria con tablero lleno y crecimiento exhaustivo pendientes.

Para ejecutar el proyecto consulte el [manual](MANUAL.md) y el [README](../README.md).
