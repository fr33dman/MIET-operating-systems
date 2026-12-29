"""Отдельные псевдотерминалы вместо вкладок графической консоли."""
import datetime as dt
import fcntl
import os
import pty
import select
import signal
import subprocess as sp
import sys
import termios
import time

def attach_terminal():
    os.setsid()
    fcntl.ioctl(0, termios.TIOCSCTTY, 0)

def receive(fd, expected, timeout=5):
    data = b''
    deadline = time.monotonic() + timeout
    while expected.encode() not in data:
        if not select.select([fd], [], [], max(0, deadline - time.monotonic()))[0]:
            raise TimeoutError(expected)
        data += os.read(fd, 4096)
    print(data.decode(errors='replace').strip())

def reminder(fd, tty):
    now = dt.datetime.now()
    end = os.getenv('CLASS_END')
    if end:
        finish = dt.datetime.combine(now.date(), dt.datetime.strptime(end, '%H:%M').time())
        if finish <= now:
            finish += dt.timedelta(days=1)
    else:
        finish = now + dt.timedelta(minutes=90)
    when = finish - dt.timedelta(minutes=10)
    job = 'echo "Пора сдаваться!" > ' + tty
    line = f'{when.minute} {when.hour} {when.day} {when.month} * {job}\n'
    print('Конец занятия', finish.strftime('%H:%M'), 'МСК')
    sp.run(['crontab', '-'], input=line.encode(), check=True)
    sp.run(['crontab', '-l'], check=True)
    if end:
        if when <= now:
            raise ValueError('До конца занятия должно быть больше десяти минут')
        sp.run(['ln', '-sf', '/usr/share/zoneinfo/Europe/Moscow', '/etc/localtime'], check=True)
        sp.run(['cron'], check=True)
        receive(fd, 'Пора сдаваться!', (when-now).total_seconds()+65)
    else:
        print('Проверка команды сразу, без ожидания конца занятия')
        sp.run(['bash', '-c', job], check=True)
        receive(fd, 'Пора сдаваться!')

mode = sys.argv[1]
tabs = []
try:
    for _ in range(3 if mode in ('signals', 'close') else 1):
        master, slave = pty.openpty()
        shell = sp.Popen(['bash', '--norc'], stdin=slave, stdout=slave, stderr=slave,
                         preexec_fn=attach_terminal, env=dict(os.environ, PS1='lab> '))
        tabs.append((master, slave, shell))
        receive(master, 'lab> ')
    fd, slave, first = tabs[0]
    if mode == 'message':
        with open(f'/proc/{first.pid}/fd/0', 'w') as terminal:
            print('Сообщение из второй вкладки', file=terminal)
        receive(fd, 'Сообщение')
    elif mode == 'cron':
        reminder(fd, os.ttyname(slave))
    elif mode == 'signals':
        os.write(fd, b'echo $$ >/tmp/target; exec cat /dev/zero >/dev/null\n')
        time.sleep(0.3)
        os.write(tabs[1][0], b'strace -e trace=none -e signal=all -o /tmp/signals -p $(cat /tmp/target)\n')
        receive(tabs[1][0], 'attached')
        for name in ('TSTP', 'CONT', 'INT'):
            os.write(tabs[2][0], f'kill -{name} {first.pid}\n'.encode())
            time.sleep(0.3)
        first.wait(timeout=4)
        with open('/tmp/signals') as log:
            trace = log.read()
        for name in ('SIGTSTP', 'SIGCONT', 'SIGINT'):
            print(next(line for line in trace.splitlines() if name in line))
finally:
    for master, slave, shell in tabs:
        if shell.poll() is None:
            os.kill(shell.pid, signal.SIGKILL)
            print('kill -KILL', shell.pid, '→', shell.wait())
        os.close(master)
        os.close(slave)
