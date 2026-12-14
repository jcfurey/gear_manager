#!/usr/bin/env python3
"""Checks the project rules a compiler can't: CloudKit-safe models, the model registry, logging,
project settings that must agree across targets, leftovers from the Axe Manager port, the App
Store text's length limits, and wording the app must not use.

Usage: python3 Tools/ci/check_conventions.py

Runs on any machine with Python 3.9+ (no Xcode needed), so it is CI's first, fast job and can be
run locally before pushing. Each problem prints as a GitHub annotation and a plain line; the exit
status is 1 when there are any.

To accept one flagged line on purpose, end it with `// conventions:allow <check-name>`.
"""

import json
import plistlib
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
APP = ROOT / "ShutterManager"
# The widget extension, and the folder it shares with the app. What ships to users is checked the
# same wherever it lives: logging, leftovers, wording.
EXTENSION_DIRS = [ROOT / "ShutterManagerShared", ROOT / "ShutterManagerWidgets"]
TEST_DIRS = [ROOT / "ShutterManagerTests", ROOT / "ShutterManagerUITests"]
PROJECT = ROOT / "ShutterManager.xcodeproj" / "project.pbxproj"
ENTITLEMENTS = APP / "ShutterManager.entitlements"
WEATHER_PROVIDER = "WeatherKitCloudProvider.swift"
INFO_PLIST = ROOT / "Info.plist"
WIDGETS_INFO_PLIST = ROOT / "ShutterManagerWidgets-Info.plist"
APP_SCHEMA = APP / "Utilities" / "AppSchema.swift"

BUNDLE_ID = "jcameronfurey.shuttermanager"
CLOUDKIT_CONTAINER = "iCloud.jcameronfurey.shuttermanager"
# An extension's bundle ID has to start with its app's.
EXPECTED_BUNDLE_IDS = {BUNDLE_ID, f"{BUNDLE_ID}.tests", f"{BUNDLE_ID}.uitests", f"{BUNDLE_ID}.widgets"}

problems = []


def report(check, path, line, message):
    relative = path.relative_to(ROOT) if path.is_absolute() else path
    problems.append((check, relative, line, message))


def allowed(text, check):
    return f"conventions:allow {check}" in text


def swift_files(*directories):
    for directory in directories:
        if directory.exists():
            yield from sorted(directory.rglob("*.swift"))


def code_only(line):
    """The line with string literals emptied and any // comment removed."""
    line = re.sub(r'"(?:\\.|[^"\\])*"', '""', line)
    return line.split("//", 1)[0]


# MARK: - Logging


def check_logging():
    """App code logs through os.Logger; print/NSLog output is lost on device and unfiltered."""
    pattern = re.compile(r"(?<![\w.])(print|debugPrint|NSLog|dump)\(")
    for path in swift_files(APP, *EXTENSION_DIRS):
        for number, line in enumerate(path.read_text().splitlines(), 1):
            if pattern.search(code_only(line)) and not allowed(line, "logging"):
                report("logging", path, number, "Use os.Logger, not print/debugPrint/NSLog/dump.")


# MARK: - Leftovers from the Axe Manager port


def check_port_leftovers():
    pattern = re.compile(r"guitar|axemanager|Axe Manager|theweegee|\btuner\b|fretboard", re.IGNORECASE)
    for path in swift_files(APP, *EXTENSION_DIRS, *TEST_DIRS):
        for number, line in enumerate(path.read_text().splitlines(), 1):
            if pattern.search(line) and not allowed(line, "leftovers"):
                report("leftovers", path, number, f"Axe Manager leftover: {line.strip()[:100]}")


# MARK: - SwiftData / CloudKit model rules


