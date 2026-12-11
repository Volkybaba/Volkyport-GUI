import fcntl, struct, os
fd = os.open("/dev/watchdog0", os.O_WRONLY)
fcntl.ioctl(fd, 0xC0045706, struct.pack("i", 1))
os.close(fd)
