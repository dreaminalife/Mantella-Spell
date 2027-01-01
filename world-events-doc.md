# World Events: Things That Happen in Skyrim in a Single Day

December 28, 2026 · @Yuji

**Where it stands:** World Events is built, and tested with a made-up game and a made-up language model. It has not been tried in the game yet. World Events is a feature of its own, next to World Stories ([world-stories-doc.md](world-stories-doc.md)). It works in the same way, so this document only explains in detail what is different.

## What it does

In World Stories, somebody in Skyrim follows a goal for several days, step by step. A world event is the same thing, but it begins and ends on one day. Somebody wants something, tries to get it, and at the end of the day it is clear whether they did. Nothing follows by itself.

The player finds out about it by talking to the people who were part of it. As in World Stories, it is only text: nobody walks anywhere because of an event, and nothing in the game world changes.

## Words used in this document

- **Event:** one person's attempt to get something they want, which begins and ends on the same day.
- **Main person:** the person whose goal the event is about.
- **Drive:** what makes the main person act, such as Pride or Money.
- **Writer:** the language model that invents three versions of every event.
- **Judge:** the language model that picks the best version, fixes what does not make sense in it, and writes what everybody remembers.
- **Hold:** one of the nine regions of Skyrim, such as Whiterun Hold.

## An example

This example was written by hand, to show what belongs to an event.

**The Better Offer.** Main person: Ysolda. Drive: Money. The others: Ri'saad and Belethor.

> Ysolda goes to the Khajiit caravan outside Whiterun to buy a bundle of furs from Ri'saad. To get a lower price, she claims that Belethor has offered her the same furs for less. While they are still talking, Belethor comes by to look at the goods himself. Ri'saad asks him about the offer, and Belethor laughs, because he has never made one. Ri'saad sells the whole bundle to Belethor, and Ysolda goes home with nothing.

This is what they remember:

- **Ysolda** lied to Ri'saad about an offer from Belethor, and was caught. She is embarrassed, and would rather not talk about it.
- **Ri'saad** knows that Ysolda lied to him about a price. He will not simply believe her the next time.
- **Belethor** bought the furs, and knows that Ysolda used his name for a lie. He finds it funny, and thinks that she owes him something.

Nobody else in Whiterun knows about it.

## Stories and events compared

| | World Stories | World Events |
| --- | --- | --- |
| How long it takes | Several days, in up to six steps | One day |
| How it begins | Somebody wants something | The same |
| How it ends | With the last step | On the same day |
| Requests to the language models | Two for each step | Two for the whole event |
| Who remembers it | Those who took part or learned of it | The same |
| What the player can change | How the story goes on | Nothing, because it is already over. But people remember what the player says about it. |

## Two separate features

World Events and World Stories have nothing to do with each other. Each has its own switch, settings, language models, prompts, drives, list, file and log. One works in the same way whether the other is on or off, and neither takes places or people away from the other.

They only meet in what people remember. Both add to the memories of the people who took part, and both read all memories before they write something new. If Jon has lost his purse in an event, the next step of a story about Jon can take that into account, as if he had told somebody about it in a conversation.

## How to keep events from being pointless

If we ask a language model for "an event that happens in Whiterun", we get something small that leads nowhere, such as Nazeem buying cabbage. So we ask for a very short story instead, with everything that gives a story its purpose:

- The main person wants something specific, for a reason from their own life.
- Something real makes it hard to get.
- The others want something of their own.
- At the end of the day, the matter is settled, and something stays behind that somebody will still care about.

## How an event is made

Once for each new day in the game, Mantella checks whether there is room for an event:

1. It draws the main person from the hold where the player is, and up to seven others who share a tag with them. It also draws three drives. If the player starts an event themselves, they can select the people, and write how it begins (see "What the player sees").
2. The writer receives the bios and memories of these people, and invents three versions of the event, one for each drive.
3. The judge picks the best one, fixes it, and writes what each person remembers.
4. The memories are added to the people in the event. From then on, they can talk about it.

If the language model does not answer, no event is made, and nothing is saved. After two failures in a row, Mantella stops for this day. It tries again on the next day in the game, or when a save from the same day is loaded. This does not affect the stories, and a problem with the stories does not affect the events.

