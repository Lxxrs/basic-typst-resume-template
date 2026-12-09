"""The steps scripts/check, scripts/ats and scripts/assets share.

Each builds the package as Typst Universe ships it (with scripts/package),
initializes its template in a project, as `typst init` does, and compiles
against the built package with only the fonts Typst bundles, so the result
doesn't depend on the machine.
"""

from collections.abc import Callable, Iterator
from contextlib import contextmanager
from dataclasses import dataclass
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import tomllib


ROOT = Path(__file__).resolve().parent.parent
COMPILER = os.environ.get("TYPST", "typst")
MANIFEST = tomllib.loads((ROOT / "typst.toml").read_text(encoding="utf-8"))
PACKAGE, TEMPLATE = MANIFEST["package"], MANIFEST["template"]
SPEC = f'@preview/{PACKAGE["name"]}:{PACKAGE["version"]}'


@dataclass
class Packaged:
    """The built package in a temporary package path, and a project made from its template."""

    temporary: Path
    packages: Path  # the package path: the package is in preview/<name>/<version>/
    bundle: Path  # that folder: the package's files
    project: Path  # the template's files, as `typst init` copies them
    entrypoint: Path  # the template's main file in the project

    def languages(self) -> dict[str, Path]:
        """The template once per language of src/lang/: "template" as it is, in
        English, and "template-<code>" for each other language, set by replacing
        its `lang: "en",`."""
        main = self.entrypoint.read_text(encoding="utf-8")
        if main.count('lang: "en",') != 1:
            raise ValueError('the starter template must set `lang: "en",` once')
        sources = {"template": self.entrypoint}
        for code in sorted(path.stem for path in (self.bundle / "src/lang").glob("*.toml")):
            if code != "en":
                variant = self.project / f"main-{code}.typ"
                variant.write_text(main.replace('lang: "en",', f'lang: "{code}",'), encoding="utf-8")
                sources[f"template-{code}"] = variant
        return sources

    def compile(
        self, name: str, source: Path, output: Path, *options: str,
        root: Path | None = None, strict: bool = True, log: Path | None = None,
    ) -> None:
        """Compile source (named name in messages) to output. root defaults to
        the project. Fails on an error, and if strict also on a warning; log
        keeps the diagnostics either way."""
        result = subprocess.run(
            [COMPILER, "compile", "--root", str(root or self.project), "--package-path", str(self.packages),
             "--package-cache-path", str(self.temporary / "cache"), "--ignore-system-fonts",
             "--diagnostic-format", "short", *options, str(source), str(output)],
            capture_output=True, text=True,
        )
        if log:
            log.write_text(result.stderr, encoding="utf-8")
        if result.returncode or strict and re.search(r"(?:^|\s)warning:", result.stderr):
            rule = " (warnings are errors)" if strict else ""
            raise ValueError(f"compiling {name} failed{rule}:\n{result.stderr}")


@contextmanager
def packaged(prefix: str, quiet: bool = False) -> Iterator[Packaged]:
    """Build the package into a temporary folder named prefix..., removed
    afterwards, and initialize its template there. quiet hides the packaging
    summary."""
    with tempfile.TemporaryDirectory(prefix=prefix) as temporary:
        temporary = Path(temporary)
        packages = temporary / "packages"
        subprocess.run(
            [str(ROOT / "scripts/package"), str(packages / "preview")],
            check=True, stdout=subprocess.DEVNULL if quiet else None,
        )
        bundle = packages / "preview" / PACKAGE["name"] / PACKAGE["version"]
        project = temporary / "project"
        shutil.copytree(bundle / TEMPLATE["path"], project)
        yield Packaged(temporary, packages, bundle, project, project / TEMPLATE["entrypoint"])


def run(main: Callable[[], None], failure: str) -> None:
    """Run a script's main; an expected error exits with failure and its message."""
    try:
        main()
    except (OSError, ValueError, KeyError, subprocess.CalledProcessError) as error:
        sys.exit(f"{failure}: {error}")
