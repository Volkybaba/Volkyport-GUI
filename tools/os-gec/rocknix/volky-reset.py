import os, subprocess, time
subprocess.run(["amixer", "-q", "sset", "Master", "mute"], timeout=5)
os.sync()
for c in "sub":
    with open("/proc/sysrq-trigger", "w") as f:
        f.write(c)
    time.sleep(1)
