"""Builds the two data files of the test add-on for meeting people at a place (see world-stories-player-doc.md, "The order in which we
build it"). The add-on is only for testing, and is never part of Mantella.

    python build_meeting_test.py <output folder> [--characters <skyrim_characters.csv>]

- MantellaMeetingTest.esp: a quest with aliases for people, markers and a door, a package that keeps somebody standing at a marker, two
  lines in the journal, and the questions the test asks. Written byte by byte, because Spriggit damages packages when it builds an esp.
- SKSE/Plugins/StorageUtilData/MantellaMeetingTest.json: everybody Mantella could use in a story, to count how many the game has in memory.
"""
import argparse
import csv
import json
import struct
from dataclasses import dataclass, field
from pathlib import Path

PLUGIN = "MantellaMeetingTest.esp"
MASTER = "Skyrim.esm"
FORM_VERSION = 44

# The IDs of this file's records. MantellaMeetingTest.psc and MantellaMeetingTestNew.psc have the same ones
QUEST = 0x800
QUEST_NEW = 0x801
FIRST_PACKAGE = 0x804
FIRST_MESSAGE = 0x810

# The aliases of the quest
PLAYER = 0
PEOPLE = (1, 2, 3)
MARKERS = (4, 5, 6)
DOOR = 7
PLACE = 8

# Records of Skyrim.esm
PLAYER_BASE = 0x000007
PLAYER_REF = 0x000014
WHITERUN_LOCATION = 0x018A56
STAY_AT_LOCATION = 0x082571 # The package template "StayAtCurrentLocation": walk to a location, and stand still there

HOLDS = {"whiterun_hold", "the_reach", "the_rift", "eastmarch", "haafingar", "falkreath_hold", "hjaalmarch", "the_pale", "winterhold_hold", "solstheim"}


def own(form_id: int) -> int:
    """An ID of this file, which comes after its only master"""
    return 0x01000000 | form_id


def text(value: str) -> bytes:
    return value.encode("cp1252") + b"\0"


def part(name: str, data: bytes = b"") -> bytes:
    return name.encode() + struct.pack("<H", len(data)) + data


def record(kind: str, form_id: int, body: bytes) -> bytes:
    return kind.encode() + struct.pack("<IIIIHH", len(body), 0, own(form_id), 0, FORM_VERSION, 0) + body


def group(kind: str, records: list[bytes]) -> bytes:
    body = b"".join(records)
    return b"GRUP" + struct.pack("<I4sIII", 24 + len(body), kind.encode(), 0, 0, 0) + body


# ------------------------------------------------------------------ questions

@dataclass
class Question:
    text: str
    answers: list[str]

    def write(self, form_id: int, name: str) -> bytes:
        body = part("EDID", text(name)) + part("DESC", text(self.text)) + part("INAM", bytes(4)) + part("DNAM", struct.pack("<I", 1))
        return record("MESG", form_id, body + b"".join(part("ITXT", text(answer)) for answer in self.answers))


RESULTS = ("The results are in the file MantellaMeetingTest_results.txt in SKSE\\Plugins\\StorageUtilData. With Mod Organizer, this is in the "
           "folder overwrite, and otherwise in Skyrim's Data folder.")

LOOK_FIRST = "Let me look first" # Always the last answer: the script asks again a little later

# In the order of the IDs that MantellaMeetingTest.psc has for them
QUESTIONS = [
    Question("This test finds out whether people can be brought to a meeting. It takes about 5 minutes, moves you around and changes the "
             "time.\n\nIt makes a save of its own, mmt_middle, and loads it. At the end, load the save you have now: the test puts nothing "
             "back.\n\nThere is time to look around before each question. If you need more, choose Let me look first.",
             ["Begin", "Only the journal and what comes after it", "Not now"]),
    Question("Look at the three people who have just been brought here. Are they standing well?",
             ["Yes", "No, inside of a table or a wall", "No, in the way of the door", "No, they walk around", "I don't see them", LOOK_FIRST]),
    Question("Somebody was put near you and should have walked up to you. Did you see them appear out of nowhere?",
             ["No, they just came", "Yes, I saw them appear", "They came through a door", "Nobody came", LOOK_FIRST]),
    Question("Did line A name the person and the place?",
             ["Yes, both", "Only the person", "Only the place", "Neither", "There was no line A", LOOK_FIRST]),
    Question("Did line B name the person and the place?",
             ["Yes, both", "Only the person", "Only the place", "Neither", "There was no line B", LOOK_FIRST]),
    Question("Did the arrow lead to the Bannered Mare?", ["Yes", "No, somewhere else", "There was no arrow", LOOK_FIRST]),
    Question(f"The test is over. {RESULTS}\n\nNow load the save you began with.", ["OK"]),
    Question("The test can't run. It needs MantellaQuestChecks 1.3.0 or newer, PapyrusUtil and Mantella.", ["OK"]),
    Question(f"The people in memory have been counted. {RESULTS}", ["OK"]),
]


