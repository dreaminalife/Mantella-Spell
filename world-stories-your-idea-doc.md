# Your Idea: Starting a Story or an Event of Your Own

December 28, 2026 · @Yuji

**Where it stands:** this is a plan, and nothing in it is built or tested yet. It builds on World Stories ([world-stories-doc.md](world-stories-doc.md)) and World Events ([world-events-doc.md](world-events-doc.md)). It does not depend on the plan for the player in the stories ([world-stories-player-doc.md](world-stories-player-doc.md)).

## What it does

The player writes down how a new story or event begins, and the AI writes the rest. What the player writes is only the **lead**: the very beginning, and not the whole story. It can be about the player or about anything else.

**Why:** the world goes on by itself, and most of it has nothing to do with the player. That is how it should stay. But from time to time, the player wants something special to happen, such as a story about themselves, and wants to see how it develops. Instead of changing the prompts so that every story is a little more about the player, they can start such a story themselves.

**What stays as it is:** everything that begins by itself. The idea is only for something new. It cannot be used in the middle of a story.

## Where to find it

On the World tab, next to **Start a Story** and next to **Start an Event**, there are four fields:

| Field | What it does | An example |
| --- | --- | --- |
| **Main Person** | Who the story or event is about. The player selects them from a list of all NPCs, the same one as in the Bio Editor, and can type to search in it. | Ysolda |
| **Other People** | Everybody else who takes part, selected from the same list. Several people can be selected. | Carlotta Valentia, Lydia |
| **Your Idea** | How the story or event begins | "All three are secretly in love with me, and find out about each other." |
| **Tag** (optional) | Lets the AI also use other people who have this tag | Whiterun |

**An idea needs a main person.** Without an idea, all fields can stay empty, and the buttons do what they do today.

**Who takes part in a story or event with an idea:**

| What is selected | Who takes part |
| --- | --- |
| A main person and other people | Exactly these people |
| A main person, other people and a tag | All of these people. The AI can also add people with this tag. |
| Only a main person and a tag | The main person, and people with this tag |
| Only a main person | The main person, and anybody who fits, like today. A story needs at least two people. |
| No main person | Nothing is written. A message asks the player to select one. |

**Without an idea,** the selected people and the tag count in the same way, and the drives are random like today.

## How it works

**The lead**

- **The AI's job is to keep writing.** It decides what the main person wants, what stands in their way, and what happens next.
- **The lead can be short or detailed.** Whatever it leaves open is up to the AI.
- **It can be a situation or something that happens.** If it is only a situation, such as three women who are in love, the AI invents what sets it off.
- **There are still three versions.** Each one follows the lead as its start, but not word for word, and goes on from there in a different way. The judge picks the best one.
- **The lead takes the place of the drives,** because random drives could lead away from it.

**The people**

- **Everybody who is selected takes part in the first step** of the story, or in the event. The AI gets their bios and memories.
- **Mantella does not look for names in the idea.** Whoever should take part has to be selected.
- **This only counts for the beginning.** In later steps of a story, new people can join, like in every other story.
- **"I" and "me" are the player's character.** What the lead says about them counts. The AI does not make up anything else that they do or say.

**Afterwards**

- **A story** develops by itself over the next days, like every other story. The player can still change its course by talking to the people in it.
- **An event** is told to its end, and is over on the same day.
- **The World tab shows the lead** with the story or event. Writing the first step or the event again uses the same people, lead and tag again.

## Two examples

Both were written by hand.

**A story**

1. The player selects Ysolda as the main person, and Carlotta Valentia and Lydia as the other people. They write: "All three are secretly in love with me, and find out about each other." Then they press Start a Story.
2. After about a minute, the story is there. In its first step, Ysolda sees Carlotta buying a present and guesses for whom it is. Lydia, who is with Carlotta, says a little too much.
3. The next steps come by themselves on the following days. They depend on what the three do, and on what the player says to them in conversations.

**An event**

