# Revisión técnica

Compilado con GNU Assembler y GNU ld en Linux x86-64.

## Pruebas realizadas

Se probó el rechazo de una entrada no interactiva, apertura del juego, colisión, reinicio, recepción de teclas, salida normal y restauración de la configuración de la terminal.

## Alcance

La velocidad es fija (180 ms por movimiento). No se verificaron exhaustivamente la victoria con tablero lleno ni todas las combinaciones de colisiones y crecimiento. Si se interrumpe externamente el proceso, puede ser necesario ejecutar stty sane y printf '\033[?25h' para restaurar la terminal.

Se utilizó GNU Assembler en lugar de NASM porque NASM no estaba disponible en el entorno de pruebas.