# ------------------------------------------------------------------ package

def standing_package(form_id: int, name: str, marker: int) -> bytes:
    """Keeps somebody standing at the marker in this alias, and lets them walk back if they are pushed away. The same as
    MantellaNonFollowerConversationParticipantPackage in Mantella.esp, only with a marker instead of where they are"""
    radius = 64
    near_alias = 8
    body = part("EDID", text(name))
    body += part("PKDT", bytes.fromhex("00000400120002005cfe0000"))
    body += part("PSDT", bytes.fromhex("ffff00ffff00000000000000"))
    body += part("QNAM", struct.pack("<I", own(QUEST)))
    body += part("PKCU", struct.pack("<III", 4, STAY_AT_LOCATION, 2))
    body += part("ANAM", text("Location")) + part("PLDT", struct.pack("<III", near_alias, marker, radius))
    body += part("ANAM", text("Bool")) + part("CNAM", b"\0")
    body += part("ANAM", text("Float")) + part("CNAM", struct.pack("<f", 0.0))
    body += part("ANAM", text("Bool")) + part("CNAM", b"\1")
    body += b"".join(part("UNAM", bytes([key])) for key in (3, 10, 15, 16)) + part("XNAM", b"\x11")
    for event in ("POBA", "POEA", "POCA"):
        body += part(event) + part("INAM", bytes(4)) + part("PDTO", bytes(8))
    return record("PACK", form_id, body)


# ------------------------------------------------------------------ quest

def script_block(name: str) -> bytes:
    """One script without properties"""
    return struct.pack("<H", len(name)) + name.encode() + b"\0" + struct.pack("<H", 0)


def quest_scripts(quest: int, script: str, player_script: str = "") -> bytes:
    block = struct.pack("<hhH", 5, 2, 1) + script_block(script)
    block += struct.pack("<bHH", 2, 0, 0) # No script fragments
    if not player_script:
        return block + struct.pack("<H", 0)
    return block + struct.pack("<H", 1) + struct.pack("<HhI", 0, PLAYER, own(quest)) + struct.pack("<hhH", 5, 2, 1) + script_block(player_script)


def condition_is_player(expected: float) -> bytes:
    get_is_id = 72
    return part("CTDA", struct.pack("<IfHHIIIIi", 0, expected, get_is_id, 0, PLAYER_BASE, 0, 0, 0, -1))


@dataclass
class Alias:
    number: int
    name: str
    packages: list[int] = field(default_factory=list)

    OPTIONAL = 0x2
    IN_LOADED_AREA = 0x20
    STORES_TEXT = 0x100
    ALLOW_RESERVED = 0x200

    def write(self) -> bytes:
        """An alias that stays empty until the script fills it: nobody is the player and somebody else at the same time"""
        flags = self.OPTIONAL | self.IN_LOADED_AREA | self.STORES_TEXT | self.ALLOW_RESERVED
        body = part("ALST", struct.pack("<I", self.number)) + part("ALID", text(self.name)) + part("FNAM", struct.pack("<I", flags))
        body += condition_is_player(1.0) + condition_is_player(0.0)
        body += b"".join(part("ALPC", struct.pack("<I", own(package))) for package in self.packages)
        return body + part("VTCK", bytes(4)) + part("ALED")


def forced_alias(number: int, name: str, reference: int) -> bytes:
    return (part("ALST", struct.pack("<I", number)) + part("ALID", text(name)) + part("FNAM", bytes(4)) + part("ALFR", struct.pack("<I", reference))
            + part("VTCK", bytes(4)) + part("ALED"))


def place_alias(number: int, name: str, location: int) -> bytes:
    """Begins as Whiterun, so the journal shows whether it notices that the script puts another place in"""
    return (part("ALLS", struct.pack("<I", number)) + part("ALID", text(name)) + part("FNAM", struct.pack("<I", Alias.OPTIONAL | Alias.STORES_TEXT))
            + part("ALFL", struct.pack("<I", location)) + part("ALED"))


