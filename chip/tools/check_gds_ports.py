"""List GDSII TEXT records owned directly by a named cell, without flattening."""

import argparse
import struct
import sys


def records(stream):
    while True:
        header = stream.read(4)
        if len(header) != 4:
            raise ValueError("Missing GDSII ENDLIB or truncated record header")
        size, kind, _ = struct.unpack(">HBB", header)
        if size < 4 or size % 2:
            raise ValueError("Invalid GDSII record length")
        data = stream.read(size - 4)
        if len(data) != size - 4:
            raise ValueError("Truncated GDSII record")
        if kind == 0x04:  # ENDLIB, possibly followed by padding
            return
        yield kind, data


def show_texts(stream, cell):
    in_cell = found_cell = False
    text = None
    count = 0
    clocks = 0
    for kind, data in records(stream):
        if kind == 0x06:  # STRNAME
            in_cell = data.rstrip(b"\0") == cell.encode("ascii")
            found_cell |= in_cell
        elif kind == 0x07:  # ENDSTR
            in_cell = False
        elif in_cell:
            if kind == 0x0C:  # TEXT
                text = {}
            elif text is not None:
                if kind in (0x0D, 0x16):  # LAYER, TEXTTYPE
                    text[kind] = struct.unpack(">H", data)[0]
                elif kind == 0x19:  # STRING
                    text[kind] = data.rstrip(b"\0").decode("ascii", "replace")
                elif kind == 0x11:  # ENDEL
                    label = text[0x19]
                    print("{}/{}  {}".format(text[0x0D], text[0x16], label))
                    count += 1
                    clocks += label == "clk"
                    text = None
    if not found_cell:
        raise ValueError("Cell not found: " + cell)
    print("{}: top-level TEXT={}, exact clk={}".format(cell, count, clocks))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("gds")
    parser.add_argument("cell", nargs="?", default="cpu_padded")
    args = parser.parse_args()
    try:
        with open(args.gds, "rb") as gds_stream:
            show_texts(gds_stream, args.cell)
    except (OSError, ValueError, struct.error, KeyError) as exc:
        sys.exit("GDS read failed: {}".format(exc))