An answer is only used if every field is filled in, at least one person besides the main person takes part, and everybody in it gets a memory. If the AI adds a family name to somebody who has only one name, Mantella knows who is meant, as in [World Stories](world-stories-doc.md#family-names-that-the-ai-adds). The same goes for [titles](world-stories-doc.md#titles-in-front-of-a-name).

## How many events there are

World Stories has a number of places, and a story keeps its place until it is over. An event is over on the same day, so it needs another rule: **it keeps its place until the time between two events has passed.** This time is drawn at random.

With the values at the start, there are three places, and one or two days between events:

| Day | What happens |
| --- | --- |
| Day 10 | All three places are free, so three events happen. Mantella draws one day for the first place, and two days for the other two. |
| Day 11 | The first place is free again, so one event happens. Mantella draws two days for it. |
| Day 12 | The other two places are free again, so two events happen. |

This makes about two events for each day in the game. If the player skips ten days at once, there are at most as many new events as there are places, and not ten times as many.

## Who can be in an event

Nobody who is dead, traveling with the player, in a conversation at that moment, without a bio, or on the list of people to leave out of events. The player is never part of an event. In addition:

- **Nobody twice on the same day.** Somebody who has been in an event today cannot be in another event before the next day.
- **Main persons change.** Whoever was the main person of an event in the last thirty days is only drawn again if nobody else is left.
- **Stories do not count.** Somebody from a running story can be in an event, and the other way round. The writer sees in their memories what they are going through.

## After an event

An event never continues by itself. But everybody in it remembers it, and the writer reads these memories when the same people are drawn for another event. Ysolda's lie can come up again in this way.

What the player says about it also counts, like every conversation. If the player tells Ysolda that Ri'saad has forgiven her, she remembers that, and the writer sees it the next time.

**When an older save is loaded,** events are treated like the steps of a story. If the player goes back from Day 12 to Day 9, the events of Day 10 to Day 12 disappear from everybody's memories, and come back on their days without a new request. Events that are waiting for their day keep their places, so no others are made in the meantime. If somebody from an event is in a conversation when its day comes, it waits until the conversation is over.

**An event does not come back, and is deleted instead,** if somebody in it

- has had a new conversation with the player since the older save was loaded,
- has died, is no longer in the game, or no longer has a bio,
- is traveling with the player now, or was put on the list of people to leave out, or
- knows about a quest that has gone differently this time.

Later events that are still waiting and share a person with the deleted one are deleted too, because they may build on it.

## The settings

World Events has its own copy of the settings of World Stories, with the same values at the start. A change to one never changes the other. Two settings are left out, because an event has no further steps: Most Steps per Story and New People Suggested for Each Step.

| Setting | At the start | What it does |
| --- | --- | --- |
| Enable World Events | Off | Events happen by themselves. |
| Events at the Same Time | 3 | How many places there are for events, as described above. |
| Additional Events in a New Hold | 2 | How many more events can happen when you move to a hold where none has happened lately, although all places are taken. |
| Most New Events per Day | No limit | How many events can happen by themselves on one day in the game. |
| Shortest and Longest Time Between Events | 1 and 2 days | How long an event keeps its place. |
| People Suggested for an Event | 7 | How many people the writer can pick from, besides the main person. |
| Pause Between Event Checks (Real Minutes) | 0, no pause | How much time has to pass on your own clock before new events are written. |
| People I Want Events About | Empty | The main person is drawn from this list, if somebody on it lives in the hold where you are. |
| People to Leave Out of Events | Empty | These people are never part of an event. |

**The drives** have their own table for events. It starts with the same twenty-eight drives, and turning one off for events does not turn it off for stories. There is no table for how an event can turn out, because the writer decides how it ends.

**The language models** are on the Large Language Model tab: **World Events Writer** and **World Events Judge**. Both start with OpenRouter's free model, `openrouter/free`, like those of World Stories. The trials used other models, so we do not know yet how good its events are. Their answers can be up to 35,000 tokens long, because the writer needs room for three whole events and its thinking. In the trials, it used up to 10,700. A model profile with a lower limit cuts the answer off: with 5,000 tokens, the writer had to be asked again.

**One table is used by both:** Your Tags for Each Hold, on the tab Where People Live inside the World tab. It only says where people live, and this is the same for events and stories.

## What the player sees

**On the World tab,** World Events has a tab of its own, **Events**, built like the one for [World Stories](world-stories-doc.md#what-the-player-sees-on-the-world-tab): the switch, the list of its events, and then its settings and drives, folded. In the list, each event shows its title, main person, hold and day, and whether it has not happened yet. After an older save was loaded, it can still be ahead. An open event takes the place of all this and reads like an open story: at the top a panel with its title, the people in it, the hold and the day, then what happens, with what everybody remembers folded under it. The drive (or "Your Idea"), the tag and the other texts are folded under **What the event is about**. The buttons are:

- **Start an Event** makes one right away, in the hold where the player is. It is in the folded part **Start an event yourself**, below the list. Above it are the fields **Main Person**, **Other People**, **Your Idea** and **Tag**, with which the player decides who takes part and how the event begins. They work as for a story, and are described in [Your Idea](world-stories-doc.md#your-idea-starting-a-story-or-an-event-of-your-own). If they are empty, everybody is drawn as usual.
- **Write Again**, next to the title, asks first and then replaces the event with a new one, with the same main person, suggested people and drives. If it came from an idea of the player, it uses the same idea and the same selected people again. The old memories disappear, and the judge writes new ones. The new event happens today. If the old one was still waiting for its day, the new one keeps that day. If the request fails, the old event stays.
- **Delete** is next to it. It also asks first, and removes the event from the list and from everybody's memories.
- **+ Add somebody** is under **What everybody remembers**. The player writes a name and what this person remembers.

Every text of an event can be changed by hand, and so can what each person remembers. The player clicks the text, and it becomes a box in the same spot, as in a story. People can also be added to an event, or removed from it.

**In the Bio Editor,** there is a button **Start an Event About This NPC**. **In the Tag Editor,** there is a button **Start an Event with This Tag**. All buttons also work while World Events is off.

**In the memories of a person,** the entry has the line `[Event 12]` above it. The events are counted separately from the stories. This line is never sent to a language model.

## The prompts

World Events has two prompts of its own on the Prompts tab: **World Events: New Event Prompt** for the writer, and **World Events: Judge Prompt**. Each is followed by its answer format, which can be edited too, as in World Stories (see [world-stories-doc.md](world-stories-doc.md#the-prompts)). Both prompts start from your prompts for World Stories. Changing one of them never changes a prompt of World Stories.

As in the other prompts, the version that comes with Mantella has no text about the modern world. Players who want one have to add it to these prompts themselves.

The conditions `player_idea`, `people_selected` and `only_selected_people` belong to [Your Idea](world-stories-doc.md#your-idea-starting-a-story-or-an-event-of-your-own). For an event that begins by itself, the AI gets the prompts as if these parts were not there.

The prompt for the writer is the one for new stories, with these changes:

- It says "event" instead of "story" where that is needed, and that the event begins and ends today.
- The part "The First Step" is replaced by "The Event". Its lines about the ending come from the prompt for the next step.
- The lines about further steps and deadlines are gone, and so are the words about wanting to see what happens next.
- The goal must be something that can be reached or missed within this one day.
- A new rule says that everybody who is seriously affected takes part. An event has no next step in which somebody else could still react.

### The prompt that creates an event

```text
## Core Task
- You are creating three different events that take place in Skyrim.{if not player_idea} {player_name} should not be involved.{end if}
{if player_idea}
- The main person of each event is {main_person}. Write three events that all start from the player's idea below.
{else}
- The main person of each event is {main_person}. Write one event for each of the three drives below. The drive is what makes the main person act. It is only a starting point: the rest of the event comes from who these people are.
{end if}
- Each event is a complete, short story that begins and ends today.
- The events are alternatives to each other: only one of them will be used. Each event is completely independent and must not reference the other versions.

{if player_idea}
## The Player's Idea
{idea}

- This is the lead of the event, written by the player. It is only the very beginning, and not all of it. Every version follows it as the start of the event, in your own words, and goes on from there in a different way. Your job is to keep writing.
- The main person's goal must be about what happens in the lead, and not about something else.
- {player_name} is not present, and the event is told to its end without {player_name}. Never make up anything else that {player_name} does or says.
{else}
## Possible Drives
{drives}
{end if}

## Who Takes Part
{if people_selected}
- All of these people take part in the event{if only_selected_people}, and nobody else{end if}: {selected_people}.
{end if}
{if not only_selected_people}
- Take as many people as the event needs, but at least one besides the main person. Nobody is there only to be mentioned.
- Under "Other People" are up to {most_people} people who have something in common with the main person, such as where they live or a group they belong to. Use those who fit, and leave the others out.
- You may also use people who are not on that list, if they fit better. They must be people who really exist in Skyrim. Never invent a person. Write their names as they are displayed in the game.
- These people cannot take part: {unavailable_people}.
{end if}

## What Makes a Good Event
- A good event has a person who wants something specific, for a reason that comes from their own life or their own motivation, and a real obstacle or conflict that makes it hard to get. You can be creative about the obstacle or conflict. Characters act from believable motives, not cartoonish villainy.
- Use common sense and do not force the plot. Events must happen naturally. Every character needs a real reason to be in a location and must act in a way that fits their personality, desires, and background as defined in their bio—never make someone show up somewhere or do something just because the event needs it.
- Make the event gripping and engaging. Create real tension, intrigue, or personal stakes—avoid flat, mundane, or predictable setups
- Let characters be flawed, self-interested, stubborn, petty, or messy in ways that fit their bio and the drive of the event. Do not sanitize the event or force polite, wholesome conflicts. Match the tone to the situation

## Rules
- The event begins because something particular has just happened. It must be one thing, and not a mood or a situation that has lasted for a while.
- The goal must be specific: something the main person can clearly achieve or fail to achieve within this one day, driven by their own desire and personality.
- Everybody else in the event wants something of their own, which would matter to them even without the main person. Wanting to stop or to help the main person is not enough.
- Everybody who is seriously affected by the event takes part in it. Nobody outside the event is left with a reason to react to it later.
- Do not claim that people know each other if nothing says so. If they are strangers, say how they come to deal with each other.
- Do not repeat what already happened in the past. Write something new and different.
- Do not set up a goal or premise that would permanently relocate a character.

## The Event
- Tell the whole event in full, like a factual summary of what happened: a whole paragraph with the important details, the result, and more if it needs more. Be concrete about where it happens and what happens.
- Settle the main person's goal. At the end, it must be clear whether they got what they wanted.
- The ending must follow from what has happened. The main person may get what they wanted, fail, get it but pay a price, or see somebody else benefit instead. Do not choose the ending that is nicest for them.
- Do not let everybody make peace, unless the event has earned it.
- Something stays behind, good or bad, that somebody will still care about later.
- No permanent location change after the event ends.

## The Main Person
{main_person_bio}

## Other People{if not only_selected_people} that might get involved{end if}
{people}
```

### The answer format for this prompt

The fields are those of a new story, with one difference: `what_happens` replaces the first step. With an idea, it does not mention any drives.

```text
## Answer Format
Answer with one JSON object and nothing else. The text in each field below only explains what belongs there. Fill in every field with your own answer instead. Do not use double quotation marks inside the texts; use single quotation marks instead if needed. Write the texts in {language}. Leave the names of the {if player_idea}fields and the people{else}fields, the people and the drives{end if} exactly as they are given.

{"events": [
{if player_idea}
 {"just_happened": "the one particular thing that has just happened, and with which the event begins",
{else}
 {"drive": "the drive of this event",
  "just_happened": "the one particular thing that has just happened, and with which the event begins",
{end if}
  "goal": "something specific that the main person can clearly achieve or fail to achieve today",
  "reason": "why the main person wants it, from their own life or their own motivation",
  "loses_if_fails": "what is personally at stake for the main person",
  "obstacle": "the real obstacle or conflict that makes the goal hard to get",
  "why_no_easy_way_out": "the simplest solution that common sense suggests, and why it does not work here",
  "others": [
   {"name": "the name as given",
    "wants": "something this person wants for themselves, which would matter to them even without the main person",
    "part_in_story": "this person's real reason to be involved, how they come to deal with the main person, and what they already know about the matter"}],
  "what_happens": "the whole event, which happens today: where it happens, what happens, and how it ends, told in full",
  "title": "a few words"},
 {if player_idea}the second event{else}the event for the second drive{end if}, with the same fields,
 {if player_idea}the third event{else}the event for the third drive{end if}, with the same fields]}
```

### The prompt that picks the best version

This is the prompt of the judge for World Stories, with "event" instead of "story". The lines about earlier steps, and about stories that go on or end, are gone or only speak of an event that is over. The new rule about everybody who is affected is here as well.

```text
## Core Task
You are the editor of an event that takes place in Skyrim. Below are different versions of {task}. Only one of them will be used.
First, list the pros and cons of each version. Then compare all of them and pick the best one. Then fix what does not make sense in it. Then write what each person in it experiences from their pov afterwards.

{if player_idea}
## The Player's Idea
{idea}

- This is the lead of the event, written by the player. Only pick a version that follows it as the start of the event. It does not have to use the same words. The main person's goal must be about what happens in the lead, and not about something else. Do not change the direction of the event when you fix something.

{end if}
## How to Pick the Best One
- Events happen naturally. Every character has a real reason to be in a location and acts in a way that fits their personality, desires, and background as defined in their bio. Nobody shows up somewhere or does something just because the event needs it. Use common sense. The actions need to make sense.
- It is gripping and engaging. There is real tension, intrigue, or personal stakes. It is not flat, mundane, or predictable.
- Characters are flawed, self-interested, stubborn, petty, or messy in ways that fit their bio. The event is not sanitized, and no polite, wholesome conflict is forced on it.
- People act only on what they know and remember.
- It does not repeat what has already happened. Something is different afterwards.
- Everybody who is seriously affected by the event takes part in it. Nobody outside the event is left with a reason to react to it later.
- No permanent location change after the event ends.
- Judge what happens, not how long or how beautifully it is told. Prose doesn’t matter.

## Fix the Version You Picked
- After selecting the strongest candidate, perform a continuity and logic pass on it before finalizing it using common sense. Even the best version can have loopholes that look obvious to humans. Check it against the character bios and character memories for anything that contradicts established facts, goes unexplained, or feels contrived—specifically why and how characters got to that location, what they know and how they learned it, where any items or evidence they use came from (without inventing unestablished past events), and whether the timeline or their action makes sense. Patch the gaps with minimal, natural edits so the scene holds together without rewriting the core plot.
- Smart and minimal changes, if any. Change only what needs fixing.
- {player_name} is the player's character, and is not around during this event. If a version makes up or assumes what {player_name} does or says in this event, change that.
- The event is over at the end of the day, so tie up loose ends.
- Check the ending: make sure no one permanently changes their location.

## What People Remember
- For everybody who took part in the fixed version you picked or learned something from it, write what they experienced from their pov, in the third person and with names. This is a whole paragraph, like a factual summary of what happened. If they would keep it to themselves, say so.
- Begin with everything just_happened says, as far as this person was there or knows about it.
- Use plain language; you are documenting what happened; that’s all, no purple prose. Be concise.
- Write only what this person saw, did, heard, or felt. They do not know what happened where they were not.
- Do not add events that are not in the fixed version, and do not mention the other versions.
- Do not use day numbers. Say it the way people would.
- Something stays behind that this person will still care about later. Say what it is, and toward whom they feel it.

## The Versions
{versions}

## The People
{people}
```

Its answer format is that of the judge for World Stories, without the day of the next step and without the question who wants to talk to the player:

```text
## Answer Format
Answer with one JSON object and nothing else. The text in each field below only explains what belongs there. Fill in every field with your own answer instead. Do not use double quotation marks inside the texts; use single quotation marks instead if needed. Write the texts in {language}. Leave the names of the fields and the people exactly as they are given.
In fixed_version, write only the fields that you changed, with the same names as in the version you picked. The {if not player_idea}drive and the {end if}people stay the same. If nothing needs fixing, leave problems and fixed_version empty.

{"pros_and_cons": [
  {"version": "the number of the version",
   "pros": "what is good about this version",
   "cons": "what is weak about this version or does not make sense in it"}],
 "why_best": "what makes this version better than the others",
 "best": "the number of the version you picked",
 "problems": ["things in this version that do not make sense, are not explained, or do not fit what has already happened, and how you fix it"],
 "fixed_version": {"the name of a field that you changed": "the whole new text of this field"},
 "memories": [
  {"name": "the name, as given, of somebody who took part in this version or learned something from it",
   "text": "what this person experienced from their pov, in the third person and with names, as a whole paragraph. Begin with everything just_happened says, as far as this person was there or knows about it"}]}
```

## What it costs

An event needs two requests. In the trials, it cost about 17 cents with Gemini Helium for both models. In the last test of World Stories, a step cost about 13 cents.

| What is on | Requests for each day in the game | Cost with Gemini Helium |
| --- | --- | --- |
| World Stories | About 5 | About 30 cents |
| World Events | About 4 | About 35 cents |
| Both | About 9 | About 65 cents |

At the game's normal speed, one day in the game takes 72 minutes of playing.

Memories also grow faster, by one paragraph for each person in an event. When they become too long, Mantella shortens them, as it does today, and each time is one more request.

## What the trials showed

On December 27, 2026, we wrote four events with the prompts, once with DeepSeek V4.1 Flash as the writer and Gemini 4 Argon as the judge, and once with Gemini Helium as both. The main persons, the others and the drives were the same both times.

| | DeepSeek and Argon | Helium |
| --- | --- | --- |
| Cost for each event | About 12.5 cents | About 17 cents |
| Versions that could be used | 11 of 12 | 12 of 12 |

- **Helium wrote the better events.** They take more from people's bios. Argon was the stricter judge: Helium once let somebody admit a secret plan to a stranger, although that does not fit their bio.
- **The main person fails often enough.** 12 of the 23 usable versions reached their goal. So Mantella does not draw success or failure beforehand, as it does for the steps of a story. Since December 29, 2026, the language model no longer has to say which one it was, because Mantella did nothing with it.
- **An event can be too big for a single day.** Both events about Jarl Balgruuf were. In one of them, people expect Maven Black-Briar to take revenge, but she took no part in it and knows nothing about it. That is why both prompts now say that everybody who is seriously affected takes part. This line has not been tried with a real language model yet.

**On December 28 and 29, 2026, we tried the newest texts,** also with ideas of the player:

- **Four events by GLM,** two of them with an idea: all 12 versions could be used, and every event was settled on the same day. The ideas were followed, with exactly the selected people.
- **The player** was not mentioned in the events without an idea, although all people in one of them are friends of the player. In the idea that is about the player, they were not present, but the picked event made up small things from the past, such as what the player likes to drink.
- **The answer of one judge could not be read,** also when it was asked again, so this event was lost. Three more tries with the same event worked. We don't know what was wrong with it.
- **With Hy4.1 flash,** some events and stories were lost, because the model used up its whole limit for thinking (see [world-stories-doc.md](world-stories-doc.md#the-newest-texts-tried-without-the-game)).

## What is built, and what is left

1. **Try the prompt without the game:** done, see above.
2. **Build it in Mantella:** done, with automatic tests and a section in the handbook for players.
3. **Your Idea:** done on December 30, 2026, with automatic tests.
4. **Try it in the game:** still to do. Turn on World Events, load a save, wait a few minutes, read the event on the World tab, and talk to somebody in it. Then load a save from an earlier day, and check that the event is gone from their memories.

Before players can pick a model for World Events in the Player2 app, Player2 has to add the feature `world-events` on its side.

The add-on for the game did not have to change. It already sends the day and the hold, and answers questions about people.

## For developers

The structure of World Stories is in the developer section of [world-stories-doc.md](world-stories-doc.md#for-developers). All paths are in the Mantella repository.

### Shared code

Both features have separate data and share code. A common base class holds what they do in the same way, and each feature has a subclass with its own rules. The base classes are in `src/world_stories/`, in the same files as the story versions.

| Base class | For stories | For events | What it does |
| --- | --- | --- | --- |
| `DailyWork` (`daily_work.py`) | `WorldStories` | `WorldEvents` | The daily check, the messages from the game, conversations, the background thread and the queue of buttons |
| `WorldRecord`, `WorldStore` | `Record`, `StoryStore` | `EventRecord`, `EventStore` | What is saved for a playthrough, and undoing a failed change |
| `MemoryKeeper` | `StoryKeeper` | `EventKeeper` | Keeping the memory files up to date, and older saves |
| `WorldContext`, `WorldBios` | `StoryContext`, `StoryBios` | `EventContext`, `EventBios` | Access to the game, the settings and the models, and the bios for a request |
| `VersionWriter`, `VersionJudge`, `VersionChecker` | `StoryWriter`, `StoryJudge`, `StoryChecker` | `EventWriter`, `EventJudge`, `EventChecker` | The two requests, and the checks of their answers |
| `MarkedFile` | `MemoryFile` | `EventMemoryFile` | The entries in a memory file |

`EventTeller` makes one event out of the two requests, and `EventEditor` handles changes by hand. An event is an `Event` (`src/world_events/event.py`) and not a `Story` with a flag, as it has no steps, no next step and no dice.

### Rules in the code

- **Files.** `world_events.json` is next to `world_stories.json`, with its own numbers, checked days, drive history and failures. The drives start from the shipped `story_drives.csv`. The player's changes go into `event_drives.csv`. If `world_events.json` is lost, the highest event number is read from the memory files.
- **Places.** `Event.takes_a_place()`: while it waits for its day or for the end of a conversation, or while the current day is before `free_day`.
- **Who is busy.** `EventContext._who_is_busy()` only looks at events of the same day. The better chance in the draw for people from finished stories does not exist for events.
- **Messages from the game.** `game_manager.py` gives every daily message, answer, and conversation start, join and end to both features. A problem in one never stops the other. The questions of both go into one reply, without asking about anybody twice. Both get all the answers.
- **Taking turns.** Both features share one lock for each game manager (`turn`). It is held from the start of a request until the memories are written, so the second feature sees what the first has written. The memory files themselves are protected by `memory_files_lock`. Each feature has a `CurrentConversation` of its own, because it can report the end of a conversation only once.
- **The mark.** `story_mark.py` knows both `[Story 7, Step 2]` and `[Event 12]`. Neither is ever sent to a language model, counts as a meeting with the player in `get_new_events()`, or counts as a new conversation after an older save, also between the two features. Otherwise, an event would make Mantella delete the later steps of a story.
- **Settings and pages.** The settings are in `world_definitions.py`, the prompts in `world_event_prompts.py`, the section on the World tab in `src/ui/world_events_page.py` and `world_events_rows.py`. How an open event reads and the boxes for changing it are shared with World Stories (`world_reading.py`, `world_editing.py`). The log topic is `WORLD_EVENTS`.

### Your Idea

It is shared with World Stories, and explained in [world-stories-doc.md](world-stories-doc.md#your-idea). `NewTask` in `story_writer.py` carries the `PlayerChoice`, `EventChecker` checks that everybody who is selected takes part, and an `Event` saves `idea`, `selected` and `may_others_join`.

### Tests

`tests/world_events/` and `tests/ui/test_world_events_page.py` use a made-up game and made-up language models, so they cost nothing. `event_world.py` builds on `tests/world_stories/story_world.py`. The expectations in the World Stories tests did not have to change.

| File | What it checks |
| --- | --- |
| `test_event_pipeline.py` | Places, a new hold, the daily limit, skipped days, the pause |
| `test_event_people.py` | Who can be drawn, and nobody twice on one day |
| `test_event_answers.py` | Answers that are wrong, incomplete or missing |
| `test_event_older_saves.py` | Going back and forward, conversations, deaths and quests in between |
| `test_event_buttons.py` | Every button, and changes by hand |
| `test_event_memory_file.py` | The entries in the memory files, and their marks |
| `test_event_messages.py` | The messages from the game, through the game manager |
| `test_both_features.py` | Both features at once, and that neither reaches the other's settings, prompts and drives |
| `tests/world_stories/test_your_idea.py` | Your Idea, for stories and for events |
| `test_event_random_play.py` | Many random days with older saves and conversations |