1. The player selects Belethor as the main person, writes: "Belethor tries to sell a broken lute," chooses the tag Whiterun, and presses Start an Event.
2. The AI decides who buys the lute, and what comes of it, among people from Whiterun.
3. The event is over on the same day, and everybody who took part remembers it.

## Corner cases

| What happens | What Mantella does |
| --- | --- |
| Somebody who is selected is dead, a child, or already in another story | Nothing is written. A message says who it is and why, and the fields stay as they are. |
| The idea names somebody who is not selected | The AI can mention them, but they do not take part in the first step. |
| Somebody who is selected does not have the tag | They take part anyway. The tag only counts for the people whom the AI can add. |
| The same person is selected as the main person and among the others | They count once, as the main person. |
| So many people are selected that the request is too long for the model | Nothing is written. A message says so, like today. |
| A version leaves out somebody who is selected | It is not used. If this is true for all three, the AI is asked once more, like after other mistakes. |
| The lead says what the player does, such as "I kiss Ysolda" | It is allowed, because it comes from the player. |
| The answer of the AI fails | The fields stay as they are, so the player can try again. |

## The texts for the prompts

**The idea is part of the normal prompts on the Prompts tab,** so players can read and change it there. It stands between conditions, like the situations in other prompts. Without an idea and without other people selected, the AI gets the same prompt as today.

There are three new conditions, and two new variables:

| Condition | True when |
| --- | --- |
| `player_idea` | The player wrote an idea |
| `people_selected` | The player selected other people besides the main person |
| `only_selected_people` | The player selected other people and no tag, so nobody else can take part |

| Variable | What it is |
| --- | --- |
| `{idea}` | What the player wrote |
| `{selected_people}` | The names of the main person and the other people whom the player selected |

**Only the requests that create the story or event get the lead:** the one to the writer, and the one to the judge who picks from the three versions. The writer and the judge of all later steps work like today and do not get it. They only know it as part of what the story is about and what has happened so far.

**The New Story Prompt.** This is its beginning, up to the end of "Who Takes Part". The words are the ones from the plan for the player in the stories. If Your Idea is built before that plan, the words of today's prompt stay, and only the conditions are added.

```text
## Core Task
- You are creating three different stories that take place in Skyrim.
{if player_idea}
- The main person of each story is {main_person}. Write three stories that all start from the player's idea below.
{else}
- The main person of each story is {main_person}. Write one story for each of the three drives below. The drive is what makes the main person act. It is only a starting point: the rest of the story comes from who these people are.
{end if}
- The stories are alternatives to each other: only one of them will be used, and none of them knows about the others.

{if player_idea}
## The Player's Idea
{idea}

- This is the lead of the story, written by the player. It is only the very beginning, and not all of it. Every version follows it as the start of the story, in your own words, and goes on from there in a different way. Your job is to keep writing.
- The main person's goal must be about what happens in the lead, and not about something else.
- "I", "me" and "my" in it mean {player_name}, the player's character. Apart from what the lead says, {player_name} is not present, and the first step is told to its end without {player_name}. Never make up anything else that {player_name} does or says.
{else}
## Possible Drives
{drives}
{end if}

## Who Takes Part
{if people_selected}
- All of these people take part in the first step{if only_selected_people}, and nobody else{end if}: {selected_people}.
{end if}
{if not only_selected_people}
- Take as many people as the story needs, but at least one besides the main person. Nobody is there only to be mentioned.
- Under "Other People" are up to {most_people} people who have something in common with the main person, such as where they live or a group they belong to. Use those who fit, and leave the others out.
- You may also use people who are not on that list, if they fit better. They must be people who really exist in Skyrim or are mentioned below. Never invent a person. Write their full names.
- These people cannot take part: {unavailable_people}.
{end if}
{if not player_idea}
- {player_name} is the player's character. Only involve {player_name} if somebody in the story already has a clear reason in what they know or remember; otherwise, leave {player_name} out. {player_name} is never present during the first step. During this step, somebody may mention {player_name} or set up involving {player_name} after the first step, but the first step must still play out to its full end without {player_name}. Never invent or assume what {player_name} says or does.
{end if}
- {player_name} knows nothing about what happens in this step. If they need to know or someone wants them to know, someone has to go and tell {player_name} afterwards.
```

