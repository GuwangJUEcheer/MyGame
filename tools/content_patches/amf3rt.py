"""Full-fidelity AMF3 parser/writer for GameData.dat (no references written back; everything inline)."""
import struct
from datetime import datetime

UNDEF = object()


class Obj:
    def __init__(self, classname, sealed_names, sealed_vals, dynamic, is_dynamic):
        self.classname = classname
        self.sealed_names = sealed_names
        self.sealed_vals = sealed_vals
        self.dynamic = dynamic  # list of (name, value) preserving order
        self.is_dynamic = is_dynamic


class Arr:
    def __init__(self, assoc, dense):
        self.assoc = assoc
        self.dense = dense


class Date:
    def __init__(self, ms):
        self.ms = ms


class Parser:
    def __init__(self, data):
        self.d = data
        self.p = 0
        self.strs = []
        self.objs = []
        self.traits = []
        self.stats = {"classnames": set(), "assoc": 0, "undef": 0}

    def u8(self):
        v = self.d[self.p]
        self.p += 1
        return v

    def u29(self):
        v = 0
        for i in range(4):
            b = self.u8()
            if i == 3:
                return (v << 8) | b
            v = (v << 7) | (b & 0x7F)
            if not b & 0x80:
                return v
        return v

    def string(self):
        h = self.u29()
        if not h & 1:
            return self.strs[h >> 1]
        n = h >> 1
        if n == 0:
            return ""
        s = self.d[self.p:self.p + n].decode("utf-8")
        self.p += n
        self.strs.append(s)
        return s

    def value(self):
        m = self.u8()
        if m == 0:
            self.stats["undef"] += 1
            return UNDEF
        if m == 1:
            return None
        if m == 2:
            return False
        if m == 3:
            return True
        if m == 4:
            v = self.u29()
            return v - 0x20000000 if v & 0x10000000 else v
        if m == 5:
            v = struct.unpack(">d", self.d[self.p:self.p + 8])[0]
            self.p += 8
            return v
        if m == 6:
            return self.string()
        if m == 8:
            h = self.u29()
            if not h & 1:
                return self.objs[h >> 1]
            ms = struct.unpack(">d", self.d[self.p:self.p + 8])[0]
            self.p += 8
            o = Date(ms)
            self.objs.append(o)
            return o
        if m == 9:
            h = self.u29()
            if not h & 1:
                return self.objs[h >> 1]
            a = Arr([], [])
            self.objs.append(a)
            while True:
                k = self.string()
                if not k:
                    break
                a.assoc.append((k, self.value()))
                self.stats["assoc"] += 1
            for _ in range(h >> 1):
                a.dense.append(self.value())
            return a
        if m == 10:
            h = self.u29()
            if not h & 1:
                return self.objs[h >> 1]
            if not h & 2:
                tr = self.traits[h >> 2]
            else:
                if h & 4:
                    raise ValueError("externalizable")
                dyn = bool(h & 8)
                cnt = h >> 4
                cn = self.string()
                self.stats["classnames"].add(cn)
                names = [self.string() for _ in range(cnt)]
                tr = (cn, names, dyn)
                self.traits.append(tr)
            cn, names, dyn = tr
            o = Obj(cn, names, [], [], dyn)
            self.objs.append(o)
            for _ in names:
                o.sealed_vals.append(self.value())
            if dyn:
                while True:
                    k = self.string()
                    if not k:
                        break
                    o.dynamic.append((k, self.value()))
            return o
        if m == 12:
            h = self.u29()
            if not h & 1:
                return self.objs[h >> 1]
            b = self.d[self.p:self.p + (h >> 1)]
            self.p += h >> 1
            self.objs.append(b)
            return b
        raise ValueError(f"marker {m:#x} at {self.p}")

    def _adv(self, n):
        self.p += n
        return False


def w_u29(v):
    v &= 0x1FFFFFFF
    if v < 0x80:
        return bytes([v])
    if v < 0x4000:
        return bytes([(v >> 7) | 0x80, v & 0x7F])
    if v < 0x200000:
        return bytes([(v >> 14) | 0x80, ((v >> 7) & 0x7F) | 0x80, v & 0x7F])
    return bytes([(v >> 22) | 0x80, ((v >> 15) & 0x7F) | 0x80, ((v >> 8) & 0x7F) | 0x80, v & 0xFF])


def w_str(s):
    b = s.encode("utf-8")
    return w_u29((len(b) << 1) | 1) + b


def write(v):
    if v is UNDEF:
        return b"\x00"
    if v is None:
        return b"\x01"
    if v is False:
        return b"\x02"
    if v is True:
        return b"\x03"
    if isinstance(v, int):
        if -0x10000000 <= v <= 0x0FFFFFFF:
            return b"\x04" + w_u29(v & 0x1FFFFFFF)
        return b"\x05" + struct.pack(">d", float(v))
    if isinstance(v, float):
        return b"\x05" + struct.pack(">d", v)
    if isinstance(v, str):
        return b"\x06" + w_str(v)
    if isinstance(v, Date):
        return b"\x08" + w_u29(1) + struct.pack(">d", v.ms)
    if isinstance(v, Arr):
        out = b"\x09" + w_u29((len(v.dense) << 1) | 1)
        for k, x in v.assoc:
            out += w_str(k) + write(x)
        out += w_str("")
        for x in v.dense:
            out += write(x)
        return out
    if isinstance(v, (bytes, bytearray)):
        return b"\x0c" + w_u29((len(v) << 1) | 1) + bytes(v)
    if isinstance(v, Obj):
        h = (len(v.sealed_names) << 4) | 3 | (8 if v.is_dynamic else 0)
        out = b"\x0a" + w_u29(h) + w_str(v.classname)
        for n in v.sealed_names:
            out += w_str(n)
        for x in v.sealed_vals:
            out += write(x)
        if v.is_dynamic:
            for k, x in v.dynamic:
                out += w_str(k) + write(x)
            out += w_str("")
        return out
    raise TypeError(type(v))