def model_classes():
    """{name: (path, line number of the class line, body lines with their numbers)} for every @Model."""
    models = {}
    for path in swift_files(APP):
        lines = path.read_text().splitlines()
        index = 0
        while index < len(lines):
            if code_only(lines[index]).strip().startswith("@Model"):
                # The class declaration is on this line or one of the next few.
                for offset in range(0, 4):
                    if index + offset >= len(lines):
                        break
                    match = re.search(r"\bclass\s+(\w+)", code_only(lines[index + offset]))
                    if match:
                        start = index + offset
                        models[match.group(1)] = (path, start + 1, class_body(lines, start))
                        index = start
                        break
            index += 1
    return models


def class_body(lines, start):
    """[(line number, text)] of the lines directly inside the class (brace depth 1)."""
    depth = 0
    body = []
    opened = False
    for number in range(start, len(lines)):
        code = code_only(lines[number])
        depth_before = depth
        depth += code.count("{") - code.count("}")
        if not opened and "{" in code:
            opened = True
            continue
        if opened and depth_before == 1:
            body.append((number + 1, lines[number]))
        if opened and depth <= 0:
            break
    return body


PROPERTY = re.compile(
    r"^\s*(?P<attrs>(?:@\w+(?:\([^)]*\))?\s+)*)"
    r"(?:(?:private|fileprivate|internal|public)(?:\(set\))?\s+)*"
    r"(?P<static>static\s+)?var\s+(?P<name>\w+)\s*:\s*(?P<type>[^={]+?)\s*(?P<default>=[^{]*)?(?P<brace>\{.*)?$")


def check_models():
    models = model_classes()
    names = set(models)
    for name, (path, class_line, body) in models.items():
        pending_attributes = ""
        for number, line in body:
            code = code_only(line)
            stripped = code.strip()
            if stripped.startswith("@") and " var " not in f" {stripped} ":
                pending_attributes += stripped + " "
                continue
            match = PROPERTY.match(code)
            attributes = pending_attributes + (match.group("attrs") if match else "")
            pending_attributes = ""
            if not match or match.group("static"):
                continue
            if "@Transient" in attributes:
                continue
            type_text = match.group("type").strip()
            has_default = match.group("default") is not None
            if match.group("brace") and not has_default:
                continue  # computed property
            optional = type_text.endswith("?")
            element = re.sub(r"[\[\]?!]", "", type_text).strip()
            if element in names:
                if not optional and not allowed(line, "models"):
                    report("models", path, number,
                           f"{name}.{match.group('name')}: CloudKit needs relationships to be optional ({type_text}?).")
            elif not has_default and not optional and not allowed(line, "models"):
                report("models", path, number,
                       f"{name}.{match.group('name')}: CloudKit needs a default for every non-optional attribute.")

    for path in swift_files(APP):
        for number, line in enumerate(path.read_text().splitlines(), 1):
            code = code_only(line)
            if (".unique" in code or "#Unique" in code) and not allowed(line, "models"):
                report("models", path, number, "CloudKit doesn't support unique constraints.")
            if re.search(r"deleteRule:\s*\.deny", code) and not allowed(line, "models"):
                report("models", path, number, "CloudKit doesn't support the .deny delete rule.")

    check_registry(models)


def check_registry(models):
    """Every @Model is registered in AppSchema.models, and nothing else is."""
    if not models and not APP_SCHEMA.exists():
        return
    if not APP_SCHEMA.exists():
        report("registry", APP_SCHEMA, 1, "AppSchema.swift is missing but the app has @Model types.")
        return
    text = APP_SCHEMA.read_text()
    block = re.search(r"static let models[^=]*=\s*\[(.*?)\]", text, re.DOTALL)
    if not block:
        report("registry", APP_SCHEMA, 1, "Could not find `static let models = [...]` in AppSchema.")
        return
    registered = set(re.findall(r"(\w+)\.self", block.group(1)))
    for name in sorted(set(models) - registered):
        path, line, _ = models[name]
        report("registry", path, line, f"@Model {name} is not listed in AppSchema.models.")
    for name in sorted(registered - set(models)):
        report("registry", APP_SCHEMA, 1, f"AppSchema.models lists {name}, which is not an @Model.")


