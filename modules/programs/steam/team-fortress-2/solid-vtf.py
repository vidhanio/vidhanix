import struct
import sys

SIZE = 64
RGB888 = 2
FLAGS = 0x4 | 0x8 | 0x100 | 0x200

red, green, blue, path = (
    int(sys.argv[1]),
    int(sys.argv[2]),
    int(sys.argv[3]),
    sys.argv[4],
)

header = struct.pack(
    "<4s2IIHHIHH4x3f4xfiBiBBH",
    b"VTF\0",
    7,
    2,
    80,
    SIZE,
    SIZE,
    FLAGS,
    1,
    0,
    red / 255,
    green / 255,
    blue / 255,
    1.0,
    RGB888,
    1,
    -1,
    0,
    0,
    1,
)

with open(path, "wb") as file:
    file.write(header.ljust(80, b"\0"))
    file.write(bytes((red, green, blue)) * SIZE * SIZE)
