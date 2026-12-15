"""Extract Lux development packages in the project, verified against APT."""
from pathlib import Path
import hashlib, shlex, subprocess, concurrent.futures

root = Path(__file__).resolve().parent / '.sdk'
cache = root / 'packages'
cache.mkdir(parents=True, exist_ok=True)
def output(*cmd):
    return subprocess.check_output(cmd, text=True).splitlines()
plan = output('apt-get','-s','--no-install-recommends','install',
              'cmake','ninja-build','qt6-base-dev','qt6-declarative-dev',
              'qml6-module-qtquick-effects','qt6-wayland','qt6-svg-plugins')
packages = [line.split()[1] for line in plan if line.startswith('Inst ')]
def fetch(line):
    url,name,size,checksum = shlex.split(line)
    def valid(path):
        return path.is_file() and path.stat().st_size == int(size) and (
            'SHA256:'+hashlib.sha256(path.read_bytes()).hexdigest() == checksum)
    for directory in [Path('/var/cache/apt/archives'),root/'debs',cache]:
        path = directory / name
        if valid(path):
            return path
    subprocess.run(['curl','-fsSL','--retry','3','-o',path,url],check=True)
    if not valid(path):
        raise ValueError(name)
    print(name,flush=True)
    return path
if packages:
    entries = output('apt-get','--print-uris','download',*packages)
    with concurrent.futures.ThreadPoolExecutor(8) as pool:
        files = list(pool.map(fetch,sorted(entries,key=lambda s:-int(shlex.split(s)[2]))))
    for path in files:
        subprocess.run(['dpkg-deb','-x',path,root],check=True)
