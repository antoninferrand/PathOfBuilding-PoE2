"""Run native regression tests on a disposable copy after tools/macos/package_app.sh."""
import os
from pathlib import Path
import subprocess
import tempfile

here = Path(__file__).resolve().parent
bundle = here.parents[1] / "dist/macos-arm64/Path of Building (PoE2).app"
with tempfile.TemporaryDirectory(dir="/private/tmp") as tmp:
    app = Path(tmp) / bundle.name
    subprocess.run(["cp", "-R", bundle, app], check=True)
    launch = app / "Contents/Resources/src/Launch.lua"
    with launch.open("a") as script:
        script.write('\nfunction GetUserPath() return assert(os.getenv("POB_TEST_HOME")) end\n')
        script.write('dofile(os.getenv("POB_TEST_SCRIPT"))\n')
    trees = launch.parent / "TreeData"
    assert len(list(trees.glob("*/tree.lua"))) == 1
    for case in ("trees", "save", "noSave", "clean", "folders"):
        test = case if case in ("trees", "folders") else "quit"
        home = Path(tmp) / case
        home.mkdir()
        env = dict(os.environ, HOME=str(home), CFFIXED_USER_HOME=str(home),
                   POB_TEST_HOME=str(home), POB_TEST_CASE=case,
                   POB_TEST_SCRIPT=str(here / f"{test}.lua"))
        subprocess.run([app / "Contents/MacOS/PathOfBuilding-PoE2"],
                       env=env, check=True, timeout=60)
        assert (home / "passed").exists(), f"Premature quit during {case}"
        builds = list(home.rglob("Quit test.xml"))
        if case == "save":
            assert len(builds) == 1 and 'level="42"' in builds[0].read_text()
        else:
            assert not builds
        print(f"PASS {case}", flush=True)
