import base
import mod


def genfiles():
    """list the sources for tests/run.nut"""
    rows = [f'    "{f}"' for d in ("hackflows", "scripts") for f in sorted(
        p.relative_to(mod.DIR).as_posix() for p in (mod.DIR / d).rglob("*") if p.is_file())]
    (mod.DIR / "tests/_files.nut").write_text("\n".join(["return [", *rows, "]", ""]))


def test():
    """check syntax and run tests/run.nut"""
    genfiles()
    base.check_compile()
    base.run("squirrel", "tests/run.nut")


def check():
    base.check_compile()