def check_in_memory_containers():
    """In-memory containers (tests, previews) must not try to mirror to CloudKit."""
    for path in swift_files(APP, *TEST_DIRS):
        lines = path.read_text().splitlines()
        for number, line in enumerate(lines, 1):
            if "isStoredInMemoryOnly: true" not in code_only(line):
                continue
            window = " ".join(code_only(text) for text in lines[max(0, number - 4):number + 3])
            if "cloudKitDatabase: .none" not in window and not allowed(line, "in-memory"):
                report("in-memory", path, number, "In-memory ModelConfiguration needs cloudKitDatabase: .none.")


# MARK: - Capabilities and project settings


def load_plist(path, check):
    try:
        with path.open("rb") as handle:
            return plistlib.load(handle)
    except FileNotFoundError:
        report(check, path, 1, "File is missing.")
    except Exception as error:  # noqa: BLE001 - any parse failure is the finding
        report(check, path, 1, f"Not a valid property list: {error}")
    return None


def check_capabilities():
    entitlements = load_plist(ENTITLEMENTS, "capabilities")
    if entitlements is not None:
        containers = entitlements.get("com.apple.developer.icloud-container-identifiers", [])
        if containers != [CLOUDKIT_CONTAINER]:
            report("capabilities", ENTITLEMENTS, 1, f"iCloud containers should be [{CLOUDKIT_CONTAINER}], found {containers}.")
        if "com.apple.developer.default-data-protection" in entitlements:
            report("capabilities", ENTITLEMENTS, 1,
                   "Don't set default-data-protection: the iOS default already applies and the entitlement breaks archiving.")
    info = load_plist(INFO_PLIST, "capabilities")
    if info is not None and "remote-notification" not in info.get("UIBackgroundModes", []):
        report("capabilities", INFO_PLIST, 1, "CloudKit sync needs UIBackgroundModes → remote-notification.")
    # The timers' Live Activity: the app has to say it supports them, and the extension that
    # draws them has to be a WidgetKit extension.
    if info is not None and info.get("NSSupportsLiveActivities") is not True:
        report("capabilities", INFO_PLIST, 1, "The timers' Live Activity needs NSSupportsLiveActivities = true.")
    widgets = load_plist(WIDGETS_INFO_PLIST, "capabilities")
    if widgets is not None:
        point = widgets.get("NSExtension", {}).get("NSExtensionPointIdentifier")
        if point != "com.apple.widgetkit-extension":
            report("capabilities", WIDGETS_INFO_PLIST, 1,
                   f"NSExtensionPointIdentifier should be com.apple.widgetkit-extension, found {point}.")

    # The cloud forecast: WeatherKit answers only an app with its entitlement, and one file asks
    # for weather, so there is one place to see what leaves the device and what it costs.
    weather_users = [path for path in swift_files(APP, *EXTENSION_DIRS)
                     if re.search(r"^\s*import\s+WeatherKit\b", path.read_text(), re.MULTILINE)]
    for path in weather_users:
        if path.name != WEATHER_PROVIDER:
            report("capabilities", path, 1, f"Only {WEATHER_PROVIDER} imports WeatherKit; go through CloudForecastStore.")
    if weather_users and entitlements is not None and entitlements.get("com.apple.developer.weatherkit") is not True:
        report("capabilities", ENTITLEMENTS, 1, "WeatherKit needs com.apple.developer.weatherkit = true.")

    # Swift code that names a container must name the one in the entitlements.
    for path in swift_files(APP):
        for number, line in enumerate(path.read_text().splitlines(), 1):
            for container in re.findall(r'"(iCloud\.[\w.]+)"', line):
                if container != CLOUDKIT_CONTAINER:
                    report("capabilities", path, number, f"Container {container} doesn't match the entitlements.")