def objective(number: int, words: str, target: int) -> bytes:
    return part("QOBJ", struct.pack("<H", number)) + part("FNAM", bytes(4)) + part("NNAM", text(words)) + part("QSTA", struct.pack("<iI", target, 0))


def quest_data(priority: int) -> bytes:
    """Not started with the game. Of the kind whose lines are under Miscellaneous in the journal"""
    miscellaneous = 6
    return part("DNAM", struct.pack("<HBBII", 0, priority, 0, 0, miscellaneous))


def meeting_quest() -> bytes:
    body = part("EDID", text("MantellaMeetingTest")) + part("VMAD", quest_scripts(QUEST, "MantellaMeetingTest", "MantellaMeetingTestPlayer"))
    body += part("FULL", text("Mantella Meeting Test")) + quest_data(80) + part("NEXT")
    body += objective(10, "A: <Alias=Person1> is waiting for you at <Alias=Place>", DOOR)
    body += objective(20, "B: this text should have been replaced", DOOR)
    body += part("ANAM", struct.pack("<I", PLACE + 1))
    body += forced_alias(PLAYER, "Player", PLAYER_REF)
    for i, number in enumerate(PEOPLE):
        body += Alias(number, f"Person{i + 1}", [FIRST_PACKAGE + i]).write()
    for i, number in enumerate(MARKERS):
        body += Alias(number, f"Marker{i + 1}").write()
    body += Alias(DOOR, "Door").write() + place_alias(PLACE, "Place", WHITERUN_LOCATION)
    return record("QUST", QUEST, body)


def new_playthrough_quest() -> bytes:
    body = part("EDID", text("MantellaMeetingTestNew")) + part("VMAD", quest_scripts(QUEST_NEW, "MantellaMeetingTestNew"))
    body += quest_data(0) + part("NEXT") + part("ANAM", bytes(4))
    return record("QUST", QUEST_NEW, body)


# ------------------------------------------------------------------ files

def build_plugin() -> bytes:
    packages = [standing_package(FIRST_PACKAGE + i, f"MantellaMeetingTestStand{i + 1}", marker) for i, marker in enumerate(MARKERS)]
    quests = [meeting_quest(), new_playthrough_quest()]
    messages = [question.write(FIRST_MESSAGE + i, f"MantellaMeetingTestQuestion{i}") for i, question in enumerate(QUESTIONS)]
    groups = group("QUST", quests) + group("PACK", packages) + group("MESG", messages)
    light = 0x200
    count = len(packages) + len(quests) + len(messages) + 3 # The groups count too
    header = part("HEDR", struct.pack("<fII", 1.7, count, FIRST_MESSAGE + len(messages))) + part("CNAM", text("DEFAULT"))
    header += part("MAST", text(MASTER)) + part("DATA", bytes(8))
    return b"TES4" + struct.pack("<IIIIHH", len(header), light, 0, 0, FORM_VERSION, 0) + header + groups


def read_people(characters: Path) -> dict[str, list[str]]:
    """Everybody with a tag for a hold and an ID, who are the people World Stories can use"""
    people: dict[str, list[str]] = {"names": [], "baseids": [], "refids": []}
    with characters.open(encoding="utf-8-sig", newline="") as file:
        for row in csv.DictReader(file):
            tags = {tag.strip() for tag in (row["tags_overwrite"] or row["tags"] or "").split(",")}
            if row["base_id"] and tags & HOLDS:
                people["names"].append(row["name"])
                people["baseids"].append(row["base_id"][-6:])
                people["refids"].append((row["ref_id"] or "")[-6:])
    return people


def main() -> None:
    parser = argparse.ArgumentParser(description="Builds the data files of the test add-on for meetings")
    parser.add_argument("output", type=Path)
    parser.add_argument("--characters", type=Path, default=Path(r"D:\Workspace\Mantella\data\Skyrim\skyrim_characters.csv"))
    arguments = parser.parse_args()
    people = read_people(arguments.characters)
    lists = arguments.output / "SKSE" / "Plugins" / "StorageUtilData" / "MantellaMeetingTest.json"
    lists.parent.mkdir(parents=True, exist_ok=True)
    lists.write_text(json.dumps({"stringList": people}, indent=1), encoding="utf-8")
    (arguments.output / PLUGIN).write_bytes(build_plugin())
    print(f"{PLUGIN} and a list of {len(people['names'])} people are in {arguments.output}")


if __name__ == "__main__":
    main()
