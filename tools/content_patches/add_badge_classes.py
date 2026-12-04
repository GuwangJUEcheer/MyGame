"""Give every title-badge symbol of Effect_PaiHangBang.swf an ABC class.

The client builds a badge with the class named by the ranking's iconLink. The swf's own ABC
defines one trivial MovieClip class per original symbol (Effect_PaiHangBang_0 .. _24); the symbols added
later (_25 and up) only have a SymbolClass entry, so the ones past _24 never appeared over the head.

This rewrites the ABC so each symbol that has a SymbolClass entry also has a class, cloning
the last existing class (a Flash-authored one) for every missing name.

Run with --apply to write the swf (back it up first).
"""
from __future__ import annotations

import argparse
import struct
import zlib
from dataclasses import dataclass, field

import build_byakugan_rank_title as base

DO_ABC2, SYMBOL_CLASS = 82, 76


class Reader:
    def __init__(self, data: bytes):
        self.data, self.offset = data, 0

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

    def bytes(self, count: int) -> bytes:
        self.offset += count
        return self.data[self.offset - count:self.offset]


def u30(value: int) -> bytes:
    out = bytearray()
    while True:
        byte = value & 0x7F
        value >>= 7
        out.append(byte | (0x80 if value else 0))
        if not value:
            return bytes(out)


MULTINAME_FIELDS = {0x07: 2, 0x0D: 2, 0x0F: 1, 0x10: 1, 0x11: 0, 0x12: 0, 0x09: 2, 0x0E: 2}


@dataclass
class Abc:
    minor: int = 0
    major: int = 0
    strings: list[bytes] = field(default_factory=list)          # without the implicit entry 0
    namespaces: list[tuple[int, int]] = field(default_factory=list)
    namespace_sets: list[list[int]] = field(default_factory=list)
    multinames: list[tuple[int, list[int]]] = field(default_factory=list)
    methods: list[bytes] = field(default_factory=list)          # raw method_info
    instances: list[dict] = field(default_factory=list)
    class_inits: list[int] = field(default_factory=list)
    scripts: list[int] = field(default_factory=list)
    script_class_names: list[int] = field(default_factory=list)  # the single class trait of each script
    bodies: list[dict] = field(default_factory=list)


def read_abc(data: bytes) -> Abc:
    r, abc = Reader(data), Abc()
    abc.minor, abc.major = r.u16(), r.u16()
    assert r.u30() == 0 and r.u30() == 0 and r.u30() == 0        # no integers / uints / doubles in this swf
    abc.strings = [r.bytes(r.u30()) for _ in range(max(0, r.u30() - 1))]
    abc.namespaces = [(r.u8(), r.u30()) for _ in range(max(0, r.u30() - 1))]
    abc.namespace_sets = [[r.u30() for _ in range(r.u30())] for _ in range(max(0, r.u30() - 1))]
    for _ in range(max(0, r.u30() - 1)):
        kind = r.u8()
        abc.multinames.append((kind, [r.u30() for _ in range(MULTINAME_FIELDS[kind])]))
    for _ in range(r.u30()):
        start = r.offset
        parameters = r.u30()
        r.u30()
        for _ in range(parameters):
            r.u30()
        r.u30()
        flags = r.u8()
        assert not flags & 0x88, 'optional/named parameters are not used by these classes'
        abc.methods.append(data[start:r.offset])
    assert r.u30() == 0                                          # metadata
    class_count = r.u30()
    for _ in range(class_count):
        name, super_name, flags = r.u30(), r.u30(), r.u8()
        protected = r.u30() if flags & 8 else None
        assert r.u30() == 0
        abc.instances.append(dict(name=name, super=super_name, flags=flags, protected=protected, init=r.u30()))
        assert r.u30() == 0
    for _ in range(class_count):
        abc.class_inits.append(r.u30())
        assert r.u30() == 0
    for _ in range(r.u30()):
        abc.scripts.append(r.u30())
        assert r.u30() == 1
        name, kind, slot, class_index = r.u30(), r.u8(), r.u30(), r.u30()
        assert kind == 4
        abc.script_class_names.append((name, class_index, slot))
    for _ in range(r.u30()):
        method, stack, locals_, init_depth, depth = r.u30(), r.u30(), r.u30(), r.u30(), r.u30()
        code = r.bytes(r.u30())
        assert r.u30() == 0 and r.u30() == 0
        abc.bodies.append(dict(method=method, stack=stack, locals=locals_, init_depth=init_depth, depth=depth, code=code))
    assert r.offset == len(data)
    return abc


