"""Print the method-body index of every method of one class in a SWF's ABC.

FFDec's `-replace <swf> <out> <script> <pcode file> <methodBodyIndex>` needs the
index of the method body, which FFDec's own exports do not print.

usage: abc_method_bodies.py <swf> <ClassName>
"""
import struct
import sys
import zlib

DO_ABC, DO_ABC_DEFINE = 72, 82
TRAIT_SLOT, TRAIT_METHOD, TRAIT_GETTER, TRAIT_SETTER, TRAIT_CONST = 0, 1, 2, 3, 6
HAS_OPTIONAL, HAS_PARAM_NAMES = 0x08, 0x80
CLASS_PROTECTED_NS = 0x08
TRAIT_HAS_METADATA = 0x40
QNAMES, ONE_NAME_KINDS = (0x07, 0x0D), (0x0F, 0x10, 0x09, 0x0E)
MULTINAME_FIELD_COUNT = {0x07: 2, 0x0D: 2, 0x0F: 1, 0x10: 1, 0x11: 0, 0x12: 0, 0x09: 2, 0x0E: 2, 0x1B: 1, 0x1C: 1}


class Reader:
    def __init__(self, data: bytes, offset: int = 0):
        self.data, self.offset = data, offset

    def u8(self) -> int:
        self.offset += 1
        return self.data[self.offset - 1]

    def u16(self) -> int:
        self.offset += 2
        return struct.unpack_from('<H', self.data, self.offset - 2)[0]

    def u30(self) -> int:
        result = shift = 0
        while True:
            byte = self.u8()
            result |= (byte & 0x7F) << shift
            shift += 7
            if not byte & 0x80:
                return result

    def skip(self, count: int) -> None:
        self.offset += count

    def many_u30(self, count: int) -> list[int]:
        return [self.u30() for _ in range(count)]

    def string(self) -> str:
        length = self.u30()
        self.offset += length
        return self.data[self.offset - length:self.offset].decode('utf-8', 'replace')


def read_constant_pool(reader: Reader) -> tuple[list[str], list[str | None]]:
    reader.many_u30(max(0, reader.u30() - 1))   # integers
    reader.many_u30(max(0, reader.u30() - 1))   # unsigned integers
    reader.skip(8 * max(0, reader.u30() - 1))   # doubles
    strings = [''] + [reader.string() for _ in range(max(0, reader.u30() - 1))]
    for _ in range(max(0, reader.u30() - 1)):   # namespaces
        reader.u8()
        reader.u30()
    for _ in range(max(0, reader.u30() - 1)):   # namespace sets
        reader.many_u30(reader.u30())
    multinames: list[str | None] = [None]
    for _ in range(max(0, reader.u30() - 1)):
        kind = reader.u8()
        if kind == 0x1D:                        # TypeName
            reader.u30()
            reader.many_u30(reader.u30())
            multinames.append(None)
            continue
        fields = reader.many_u30(MULTINAME_FIELD_COUNT[kind])
        if kind in QNAMES:
            multinames.append(strings[fields[1]])
        elif kind in ONE_NAME_KINDS:
            multinames.append(strings[fields[0]])
        else:
            multinames.append(None)
    return strings, multinames


def read_traits(reader: Reader) -> list[tuple[int, int, int]]:
    """(name multiname index, trait kind, method index for method/getter/setter traits)."""
    traits = []
    for _ in range(reader.u30()):
        name, kind = reader.u30(), reader.u8()
        trait_type = kind & 0x0F
        method = -1
        if trait_type in (TRAIT_SLOT, TRAIT_CONST):
            reader.u30()
            reader.u30()
            if reader.u30():
                reader.u8()
        elif trait_type in (TRAIT_METHOD, TRAIT_GETTER, TRAIT_SETTER):
            reader.u30()
            method = reader.u30()
        else:                                   # class / function
            reader.u30()
            reader.u30()
        if kind & TRAIT_HAS_METADATA:
            reader.many_u30(reader.u30())
        traits.append((name, trait_type, method))
    return traits


def skip_methods_and_metadata(reader: Reader) -> None:
    for _ in range(reader.u30()):
        parameter_count = reader.u30()
        reader.u30()
        reader.many_u30(parameter_count)
        reader.u30()
        flags = reader.u8()
        if flags & HAS_OPTIONAL:
            for _ in range(reader.u30()):
                reader.u30()
                reader.u8()
        if flags & HAS_PARAM_NAMES:
            reader.many_u30(parameter_count)
    for _ in range(reader.u30()):               # metadata
        reader.u30()
        item_count = reader.u30()
        reader.many_u30(2 * item_count)


def class_method_bodies(abc: bytes, class_name: str, static: bool = False) -> dict[str, int]:
    """Method name -> body index of a class's instance methods, or of its static methods with static=True."""
    reader = Reader(abc)
    reader.u16()
    reader.u16()
    strings, multinames = read_constant_pool(reader)
    skip_methods_and_metadata(reader)
    class_count = reader.u30()
    instance_traits: dict[str, list[tuple[int, int, int]]] = {}
    class_names: list[str] = []
    for _ in range(class_count):
        name = multinames[reader.u30()]
        reader.u30()
        flags = reader.u8()
        if flags & CLASS_PROTECTED_NS:
            reader.u30()
        reader.many_u30(reader.u30())
        reader.u30()
        instance_traits[name] = read_traits(reader)
        class_names.append(name)
    static_traits: dict[str, list[tuple[int, int, int]]] = {}
    for name in class_names:
        reader.u30()
        static_traits[name] = read_traits(reader)
    for _ in range(reader.u30()):
        reader.u30()
        read_traits(reader)
    body_of_method: dict[int, int] = {}
    for body_index in range(reader.u30()):
        body_of_method[reader.u30()] = body_index
        reader.many_u30(4)
        reader.skip(reader.u30())               # code
        for _ in range(reader.u30()):           # exceptions
            reader.many_u30(5)
        read_traits(reader)
    return {
        multinames[name]: body_of_method[method]
        for name, trait_type, method in (static_traits if static else instance_traits).get(class_name, [])
        if method in body_of_method
    }


def abc_blobs(swf: bytes):
    body = zlib.decompress(swf[8:]) if swf[:3] == b'CWS' else swf[8:]
    offset = (5 + (body[0] >> 3) * 4 + 7) // 8 + 4
    while offset < len(body):
        header = struct.unpack_from('<H', body, offset)[0]
        offset += 2
        tag, length = header >> 6, header & 63
        if length == 63:
            length = struct.unpack_from('<I', body, offset)[0]
            offset += 4
        payload = body[offset:offset + length]
        if tag == DO_ABC:
            yield payload
        elif tag == DO_ABC_DEFINE:
            yield payload[payload.index(b'\0', 4) + 1:]
        offset += length


def main() -> None:
    swf_path, class_name = sys.argv[1:3]
    swf = open(swf_path, 'rb').read()
    for number, abc in enumerate(abc_blobs(swf)):
        bodies = class_method_bodies(abc, class_name)
        if bodies:
            print(f'ABC tag #{number}')
            for name, index in sorted(bodies.items(), key=lambda item: item[1]):
                print(f'  {index:6d}  {name}')


if __name__ == '__main__':
    main()