Everything after it stays as it is, except for the last heading. If nobody else can take part, it is only "Other People", because the list then only has the people whom the player selected:

```text
## Other People{if not only_selected_people} that might get involved{end if}
{people}
```

**The New Event Prompt** gets the same conditions in the same places. It says "event" instead of "story", and "the event" instead of "the first step". The last line, about what the player knows, is only in the prompt for stories.

**The two Judge Prompts** get this part after "Core Task", so that the judge does not change the direction by accident. In the one for events, it says "event" instead of "story". The judge of a later step has the same prompt, but there, `player_idea` is never true.

```text
{if player_idea}
## The Player's Idea
{idea}

- This is the lead of the story, written by the player. "I", "me" and "my" in it mean {player_name}. Only pick a version that follows it as the start of the story. It does not have to use the same words. The main person's goal must be about what happens in the lead, and not about something else. Do not change the direction of the story when you fix something.
{end if}
```

**The answer format** stays hidden, like today. With an idea, it does not ask for a drive.

## What we have to test

- Do all three versions really follow the lead as their start, without copying it word for word, and does the judge respect it?
- Do they go on from there with something new, or do they only tell the lead again in more words?
- Is everybody who is selected really there in the first step, also if there are four or five of them?
- Does the story keep going in this direction for a while, or does it lose the lead at once?
- Does it also work with very short leads, with a tag, and with a lead that has nothing to do with the player?

## How it fits with the player in the stories

It can be built before that plan. But only with it can people from such a story also come to the player, or wait for them. Until then, the player goes to the people themselves.

## For developers

- **From the button to the request.** `start_story()` and `start_event()` already take a tag. They also take a person, for Start a Story About This NPC, but so far only one of the two counts. Now both can be given, and also a list of other people and an idea. All of it goes through `_start()` and `__draw_beginning()` in `src/world_stories/daily_work.py` into `Beginning` and `CreationTask`. World Events uses the same base classes.
- **The two lists.** Two `gr.Dropdown`, the second one with `multiselect=True`. The labels come from `_build_labels_and_map()` in `src/ui/start_ui.py`, which the Bio Editor uses, so two people with the same name can be told apart.
- **The selected people.** Each one is checked with `problem_with()` like in Start a Story About This NPC. They are always kept in the request, also when `_fit()` leaves people out. If nobody else can take part, `others` contains only them.
- **Checking the versions.** `check_story()` rejects a version in which somebody who is selected is not in `others`, or not in the text of the first step. If nobody else can take part, it also rejects a version with other people in `others`.
- **The prompts.** The parts are written into the built-in prompts in `world_story_prompts.py` and `world_event_prompts.py`. In `PromptDefinitions`, the four prompt types get their conditions in `PROMPT_CONDITIONS`, with `CONDITION_EXPLANATIONS` and `PREVIEW_SITUATIONS`, so the preview can show them with and without an idea. The next step prompt gets none. The allowed variables get `idea` and `selected_people` for the writer, and `idea` and `player_name` for the judge.
- **Filling them.** `StoryRequest.build()` passes an empty set of conditions so far, and has to take the true ones instead. `{idea}` goes into `texts` and not into `values`, so braces in what the player wrote are left alone.
- **Without drives,** the field `drive` has to leave the answer format and the checks, and a saved story needs a drive that says it came from an idea. `StoryWriter` also uses the drive to see that no two stories are the same one, so this check is left out.
- **Saving.** The idea is saved with the story or event, so `write_step_again()` can use it for step 1, and `write_event_again()` for an event.

**Tests,** with a made-up language model: all combinations of main person, other people, idea and tag; two people with the same name; somebody who is selected and does not have the tag, is dead, a child or busy; the main person also among the others; a version without somebody who is selected, and one with somebody else; the first step written again; an event, also written again; the prompts without an idea, which must be the same as before; a failed answer, after which the fields stay as they are.