def check_project_settings():
    if not PROJECT.exists():
        report("project", PROJECT, 1, "Project file is missing.")
        return
    text = PROJECT.read_text()
    for setting in ("IPHONEOS_DEPLOYMENT_TARGET", "MARKETING_VERSION", "CURRENT_PROJECT_VERSION", "SWIFT_VERSION"):
        values = set(re.findall(rf"\b{setting} = ([^;]+);", text))
        if len(values) > 1:
            report("project", PROJECT, 1, f"{setting} differs between configurations: {sorted(values)}.")
    bundle_ids = set(re.findall(r"PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);", text))
    if bundle_ids != EXPECTED_BUNDLE_IDS:
        report("project", PROJECT, 1, f"Bundle IDs should be {sorted(EXPECTED_BUNDLE_IDS)}, found {sorted(bundle_ids)}.")
    if re.search(r"isa = PBXFileReference;[^}]*path = [^;]*\.swift;", text):
        report("project", PROJECT, 1,
               "Swift files are referenced individually; the targets use folder-synced groups, so add files on disk instead.")
    for path in sorted(APP.rglob("Contents.json")):
        try:
            json.loads(path.read_text())
        except json.JSONDecodeError as error:
            report("project", path, 1, f"Invalid JSON: {error}")


# MARK: - Wording

# The report for the user's insurer is never called anything else: the app doesn't value gear and
# says nothing about cover. This looks inside string literals, where the user would read it.
BANNED_WORDING = re.compile(r"insuranc", re.IGNORECASE)


def check_wording():
    for path in swift_files(APP, *EXTENSION_DIRS):
        for number, line in enumerate(path.read_text().splitlines(), 1):
            literals = re.findall(r'"((?:\\.|[^"\\])*)"', line.split("//", 1)[0])
            if any(BANNED_WORDING.search(literal) for literal in literals) and not allowed(line, "wording"):
                report("wording", path, number, 'Say "a report for your insurer", never "insurance".')
    for path in sorted((ROOT / "marketing").glob("*/*.txt")):
        for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            if BANNED_WORDING.search(line):
                report("wording", path, number, 'Say "a report for your insurer", never "insurance".')


# MARK: - App Store text

# App Store Connect's limits, in characters, for each file in a marketing/<version>/ folder.
STORE_TEXT_LIMITS = {
    "name.txt": 30,
    "subtitle.txt": 30,
    "promotional_text.txt": 170,
    "keywords.txt": 100,
    "description.txt": 4000,
    "whats_new.txt": 4000,
    "review_notes.txt": 4000,
    "beta_description.txt": 4000,
    "what_to_test.txt": 4000,
}


def check_store_text():
    for folder in sorted((ROOT / "marketing").glob("*/")):
        if not any((folder / name).exists() for name in STORE_TEXT_LIMITS):
            continue
        for name, limit in STORE_TEXT_LIMITS.items():
            path = folder / name
            if not path.exists():
                report("store-text", path, 1, "Missing; each version folder has every App Store field.")
                continue
            text = path.read_text(encoding="utf-8").strip()
            if not text:
                report("store-text", path, 1, "Empty.")
            elif len(text) > limit:
                report("store-text", path, 1, f"{len(text)} characters; App Store Connect allows {limit}.")
        keywords = folder / "keywords.txt"
        if keywords.exists():
            words = keywords.read_text(encoding="utf-8").strip().split(",")
            if any(word != word.strip() or not word for word in words):
                report("store-text", keywords, 1, "Separate keywords with bare commas; spaces count against the limit.")
            if len(set(word.lower() for word in words)) != len(words):
                report("store-text", keywords, 1, "A keyword is listed twice.")


# MARK: - Main


def main():
    check_logging()
    check_port_leftovers()
    check_models()
    check_in_memory_containers()
    check_capabilities()
    check_project_settings()
    check_store_text()
    check_wording()

    for check, path, line, message in problems:
        print(f"::error file={path},line={line},title=conventions/{check}::{message}")
    for check, path, line, message in problems:
        print(f"{path}:{line}: [{check}] {message}")
    if problems:
        print(f"\n{len(problems)} convention problem(s).")
        return 1
    print("All convention checks passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
