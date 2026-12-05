#!/usr/bin/env python3
"""Check that every top-level MojoTUI export appears in its API reference."""

from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
INIT = ROOT / "mojotui" / "__init__.mojo"
API_MAP = ROOT / "docs" / "api.md"
SITE_MAP = ROOT / "website" / "reference" / "api-map.md"
SITE_CONFIG = ROOT / "website" / ".vitepress" / "config.mts"

PACKAGE_PAGES = {
    "core": "core",
    "text": "text",
    "widgets": "widgets",
    "terminal": "terminal",
    "event": "events",
    "app": "application",
    "editor": "editor",
    "forms": "forms",
}


def fail(message: str) -> None:
    print(f"API reference check failed: {message}", file=sys.stderr)
    raise SystemExit(1)


def exported_symbols(source: str) -> dict[str, list[str]]:
    result: dict[str, list[str]] = {}
    pattern = re.compile(r"from \\.(\\w+) import \\((.*?)\\)", re.DOTALL)
    for match in pattern.finditer(source):
        package, body = match.groups()
        names = [
            item.strip()
            for item in body.split(",")
            if re.fullmatch(r"[A-Za-z_]\\w*", item.strip())
        ]
        result[package] = names
    return result


def documented(content: str, symbol: str) -> bool:
    # Accept a code span followed by a call, generic parameter, or closing tick.
    pattern = re.compile(r"`" + re.escape(symbol) + r"(?=`|\\s|\\(|\\[)")
    return pattern.search(content) is not None


def main() -> None:
    init_source = INIT.read_text(encoding="utf-8")
    api_map = API_MAP.read_text(encoding="utf-8")
    site_map = SITE_MAP.read_text(encoding="utf-8")
    site_config = SITE_CONFIG.read_text(encoding="utf-8")
    exports = exported_symbols(init_source)

    if not exports:
        fail("no top-level package exports were found in mojotui/__init__.mojo")

    missing: list[str] = []
    for package, symbols in exports.items():
        page_name = PACKAGE_PAGES.get(package)
        if page_name is None:
            fail(f"no API reference page is mapped for package '{package}'")
        page_path = ROOT / "website" / "reference" / "api" / f"{page_name}.md"
        if not page_path.is_file():
            fail(f"missing package API page: {page_path.relative_to(ROOT)}")
        page = page_path.read_text(encoding="utf-8")
        route = f"/reference/api/{page_name}"
        if route not in site_map or route not in site_config:
            fail(f"package page '{route}' is missing from the map or sidebar")
        for symbol in symbols:
            if not documented(api_map, symbol):
                missing.append(f"docs/api.md: {symbol}")
            if not documented(page, symbol):
                missing.append(f"{page_path.relative_to(ROOT)}: {symbol}")

    if missing:
        fail("undocumented exported symbols:\\n  " + "\\n  ".join(missing))

    count = sum(len(symbols) for symbols in exports.values())
    print(
        f"API reference coverage passed: {count} top-level exports across "
        f"{len(exports)} package pages."
    )


if __name__ == "__main__":
    main()
