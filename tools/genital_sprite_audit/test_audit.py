import struct, zlib, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from audit import audit_file, dmi_states

def make_dmi(path, states):
    desc = "# BEGIN DMI\nversion = 4.0\n" + "".join(f'state = "{s}"\n\tdirs = 1\n' for s in states) + "# END DMI\n"
    def chunk(typ, data):
        c = typ + data
        return struct.pack(">I", len(data)) + c + struct.pack(">I", zlib.crc32(c))
    ihdr = struct.pack(">IIBBBBB", 1, 1, 8, 6, 0, 0, 0)
    ztxt = b"Description\x00\x00" + zlib.compress(desc.encode("latin1"))
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"zTXt", ztxt) + chunk(b"IEND", b""))

def test(tmp_path=None):
    import tempfile
    root = Path(tempfile.mkdtemp())
    f = root / "x.dmi"
    make_dmi(f, ["m_belly_pair_1_FRONT", "m_belly_pair_2_FRONT", "m_belly_pair_2_BEHIND",
                 "m_belly_pair_1_s_FRONT", "m_belly_pair_2_s_FRONT", "m_belly_pair_2_s_BEHIND",
                 "penis_knotrib_4_s", "penis_knotrib_4_s"])
    assert len(dmi_states(f)) == 8
    r = audit_file(f, root)
    assert any("m_belly_pair_1_BEHIND" in g for g in r["size_gaps"]), r
    assert any("penis_knotrib_4" in g for g in r["pairing_gaps"]), r
    assert r["duplicates"] == ["penis_knotrib_4_s"], r
    print("test_audit OK", r)

if __name__ == "__main__":
    test()