def write_abc(abc: Abc) -> bytes:
    out = bytearray(struct.pack('<HH', abc.minor, abc.major))
    out += u30(0) + u30(0) + u30(0)
    out += u30(len(abc.strings) + 1) + b''.join(u30(len(s)) + s for s in abc.strings)
    out += u30(len(abc.namespaces) + 1) + b''.join(bytes([kind]) + u30(name) for kind, name in abc.namespaces)
    out += u30(len(abc.namespace_sets) + 1) + b''.join(u30(len(s)) + b''.join(u30(i) for i in s) for s in abc.namespace_sets)
    out += u30(len(abc.multinames) + 1) + b''.join(bytes([kind]) + b''.join(u30(f) for f in fields) for kind, fields in abc.multinames)
    out += u30(len(abc.methods)) + b''.join(abc.methods)
    out += u30(0)
    out += u30(len(abc.instances))
    for inst in abc.instances:
        out += u30(inst['name']) + u30(inst['super']) + bytes([inst['flags']])
        if inst['flags'] & 8:
            out += u30(inst['protected'])
        out += u30(0) + u30(inst['init']) + u30(0)
    for init in abc.class_inits:
        out += u30(init) + u30(0)
    out += u30(len(abc.scripts))
    for init, (name, class_index, slot) in zip(abc.scripts, abc.script_class_names):
        out += u30(init) + u30(1) + u30(name) + bytes([4]) + u30(slot) + u30(class_index)
    out += u30(len(abc.bodies))
    for body in abc.bodies:
        out += (u30(body['method']) + u30(body['stack']) + u30(body['locals']) + u30(body['init_depth']) + u30(body['depth'])
                + u30(len(body['code'])) + body['code'] + u30(0) + u30(0))
    return bytes(out)


def add_class(abc: Abc, name: str) -> None:
    """Clone the newest Flash-authored class (instance 0): its strings, protected namespace, two multinames, three methods and bodies."""
    template = abc.instances[0]
    assert abc.strings[abc.multinames[template['name'] - 1][1][1] - 1].startswith(b'Effect_PaiHangBang_')
    first_string = len(abc.strings) + 1
    abc.strings += [name.encode(), f'{name}/{name}'.encode()]
    namespace = len(abc.namespaces) + 1
    abc.namespaces.append((0x18, first_string))
    qname, late = len(abc.multinames) + 1, len(abc.multinames) + 2
    abc.multinames += [(0x07, [1, first_string]), (0x09, [first_string, 1])]
    class_index = len(abc.instances)
    script_init = next(init for init, (_, index, _slot) in zip(abc.scripts, abc.script_class_names) if index == 0)
    clones = {}
    for role, method in (('class_init', abc.class_inits[0]), ('instance_init', template['init']), ('script_init', script_init)):
        clones[role] = len(abc.methods)
        abc.methods.append(abc.methods[method])
        body = next(b for b in abc.bodies if b['method'] == method)
        code = rewrite_script_init(body['code'], class_index, qname, late) if role == 'script_init' else body['code']
        abc.bodies.append(dict(body, method=clones[role], code=code))
    abc.instances.append(dict(template, name=qname, protected=namespace, init=clones['instance_init']))
    abc.class_inits.append(clones['class_init'])
    abc.scripts.append(clones['script_init'])
    abc.script_class_names.append((qname, class_index, 1))


def rewrite_script_init(code: bytes, new_class: int, qname: int, late: int) -> bytes:
    """getlocal0 pushscope findpropstrict <late> ... newclass <0> popscope*6 initproperty <qname> returnvoid; every operand fits in one byte."""
    out = bytearray(code)
    assert out[:3] == bytes([0xD0, 0x30, 0x5D]) and out[-1] == 0x47 and out[-3] == 0x68
    out[3] = late
    newclass = out.index(0x58)
    assert out[newclass + 1] == 0
    out[newclass + 1] = new_class
    out[-2] = qname
    assert max(late, new_class, qname) < 0x80
    return bytes(out)


def rebuild(swf: bytes) -> bytes:
    header, tags = base.read_swf(swf)
    bound = {}
    for code, payload in tags:
        if code == SYMBOL_CLASS:
            count, offset = struct.unpack_from('<H', payload)[0], 2
            for _ in range(count):
                end = payload.index(0, offset + 2)
                bound[payload[offset + 2:end].decode()] = struct.unpack_from('<H', payload, offset)[0]
                offset = end + 1
    rebuilt = []
    for code, payload in tags:
        if code == DO_ABC2:
            body_start = payload.index(0, 4) + 1
            abc = read_abc(payload[body_start:])
            have = {abc.strings[abc.multinames[inst['name'] - 1][1][1] - 1].decode() for inst in abc.instances}
            for name in sorted(set(bound) - have, key=lambda n: int(n.rsplit('_', 1)[1])):
                add_class(abc, name)
            payload = payload[:body_start] + write_abc(abc)
        rebuilt.append((code, payload))
    body = base.write_tags(header, rebuilt)
    return b'CWS' + swf[3:4] + struct.pack('<I', len(body) + 8) + zlib.compress(body, 9)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    parser.add_argument('--out', help='write the rebuilt swf here instead (preview)')
    arguments = parser.parse_args()
    swf = base.SWF.read_bytes()
    rebuilt = rebuild(swf)
    print('swf', len(swf), '->', len(rebuilt))
    if arguments.out:
        open(arguments.out, 'wb').write(rebuilt)
    if arguments.apply:
        base.SWF.write_bytes(rebuilt)
        print('written', base.SWF)


if __name__ == '__main__':
    main()
