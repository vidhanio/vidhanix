# Recolor the top mip of a BGRA8888 VTF while preserving its alpha channel.
import os
import struct
import sys

BGRA8888 = 12

path = sys.argv[1]
red, green, blue = (int(value) for value in sys.argv[2:5])

with open(path, "rb") as file:
    data = bytearray(file.read())

signature, _major, _minor, header_size, width, height = struct.unpack_from(
    "<4sIIIHH", data
)
if signature != b"VTF\0":
    raise SystemExit(f"{path}: not a VTF file")
image_format = struct.unpack_from("<I", data, 52)[0]
if image_format != BGRA8888:
    raise SystemExit(f"{path}: expected BGRA8888, found format {image_format}")
if data[56] != 1:
    raise SystemExit(f"{path}: expected one mipmap, found {data[56]}")

offset = len(data) - width * height * 4
if offset < header_size:
    raise SystemExit(f"{path}: truncated")

for index in range(offset, len(data), 4):
    data[index] = blue
    data[index + 1] = green
    data[index + 2] = red

os.chmod(path, 0o644)
with open(path, "wb") as file:
    file.write(data)
