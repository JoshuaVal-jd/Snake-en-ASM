import os, pty, subprocess, select, time, termios
assert subprocess.run(['./snake'],stdin=subprocess.DEVNULL,capture_output=True).returncode==1
master,slave=pty.openpty()
original=termios.tcgetattr(slave)
p=subprocess.Popen(['./snake'],stdin=slave,stdout=slave,stderr=slave)
def wait_for(token,timeout=5):
    data=b''; end=time.monotonic()+timeout
    while time.monotonic()<end:
        if select.select([master],[],[],.1)[0]:
            data+=os.read(master,65536)
            if token in data:return data
    raise AssertionError((token,data[-500:]))
try:
    data=wait_for(b'Puntos: 0000'); assert b'SNAKE ASM' in data
    data=wait_for(b'Colision.',5); assert b'R: reiniciar' in data
    os.write(master,b'r'); wait_for(b'Puntos: 0000')
    os.write(master,b'w'); wait_for(b'Puntos:')
    os.write(master,b'q'); wait_for(b'Fin del juego.')
    assert p.wait(timeout=2)==0
    assert termios.tcgetattr(slave)==original
    print('Terminal, colisión, reinicio, entrada y salida: correctos')
finally:
    if p.poll() is None:p.kill();p.wait()
    os.close(master);os.close(slave)
