"""Builds MantellaJournalTest.esp, the test add-on for the people of a story in the journal (see world-stories-next-doc.md, part 5). It is only
for testing, and is never part of Mantella.

    python build_journal_test.py <output folder>

It has a quest that runs the test, one quest for each of two stories, and the questions the test asks. Written byte by byte, with the
functions of the test add-on for meetings.
"""
import argparse
import struct
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "MeetingTest"))
from build_meeting_test import FORM_VERSION, LOOK_FIRST, MASTER, Alias, Question, group, objective, part, quest_data, quest_scripts, record, text # noqa: E402

PLUGIN = "MantellaJournalTest.esp"

# The IDs of this file's records. MantellaJournalTest.psc has the same ones
QUEST = 0x800
STORIES = {0x801: "MantellaJournalTestStory1", 0x802: "MantellaJournalTestStory2"}
TEXTS = {0x803: "MantellaJournalTestText1", 0x804: "MantellaJournalTestText2"} # Things whose names are the texts in the journal
SIDE_QUEST = 8 # In the list with the normal quests, and not under Miscellaneous
FIRST_MESSAGE = 0x810

MOST_PEOPLE = 5 # In each story
FIRST_PERSON = 1 # The alias of the first one
FIRST_LINE = 10 # Their line in the journal
TEXT = 6 # The alias of the thing whose name is the text
STAGES = (10, 20) # Both have the same text. With the second one, the journal has to read it again

RESULTS = ("The results are in the file MantellaJournalTest_results.txt in SKSE\\Plugins\\StorageUtilData. With Mod Organizer, this is in the "
           "folder overwrite, and otherwise in Skyrim's Data folder.")

# In the order of the IDs that MantellaJournalTest.psc has for them
QUESTIONS = [
    Question("This test finds out whether a story can have a text in the journal, and in which order its people are listed. It takes about 3 "
             "minutes.\n\nIt adds two made-up stories to your journal. It doesn't move you or anybody else. Make a save first, and load it "
             "afterwards.", ["Begin", "Not now"]),
    Question("Idolaf and the Stolen Lute: did the journal show the text about the lute?",
             ["Yes, all of it", "Only a part of it", "Something else, such as [...]", "No text at all", LOOK_FIRST]),
    Question("A Debt in Riften: did the journal show the text about the debt?",
             ["Yes, all of it", "Only a part of it", "Something else, such as [...]", "No text at all", LOOK_FIRST]),
    Question("Idolaf and the Stolen Lute: who was in the first line below the text, and who in the last?",
             ["Idolaf first, Ysolda last", "Ysolda first, Idolaf last", "Another order", LOOK_FIRST]),
    Question("A Debt in Riften: who was in the first line below the text, and who in the last?",
             ["Keerava first, Haelga last", "Haelga first, Keerava last", "Another order", LOOK_FIRST]),
    Question("Idolaf and the Stolen Lute: did the journal show the new, long text?",
             ["Yes, up to THE END", "Yes, but THE END was missing", "Still the old text", "Something else, or no text", LOOK_FIRST]),
    Question(f"The test is over. {RESULTS}\n\nNow load the save you began with.", ["OK"]),
    Question("The test can't run. It needs MantellaQuestChecks 1.3.0 or newer, PapyrusUtil and Mantella. If you have them, somebody it needs "
             "is not alive in this save.", ["OK"]),
]


def test_quest() -> bytes:
    body = part("EDID", text("MantellaJournalTest")) + part("VMAD", quest_scripts(QUEST, "MantellaJournalTest"))
    return record("QUST", QUEST, body + quest_data(0) + part("NEXT") + part("ANAM", bytes(4)))


def story_quest(form_id: int, name: str) -> bytes:
    """Has no script. The one of the test gives it a name, fills its aliases and writes its lines"""
    body = part("EDID", text(name)) + part("FULL", text("This name should have been replaced"))
    body += part("DNAM", struct.pack("<HBBII", 0, 80, 0, 0, SIDE_QUEST)) + part("NEXT")
    for stage in STAGES:
        body += part("INDX", struct.pack("<HBB", stage, 0, 0)) + part("QSDT", b"\0") + part("CNAM", text("<Alias=Text>"))
    for i in range(MOST_PEOPLE):
        body += objective(FIRST_LINE + i, "This text should have been replaced", FIRST_PERSON + i)
    body += part("ANAM", struct.pack("<I", TEXT + 1))
    for i in range(MOST_PEOPLE):
        body += Alias(FIRST_PERSON + i, f"Person{i + 1}").write()
    return record("QUST", form_id, body + Alias(TEXT, "Text").write())


def text_holder(form_id: int, name: str) -> bytes:
    """Never seen in the game, so it has no model"""
    body = part("EDID", text(name)) + part("OBND", bytes(12)) + part("FULL", text("This text should have been replaced"))
    return record("MISC", form_id, body + part("DATA", struct.pack("<If", 0, 0.0)))


def build_plugin() -> bytes:
    quests = [test_quest()] + [story_quest(form_id, name) for form_id, name in STORIES.items()]
    messages = [question.write(FIRST_MESSAGE + i, f"MantellaJournalTestQuestion{i}") for i, question in enumerate(QUESTIONS)]
    texts = [text_holder(form_id, name) for form_id, name in TEXTS.items()]
    groups = group("MISC", texts) + group("QUST", quests) + group("MESG", messages)
    light = 0x200
    count = len(texts) + len(quests) + len(messages) + 3 # The groups count too
    header = part("HEDR", struct.pack("<fII", 1.7, count, FIRST_MESSAGE + len(messages))) + part("CNAM", text("DEFAULT"))
    header += part("MAST", text(MASTER)) + part("DATA", bytes(8))
    return b"TES4" + struct.pack("<IIIIHH", len(header), light, 0, 0, FORM_VERSION, 0) + header + groups


def main() -> None:
    parser = argparse.ArgumentParser(description="Builds the data file of the test add-on for the journal")
    parser.add_argument("output", type=Path)
    output = parser.parse_args().output
    output.mkdir(parents=True, exist_ok=True)
    (output / PLUGIN).write_bytes(build_plugin())
    print(f"{PLUGIN} is in {output}")


if __name__ == "__main__":
    main()
