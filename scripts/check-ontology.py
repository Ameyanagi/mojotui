#!/usr/bin/env python3
"""Enforce the machine-readable MojoTUI ontology against source structure."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CONTRACT = ROOT / "architecture" / "ontology.json"

FROM_IMPORT = re.compile(
    r"(?m)^\s*from\s+(\.*)([A-Za-z_]\w*(?:\.[A-Za-z_]\w*)*)\s+import\b"
)
ABSOLUTE_IMPORT = re.compile(
    r"(?m)^\s*from\s+(mojotui(?:\.[A-Za-z_]\w*)*)"
)
DIRECT_IMPORT = re.compile(
    r"(?m)^\s*import\s+([A-Za-z_]\w*(?:\.[A-Za-z_]\w*)*)"
)


def fail(errors: list[str]) -> None:
    print("Ontology conformance failed:", file=sys.stderr)
    for error in errors:
        print(f"  - {error}", file=sys.stderr)
    raise SystemExit(1)


def imported_packages(source: str) -> set[str]:
    """Return internal package dependencies expressed by Mojo imports."""
    packages: set[str] = set()
    for match in FROM_IMPORT.finditer(source):
        dots, module = match.groups()
        if len(dots) >= 2:
            packages.add(module.split(".", 1)[0])
    for pattern in (ABSOLUTE_IMPORT, DIRECT_IMPORT):
        for match in pattern.finditer(source):
            module = match.group(1)
            parts = module.split(".")
            if parts[0] == "mojotui" and len(parts) >= 2:
                packages.add(parts[1])
    return packages


def imported_modules(source: str) -> set[str]:
    modules: set[str] = set()
    for match in FROM_IMPORT.finditer(source):
        dots, module = match.groups()
        modules.add(("." * len(dots)) + module)
    for pattern in (ABSOLUTE_IMPORT, DIRECT_IMPORT):
        for match in pattern.finditer(source):
            modules.add(match.group(1))
    return modules


PURE_FORBIDDEN_MODULES = (
    "std.io",
    "std.time",
    "std.pathlib",
    "std.os",
    "std.sys",
    "std.ffi",
    "platform",
    "terminal",
    "event",
    "app",
    "editor",
    "forms",
)


def pure_import_violations(source: str) -> list[str]:
    violations: list[str] = []
    for module in imported_modules(source):
        normalized = module.lstrip(".")
        if normalized.startswith("std."):
            if any(
                normalized == item or normalized.startswith(item + ".")
                for item in PURE_FORBIDDEN_MODULES
                if item.startswith("std.")
            ):
                violations.append(module)
        elif normalized.split(".", 1)[0] in PURE_FORBIDDEN_MODULES:
            violations.append(module)
    return sorted(violations)


def dependency_violations(
    package: str, dependencies: set[str], packages: dict
) -> list[str]:
    allowed = set(packages[package]["allowed_dependencies"])
    return sorted(
        dependency
        for dependency in dependencies
        if (
            dependency in packages
            and dependency != package
            and dependency not in allowed
        )
    )


def dependency_graph_errors(packages: dict) -> list[str]:
    errors: list[str] = []
    dependents = {name: [] for name in packages}
    indegree = {name: 0 for name in packages}
    for name, record in packages.items():
        for dependency in record["allowed_dependencies"]:
            if dependency not in packages:
                errors.append(
                    f"package {name!r} depends on undeclared package {dependency!r}"
                )
                continue
            indegree[name] += 1
            dependents[dependency].append(name)

    ready = [name for name, degree in indegree.items() if degree == 0]
    visited = 0
    while ready:
        dependency = ready.pop()
        visited += 1
        for dependent in dependents[dependency]:
            indegree[dependent] -= 1
            if indegree[dependent] == 0:
                ready.append(dependent)

    if visited != len(packages):
        cyclic = sorted(name for name, degree in indegree.items() if degree > 0)
        errors.append(
            "package dependency graph contains a cycle involving: " + ", ".join(cyclic)
        )
    return errors


def self_test() -> None:
    cases = {
        "from ..core.buffer import Buffer": {"core"},
        "from ..platform import write_all": {"platform"},
        "from .history import EditorEngine": set(),
        "from std.collections import List": set(),
        "import std.io": set(),
        "from mojotui.widgets import Block": {"widgets"},
        "import mojotui.widgets": {"widgets"},
    }
    for source, expected in cases.items():
        actual = imported_packages(source)
        if actual != expected:
            fail(
                [
                    f"import parser self-test failed for {source!r}: "
                    f"{actual} != {expected}"
                ]
            )

    fixture = {
        "core": {"allowed_dependencies": []},
        "text": {"allowed_dependencies": ["core"]},
    }
    if dependency_violations("text", {"core"}, fixture):
        fail(["allowed dependency was rejected by ontology self-test"])
    if dependency_violations("core", {"terminal"}, fixture) != ["terminal"]:
        fail(["forbidden dependency was not rejected by ontology self-test"])
    if dependency_graph_errors({
        "upper": {"allowed_dependencies": ["lower"]},
        "lower": {"allowed_dependencies": []},
    }):
        fail(["acyclic package graph was rejected by ontology self-test"])
    if not dependency_graph_errors({
        "upper": {"allowed_dependencies": ["lower"]},
        "lower": {"allowed_dependencies": ["upper"]},
    }):
        fail(["cyclic package graph was accepted by ontology self-test"])
    if "mojotui" not in imported_modules("from mojotui import Buffer"):
        fail(["root facade import was not detected by ontology self-test"])
    if pure_import_violations("from std.collections import List"):
        fail(["pure package check rejected a safe collection import"])
    if pure_import_violations("import std.io") != ["std.io"]:
        fail(["pure package check accepted a direct I/O import"])
    if pure_import_violations("from ..terminal.backend import Terminal") != [
        "..terminal.backend"
    ]:
        fail(["pure package check accepted a terminal dependency"])


def main() -> None:
    self_test()
    contract = json.loads(CONTRACT.read_text(encoding="utf-8"))
    if contract.get("schema_version") != 1:
        fail(["unsupported or missing ontology contract schema_version"])
    ontology_path = ROOT / contract["ontology"]
    if not ontology_path.is_file():
        fail([f"canonical ontology document is missing: {contract['ontology']}"])
    packages = contract["packages"]
    errors: list[str] = dependency_graph_errors(packages)

    for invariant in contract.get("invariants", []):
        evidence = invariant.get("evidence", [])
        if not evidence:
            errors.append(
                f"ontology invariant {invariant.get('id', '<unnamed>')!r} has no verification evidence"
            )
        for evidence_path in evidence:
            if not (ROOT / evidence_path).is_file():
                errors.append(
                    f"ontology invariant {invariant.get('id', '<unnamed>')!r} "
                    f"references missing evidence: {evidence_path}"
                )

    pixi_text = (ROOT / "pixi.toml").read_text(encoding="utf-8")
    for task in (contract.get("ci_gate", {}).get("pixi_task", "ontology-check"),):
        task_pattern = rf"(?m)^{re.escape(task)}\s*=\s*\{{[^\n]*\}}"
        if not re.search(task_pattern, pixi_text):
            errors.append(f"required Pixi task {task!r} is missing")
    for parent_task in contract.get("ci_gate", {}).get("required_by", []):
        task_pattern = rf"(?m)^{re.escape(parent_task)}\\s*=\\s*\\{{([^\\n]*)\\}}"
        match = re.search(task_pattern, pixi_text)
        if not match or contract["ci_gate"]["pixi_task"] not in match.group(1):
            errors.append(
                f"Pixi task {parent_task!r} does not require "
                f"{contract['ci_gate']['pixi_task']!r}"
            )

    aggregate_task = contract["ci_gate"].get("aggregate_task", "check")
    aggregate_pattern = rf"(?m)^{re.escape(aggregate_task)}\\s*=\\s*\\{{([^\\n]*)\\}}"
    aggregate_match = re.search(aggregate_pattern, pixi_text)
    if not aggregate_match:
        errors.append(f"aggregate Pixi task {aggregate_task!r} is missing")
    else:
        for required_task in contract["ci_gate"].get("aggregate_requires", []):
            if required_task not in aggregate_match.group(1):
                errors.append(
                    f"aggregate task {aggregate_task!r} does not require {required_task!r}"
                )

    test_runner = contract["ci_gate"].get("test_runner")
    test_pattern = r"(?m)^test\\s*=\\s*\\{([^\\n]*)\\}"
    test_match = re.search(test_pattern, pixi_text)
    if not test_match or (test_runner and test_runner not in test_match.group(1)):
        errors.append("Pixi test task does not invoke the ontology's behavioural test runner")
    workflow_path = ROOT / contract.get("ci_gate", {}).get(
        "workflow", ".github/workflows/ci.yml"
    )
    if not workflow_path.is_file() or "pixi run --locked check" not in workflow_path.read_text(
        encoding="utf-8"
    ):
        errors.append("CI workflow does not invoke the locked aggregate check")
    for package in packages:
        initializer = ROOT / "mojotui" / package / "__init__.mojo"
        if not initializer.is_file():
            errors.append(
                f"package {package!r} is missing its public __init__.mojo boundary"
            )
    source_files = sorted((ROOT / "mojotui").rglob("*.mojo"))
    seen_packages: set[str] = set()

    for path in source_files:
        relative = path.relative_to(ROOT).as_posix()
        parts = path.relative_to(ROOT / "mojotui").parts
        if not parts or (len(parts) == 1 and path.name == "__init__.mojo"):
            # The root package initializer is the public aggregation surface,
            # not a dependency layer of its own.
            continue
        package = parts[0]
        if package not in packages:
            errors.append(
                f"{relative}: source belongs to undeclared package {package!r}"
            )
            continue
        seen_packages.add(package)
        source = path.read_text(encoding="utf-8")
        if "mojotui" in imported_modules(source):
            errors.append(
                f"{relative}: implementation package must not import the root public facade"
            )
        violations = dependency_violations(package, imported_packages(source), packages)
        for dependency in violations:
            errors.append(
                f"{relative}: forbidden dependency {package} -> {dependency}; "
                f"allowed: {sorted(packages[package]['allowed_dependencies'])}"
            )

        if package in contract["pure_packages"]:
            for module in pure_import_violations(source):
                errors.append(
                    f"{relative}: pure package imports forbidden module {module}"
                )

    missing_packages = set(packages) - seen_packages
    for package in sorted(missing_packages):
        errors.append(
            f"ontology declares package {package!r}, but no Mojo source exists"
        )

    boundary = contract["platform_boundary"]
    platform_root = boundary["package"]
    allowed_unsafe = set(boundary["allowed_unsafe_paths"])
    unsafe_tokens = tuple(boundary["forbidden_tokens_outside"])
    for path in source_files:
        relative = path.relative_to(ROOT).as_posix()
        source = path.read_text(encoding="utf-8")
        found = [token for token in unsafe_tokens if token in source]
        if found and relative not in allowed_unsafe:
            errors.append(
                f"{relative}: unsafe/FFI token outside the audited platform allowlist: "
                + ", ".join(found)
            )
        if relative in allowed_unsafe and path.parts[-2] != platform_root:
            errors.append(
                f"{relative}: allowlisted unsafe file is outside {platform_root}/"
            )

    for rule in contract["structural_contracts"]:
        path = ROOT / rule["path"]
        if not path.is_file():
            errors.append(
                f"{rule['id']}: required source file is missing: {rule['path']}"
            )
            continue
        source = path.read_text(encoding="utf-8")
        for fragment in rule["must_contain"]:
            if fragment not in source:
                errors.append(
                    f"{rule['id']}: {rule['path']} no longer contains {fragment!r}. "
                    f"{rule['reason']}"
                )

    if errors:
        fail(errors)

    edge_count = sum(
        len(set(packages[name]["allowed_dependencies"])) for name in packages
    )
    print(
        "Ontology conformance passed: "
        f"{len(source_files)} Mojo source files, {len(packages)} packages, "
        f"{edge_count} permitted dependency edges, "
        f"{len(contract['structural_contracts'])} structural contracts."
    )


if __name__ == "__main__":
    main()
