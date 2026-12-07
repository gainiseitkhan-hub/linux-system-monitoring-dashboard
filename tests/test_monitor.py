"""Run with python3 tests/test_monitor.py [--live]. Fixtures never stress the VM."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
count = 0

def check(ok, label):
    global count
    if not ok:
        raise AssertionError(label)
    count += 1
    print('PASS:', label)

def run(root, script, env=None, data=None, args=()):
    return subprocess.run(['bash', str(root / 'scripts' / script), *args],
                          input=data, text=True, capture_output=True,
                          cwd='/tmp', env=env)

for script in (ROOT / 'scripts').glob('*.sh'):
    check(subprocess.run(['bash', '-n', str(script)]).returncode == 0,
          'syntax ' + script.name)

with tempfile.TemporaryDirectory(prefix='monitor-tests-') as temp:
    root = Path(temp) / 'project with spaces'
    shutil.copytree(ROOT, root)
    fake = Path(temp) / 'bin'
    fake.mkdir()
    env = dict(os.environ, PATH=str(fake) + os.pathsep + os.environ['PATH'])
    def command(name, body):
        path = fake / name
        path.write_text('#!/bin/bash\n' + body + '\n')
        path.chmod(0o755)
    for disk, memory in [(79,79), (80,79), (79,80), (81,81)]:
        command('df', "printf 'Filesystem 1024-blocks Used Available Capacity Mounted\\n/dev/test 100 1 99 " + str(disk) + "%% /\\n'")
        command('free', "printf 'Mem: 100 " + str(memory) + " 1 0 0 1\\n'")
        log = root / 'logs' / 'monitor.log'
        before = log.read_text().count('WARNING') if log.exists() else 0
        result = run(root, 'health_check.sh', env)
        check(result.returncode == 0, f'health {disk}/{memory}')
        for label, value in [('Disk',disk), ('Memory',memory)]:
            status = 'WARNING' if value >= 80 else 'OK'
            check(f'{label} Status: {status}' in result.stdout, f'{label} {value} -> {status}')
        check(log.read_text().count('WARNING') - before == (disk >= 80) + (memory >= 80), 'append warning count')
    command('free', "printf 'Mem: 1000 796 1 0 0 1\\n'")
    check('Memory Status: WARNING (80%)' in run(root,'health_check.sh',env).stdout, '79.6 rounds to 80')
    command('free', "printf 'Mem: 0 0\\n'")
    check(run(root,'health_check.sh',env).returncode != 0, 'reject zero total memory')
    command('df', "printf 'broken\\n'")
    check(run(root,'health_check.sh',env).returncode != 0, 'reject malformed disk measurement')

if '--live' in sys.argv:
    check(run(ROOT,'dashboard.sh',args=('--check',)).returncode == 0, 'real dependencies')
    for script in ['resources.sh','processes.sh','network.sh','health_check.sh','generate_report.sh']:
        result = run(ROOT,script)
        if result.returncode:
            print(result.stdout, result.stderr)
        check(result.returncode == 0, 'real execution ' + script)
    report = (ROOT/'reports/system_report.txt').read_text()
    check(all(x in report for x in ['SYSTEM REPORT','Date:','Memory Usage:','Top Processes:','IP Addresses:']), 'report sections')
    with tempfile.TemporaryDirectory(prefix='monitor-menu-') as temp:
        root = Path(temp)/'project with spaces'
        shutil.copytree(ROOT,root)
        (root/'reports/system_report.txt').unlink(missing_ok=True)
        (root/'logs/monitor.log').unlink(missing_ok=True)
        result = run(root,'dashboard.sh',data='7\n\n6\n\nx\n\n8\n')
        check(result.returncode == 0 and 'No report yet' in result.stdout and 'No warnings recorded' in result.stdout and 'Invalid option' in result.stdout, 'missing files, invalid input, exit')
        result = run(root,'dashboard.sh',data='1\n\n2\n\n3\n\n4\n\n5\n\n6\n\n7\n\n8\n')
        check(result.returncode == 0 and 'Action failed' not in result.stdout and not result.stderr, 'all eight menu options')
        check(run(root,'dashboard.sh',data='').returncode == 0, 'EOF exits')
        old = (root/'reports/system_report.txt').read_text()
        fake = Path(temp)/'bin'; fake.mkdir()
        (fake/'free').write_text('#!/bin/bash\nexit 1\n'); (fake/'free').chmod(0o755)
        env = dict(os.environ,PATH=str(fake)+os.pathsep+os.environ['PATH'])
        result = run(root,'generate_report.sh',env)
        check(result.returncode != 0 and (root/'reports/system_report.txt').read_text() == old, 'failed report preserves previous report')
print(f'{count} checks passed; live Linux checks: {"enabled" if "--live" in sys.argv else "not run"}')
