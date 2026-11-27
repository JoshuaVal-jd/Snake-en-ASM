# Manual de usuario — Snake ASM

## Instalación

En Ubuntu o Debian, incluyendo WSL 2, instalar las herramientas si no están disponibles:

```bash
sudo apt update
sudo apt install binutils make python3
```

Abrir una terminal dentro de la carpeta del proyecto y ejecutar `make`.

## Uso

```bash
./snake
```

Usa W, A, S y D para mover la serpiente. La cabeza se representa con @, el cuerpo con o y el alimento con *. Cada alimento suma 10 puntos y aumenta la longitud. Si chocas contra una pared o el cuerpo, la partida termina. Presiona R para reiniciar o Q para salir.

Utilizar una terminal interactiva de al menos 60 columnas y 16 filas. También se puede salir con Ctrl+C desde el juego.

## Limitaciones

La velocidad es fija (180 ms por movimiento). No se verificaron exhaustivamente la victoria con tablero lleno ni todas las combinaciones de colisiones y crecimiento. Si se interrumpe externamente el proceso, puede ser necesario ejecutar stty sane y printf '\033[?25h' para restaurar la terminal.

## Limpieza

Ejecutar `make clean` para eliminar los archivos compilados.

## Ejemplo de comprobación

Ejecutar ./snake; usar WASD para moverse, R para reiniciar y Q para salir. Cada alimento suma 10.

Para requisitos y comandos de ejecución consulte el [README](../README.md). Para conocer los límites de las pruebas consulte [Pruebas](PRUEBAS.md).
