# World Stories: What Is Not Built Yet

December 30, 2026 · @Yuji

**This document has everything that we have planned and not built.** The other documents describe what Mantella really does: [world-stories-doc.md](world-stories-doc.md), [world-stories-player-doc.md](world-stories-player-doc.md) and [world-events-doc.md](world-events-doc.md).

- **Everything new goes in here first,** also changes to something that is already built.
- **Once something is built,** it moves to the document of its feature, and disappears from here. The other parts keep their numbers.
- **A prompt that should change** is written down here first too. The texts that Mantella uses today are in [world-stories-player-doc.md](world-stories-player-doc.md#the-texts-of-the-prompts), and for events in [world-events-doc.md](world-events-doc.md#the-prompts).

**There is nothing left that is decided and not built.** Everything here are ideas for later, small problems, and what we still have to try out.

| | What | Where it stands |
| --- | --- | --- |
| 8 | Ideas for much later | Not planned in detail. |
| 9 | Small known problems | Left as they are for now. |
| | What still has to be tested | With real language models, and in the game. |

**What was built, and where it is now:**

| Part | Built on | Where it is described |
| --- | --- | --- |
| 1. The judge decides when the next step happens | December 29, 2026 | [world-stories-doc.md](world-stories-doc.md#the-time-between-steps) |
| 2. Meetings on an agreed day and hour | December 30, 2026 | [world-stories-player-doc.md](world-stories-player-doc.md#when-they-wait-and-for-how-long) |
| 3. Family names that the AI adds | December 30, 2026 | [world-stories-doc.md](world-stories-doc.md#family-names-that-the-ai-adds) |
| 4. Your Idea | December 30, 2026 | [world-stories-doc.md](world-stories-doc.md#your-idea-starting-a-story-or-an-event-of-your-own) |
| 5. The people of a story in the journal | December 30, 2026 | [world-stories-player-doc.md](world-stories-player-doc.md#the-stories-in-the-journal) |
| 6. A story only goes on or ends | December 29, 2026 | [world-stories-doc.md](world-stories-doc.md) |
| 7. The answer formats can be edited | December 29, 2026 | [world-stories-doc.md](world-stories-doc.md#the-prompts) |
| 10. New memories get a place of their own in the next step | December 30, 2026 | [world-stories-player-doc.md](world-stories-player-doc.md#what-is-new-since-the-last-step) |

## 8. Ideas for much later

- **Small plans for ordinary people.** Ysolda tries to get a better price from a Khajiit caravan this week. Such plans make the world feel fuller, but they are also where meaningless events come from. They can be added later as stories with only one or two steps.
- **Stories that meet.** Two running stories share a person, and what happens in one changes the other.
- **Update the memories after a change by hand.** With one button, the judge would write the memories of everybody in a step again, after the player has changed its text. This needs a short prompt of its own.
- **Rumors.** People who are not part of a story hear a version of it that is incomplete or wrong.
- **Visible traces in the game**, such as a letter that the player can find.
- **People who really move in every step**, and not only in scenes with the player.
- **Stories about the player.** For example, Nazeem feels insulted by something the player said, and sets out to ruin the player's reputation in Whiterun. This could be the most exciting kind of story, because it is personal. But the language model might claim that the player did something that never happened, and not every player wants to be schemed against. Today, no story that begins by itself is about the player, and with Your Idea, only the player can start one. Later, this could be a setting of its own that is off at first, with stories that build only on conversations that really took place.

### How can children be in stories?

Children should be able to have their own stories. @Yuji decides how this works. Until then, children and teenagers are not in any story.

## 9. Small known problems, left as they are

These do little harm:

- **A visit in which the person had no time.** If they were stuck in a fight or in a scene of a quest during the whole visit, the story can still say that the player did not show up.
- **Staying in the same building for days.** It can then count as the place of a new meeting.
- **A forgotten memory.** If a memory file is locked by another program at the very moment when a step or an event is written again, that person can lose the new memory.
- **Adults whom Mantella takes for children.** The check for people under eighteen left out 10 of the 372 characters in one player's own list, although they are adults. One reason is a sentence about somebody's "teenage summers". They are not in any story.
- **"Tomorrow at midnight".** The AI takes this for the beginning of the next day, and not for its end. So this person waits one night too early.
- **Days of the week.** Mantella doesn't tell the AI which one it is. If somebody agrees to meet "on Fredas", the AI can't know the day, so they may wait right away.
- **A search that is not needed.** Mantella looks through all memory files once, even if World Stories and World Events were never turned on.

**Two small changes to World Events were suggested and not made:** 32,000 instead of 35,000 tokens for its models, the same as for World Stories, and a sentence in the handbook that an event which is written again happens today.

**Not in our hands:** Player2 has to add the feature `world-events` on its side, before players can pick a model for World Events in the Player2 app.

## What still has to be tested

Everything passes the automatic tests, with made-up answers of the AI and a made-up game. They can't show how well the AI writes, or what Skyrim itself does.

**With real language models**

- **Giving up:** does a story end when the main person has given up the goal? With GLM 5.3 Flash, it went on in all six versions, although the prompt says that it has to end.
- **A party:** does somebody wait for the player at a party that is ready when the story ends? With the newest texts, no story has got that far.
- **Your Idea:** does the story keep going in the direction of the lead, or does it lose it after a few steps? In the last test, all four stories stayed on it, one of them more weakly.

**In the game**

- **An agreed day:** does somebody wait at the hour they agreed on?
- **24 hours:** does somebody give up after that time, and does the next step follow right away?
- **MeetAt without an hour:** is the person there the whole day?
- **The journal with real stories:** does Skyrim show its notice again for a later step? Are the name and the text of a quest right after a save is loaded? Does the order stay the same when somebody is ticked off, or when the stories are turned off and on again? Does a quest work that is used again for another story?
- **The switch in Mantella's menu:** do the stories disappear and come back when it is changed?
