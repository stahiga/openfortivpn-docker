import pexpect
import subprocess
import socket
import os
import sys

TARGET = os.environ.get('TARGET_HOST')
if not TARGET:
    print('Error: TARGET_HOST environment variable is required', file=sys.stderr)
    sys.exit(1)
TARGET_PORT = os.environ.get('TARGET_PORT', '22')
LOCAL_PORT  = os.environ.get('LOCAL_PORT', '2222')

try:
    with socket.socket() as s:
        s.bind(('', int(LOCAL_PORT)))
except OSError:
    print(f'Error: Port {LOCAL_PORT} is already in use.', file=sys.stderr)
    sys.exit(1)

socat_proc = subprocess.Popen([
    'socat', f'TCP-LISTEN:{LOCAL_PORT},fork', f'TCP:{TARGET}:{TARGET_PORT}'
])

try:
    child = pexpect.spawnu(
        'openfortivpn -c /etc/openfortivpn/config',
        timeout=60
    )
    try:
        child.expect('Two-factor authentication token: ')
    except pexpect.TIMEOUT:
        print('Error: Timed out waiting for 2FA prompt. VPN connection may have failed.', file=sys.stderr)
        sys.exit(1)
    except pexpect.EOF:
        print('Error: openfortivpn exited unexpectedly.', file=sys.stderr)
        sys.exit(1)
    child.sendline(input('2FA token: '))
    child.interact()
finally:
    socat_proc.terminate()
    socat_proc.wait()
