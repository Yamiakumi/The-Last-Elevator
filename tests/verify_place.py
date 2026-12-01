from pathlib import Path
import sys
import xml.etree.ElementTree as ET


root = Path(__file__).resolve().parents[1]
place_path = Path(sys.argv[1]) if len(sys.argv) > 1 else root / "The Last Elevator - Release Candidate.rbxlx"
place = ET.parse(place_path).getroot()
assert place.tag == "roblox" and place.get("version") == "4", "Expected a Roblox XML place"


def named_child(parent, name):
    for item in parent.findall("Item"):
        if item.findtext("Properties/string[@name='Name']") == name:
            return item
    raise AssertionError(f"Missing instance {name!r}")


sources = {
    "shared": ["ReplicatedStorage", "Shared"],
    "server": ["ServerScriptService", "Elevator"],
    "client": ["StarterPlayer", "StarterPlayerScripts", "ElevatorClient"],
}
script_count = 0
for directory, hierarchy in sources.items():
    destination = place
    for component in hierarchy:
        destination = named_child(destination, component)
    for source in sorted((root / "src" / directory).glob("*.luau")):
        name = source.stem
        expected_class = "ModuleScript"
        if name.endswith(".server"):
            name = name.removesuffix(".server")
            expected_class = "Script"
        elif name.endswith(".client"):
            name = name.removesuffix(".client")
            expected_class = "LocalScript"
        script = named_child(destination, name)
        assert script.get("class") == expected_class, source
        serialized = script.findtext("Properties/ProtectedString[@name='Source']")
        if serialized is None:
            serialized = script.findtext("Properties/string[@name='Source']")
        assert serialized == source.read_text(encoding="utf-8"), source
        script_count += 1

assert script_count >= 20, "Expected complete server, shared, and client trees"
print(f"Verified the place contains all {script_count} Luau sources at the expected locations.")
