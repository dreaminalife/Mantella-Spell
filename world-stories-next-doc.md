# World Stories: What Is Not Built Yet

December 29, 2026 · @Yuji

**This document has everything that we have planned and not built.** The other documents describe what Mantella really does: [world-stories-doc.md](world-stories-doc.md), [world-stories-player-doc.md](world-stories-player-doc.md) and [world-events-doc.md](world-events-doc.md).

- **Everything new goes in here first,** also changes to something that is already built.
- **Once something is built,** it moves to the document of its feature, and disappears from here.

| | What | Where it stands |
| --- | --- | --- |
| 1 | The judge decides when the next step happens | Decided. The prompts are tested. |
| 2 | Meetings on an agreed day and hour | Decided. The prompt is tested. |
| 3 | Family names that the AI adds | Decided. |
| 4 | Your Idea: starting a story or an event of your own | Decided. The prompts are tested, those for events only a little. |
| 5 | Stricter wording for who comes to the player or waits for them | Decided and tested. Only the wording changes. |
| 6 | A message when something happens in a story | Wanted. One question is still open. |
| 7 | Suggestions | Not decided yet. |
| 8 | Ideas for much later | Not planned in detail. |
| 9 | Small known problems | Left as they are for now. |

## 1. The judge decides when the next step happens

Today, Mantella draws the day at random, and the AI doesn't know it. So nobody in a story can say "Let's meet tomorrow" and be sure that it happens tomorrow. From now on:

1. **The writer knows the shortest and the longest time,** 1 and 5 days at the start. Its versions can say "tomorrow" or "in three days", but not "next month".
2. **The judge picks a version and decides on the day.** If the version says "in three days", the next step happens three days later. If it says nothing about time, the judge chooses what fits the story.

This needs no additional request. The step can still happen later than that, for example while people wait for the player, or if the player sleeps or travels past the day. The request for the next step says how many days have really gone by.

**The setting Longest Time Between Steps** goes from 2 to 5 days at the start. Whoever already has a saved value keeps it. After the player has talked to somebody who waited for them, Mantella still draws the day at random, because the judge knows nothing about this talk.

## 2. Meetings on an agreed day and hour

Today, whoever waits for the player because of a story waits from the day on which the next step is due, for three days. If they agreed on a later day without MeetAt, they would wait too early, and maybe a second time.

How long somebody waits depends on what they agreed on, and not on whether the AI used MeetAt:

| What they agreed on | How long they wait |
| --- | --- |
| A day and an hour, such as "tomorrow at eight in the evening" | 3 hours from then |
| Only a day, such as "the day after tomorrow" | That whole day, until midnight |
| No day, such as "I want to be there when you face Idolaf" | 1 day, or what the player chose in Days a Story Waits for You |

With MeetAt, the game knows the time, and the story does not go on before the meeting. Without MeetAt, the agreement is only in what people remember. So the answer to the question before a step also says on which day and at which hour they meet. For example, the next step is due on Day 52:

| They agreed on | What Mantella does |
| --- | --- |
| No day | They wait now. |
| Day 52 | They wait today, from the agreed hour if there is one. |
| A time that is over, but they have not met | They wait now, as if they had not agreed on a day, because nobody was sent to the place at that time. |
| Day 54 | Nobody waits yet, and no step is written. The next step moves to Day 54. On that day, Mantella asks again, and they wait then. |
| Day 80 | The next step is written now, and Mantella asks again before the one after it. Otherwise, one agreement could stop the story for a month. |

- **They only wait once,** at the time they agreed on. With an hour, the message and the line in the journal say it, as with MeetAt.
- **If they call it off or choose a later day in the meantime,** the AI sees it when Mantella asks again. If they choose an earlier day, Mantella only notices it on the old one.
- **The limit is the setting Longest Time Between Steps,** 5 days at the start. It counts from the day on which the step was due at first, so a story cannot be put off again and again.
- **After the last step,** it works in the same way, but without a limit, because there is no story to hold up.
- **It costs one more small request,** and only if the day is still to come.

**What else changes with it:**

- **Days a Story Waits for You** goes from 3 days to 1 day at the start. A day ends at midnight. Whoever already has a saved value keeps it.
- **MeetAt no longer needs an hour.** Today, if the player only says "tomorrow", the AI has to ask for the hour, makes one up, or leaves it out, and then there is no meeting. In the future, the person is there the whole day.
- **Whoever waited in vain remembers it after every step.** Their memories get the line "Jon Battle-Born waited for Ado at the Bannered Mare, but Ado did not show up." Today, Mantella only saves this after the last step. After every other step, the old promise is still in their memories, and in our tests, the AI often let them wait for the same meeting again.

## 3. Family names that the AI adds

Some people have only one name in Mantella's list, such as Tiffany. If her bio says that she belongs to the Battle-Borns, the AI sometimes calls her "Tiffany Battle-Born". Today, Mantella doesn't know who that is and refuses the answer. If that happens too often, the step or the whole story is lost.

From now on, Mantella understands whom the AI means:

| The AI writes | In the list | What Mantella does |
| --- | --- | --- |
| Tiffany Battle-Born | Tiffany | Takes Tiffany. |
| Tiffany Battle-Born | Tiffany, and also a Tiffany Battle-Born | Takes Tiffany Battle-Born. The exact name always comes first. |
| Tiffany Battle-Born | Tiffany Gray-Mane | Doesn't take her. She has another family name, so somebody else could be meant. |
| Tiffany Battle-Born | Two people called Tiffany | Takes neither of them, because it is not clear who is meant. |

This only works for people whose bios the AI was given in the same request. It is the same for World Events.

**The same goes for the corrections of the judge.** Today, Mantella only accepts the exact names there, so even "Olfina" instead of "Olfina Gray-Mane" makes it refuse the answer.

## 4. Your Idea: starting a story or an event of your own

### What it does

The player writes down how a new story or event begins, and the AI writes the rest. What the player writes is only the **lead**: the very beginning, and not the whole story. It can be about the player or about anything else.

**Why:** the world goes on by itself, and most of it has nothing to do with the player. That is how it should stay. But from time to time, the player wants something special to happen, such as a story about themselves, and wants to see how it develops. Instead of changing the prompts so that every story is a little more about the player, they can start such a story themselves.

**What stays as it is:** everything that begins by itself. The idea is only for something new. It cannot be used in the middle of a story.

### Where to find it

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

### How it works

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

### Two examples

Both were written by hand.

**A story**

1. The player selects Ysolda as the main person, and Carlotta Valentia and Lydia as the other people. They write: "All three are secretly in love with me, and find out about each other." Then they press Start a Story.
2. After about a minute, the story is there. In its first step, Ysolda sees Carlotta buying a present and guesses for whom it is. Lydia, who is with Carlotta, says a little too much.
3. The next steps come by themselves on the following days. They depend on what the three do, and on what the player says to them in conversations.

**An event**

1. The player selects Belethor as the main person, writes: "Belethor tries to sell a broken lute," chooses the tag Whiterun, and presses Start an Event.
2. The AI decides who buys the lute, and what comes of it, among people from Whiterun.
3. The event is over on the same day, and everybody who took part remembers it.

### Corner cases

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

### The conditions in the prompts

**The idea is part of the normal prompts on the Prompts tab,** so players can read and change it there. It stands between conditions, like the situations in other prompts. Without an idea and without other people selected, the AI gets the prompt as if these parts were not there.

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

**Only the requests that create the story or event get the lead:** the one to the writer, and the one to the judge who picks from the three versions. The writer and the judge of all later steps work like today and do not get it. They only know it as part of what the story is about and what has happened so far. That is why the Next Step Prompt has no conditions.

**The whole New Story Prompt and the whole Judge Prompt, with these conditions,** are below in "The prompts". In the Judge Prompt, the part about the idea comes after "Core Task", so that the judge does not change the direction by accident. The judge of a later step has the same prompt, but there, `player_idea` is never true.

**The two prompts of World Events** get the same conditions in the same places, and are also written out below. Today, the New Event Prompt says that the player should not be involved. With an idea, this sentence is left out, because the idea can be about the player.

**The answer formats** stay hidden, like today. With an idea, the writer is not asked for a drive, and the judge only reads "The people stay the same" instead of "The drive and the people stay the same".

### What we have to test

- Does the story keep going in the direction of the lead, or does it lose it after a few steps? In the last test, all four stories stayed on it, one of them more weakly.
- Is a lead such as "Somebody is lying to me" understood? In two tests, none of the twelve versions was about the player. The idea does not say what the main person has to do with it.
- Do the newest texts also work for the last step of a story? The newest test only had steps in the middle.
- Does the line about the goal of the main person also help events? It was added later, and for events, we only tried it with "Somebody is lying to me".

## 5. Stricter wording for who comes to the player or waits for them

Two texts change a little, so that people only come or wait if they really have a reason:

- **The name of somebody who wants to talk to the player,** in the answer of the judge, begins with "empty by default" instead of "usually empty".
- **Who waits:** the player has to be present "for the next step of the story", instead of "for what is still to come in this story". After the last step, it is "for what comes right after the story", such as a party that the story has prepared. The whole prompt has a new text, which is below in "The prompts". It worked in the newest test.

## 6. A message when something happens in a story

Today, the game only shows a message when somebody wants to talk to the player or waits for them. The player doesn't notice any other story, unless they look at the World tab or happen to talk to the right person. With this message, they know whom to look for, and can decide to get involved.

**The message,** in the upper left corner of the screen:

- "Something has happened between Idolaf Battle-Born and Brenuin in Whiterun Hold."

It only says who and where. What has happened, the player finds out by talking to these people. They remember it, but may want to keep it to themselves.

| | How it works |
| --- | --- |
| **When** | When a new story begins, and after every later step (see the question below). It appears as soon as the step is written, usually within a minute or two after the day has begun. |
| **How often** | Three times, ten seconds apart, and then no more. It is only news, and nobody waits for the player. |
| **Who is named** | Everybody who took part, the main person first. With more than three names, it says "Idolaf Battle-Born, Brenuin and 2 others". If it was only one person, it says "Something has happened to Idolaf Battle-Born in Whiterun Hold." |
| **Several stories on the same day** | Each one gets its own message, and they take turns. |
| **After the last step** | No message, because the story is over and the player can no longer change it. If somebody waits for the player after it, that has its own message. |
| **During a conversation or a fight** | It waits until that is over, like the other messages. |
| **After loading a save** | It does not come back if the player has already seen it. With an older save, it is shown again once the day of the step comes again. |

**What the player can do then** already works today: these people remember the conversation, and the next step follows from it. This needs Enable Conversation Summaries. The message is shown without it too, because the people can still talk about what has happened, but then the story goes on as if the player had never talked to them.

**To turn it off,** there is a switch of its own in Mantella's menu in the game, **Show New Story Messages**, on at the start. It is next to Show Story Messages. Some players want to know who is waiting for them, but want to find the stories by themselves.

**World Events get no message.** An event is over on the same day, so there is nothing left to get involved in.

**Still to decide: only when a story begins, or after every later step too?**

- **After every step** (suggested): the player can also join a story that has been going on for a while, and sees that something is still happening. With three stories, that is about one to three messages for each day in the game.
- **Only at the beginning:** fewer messages, but whoever misses the first one never hears of the story again.

## 7. Suggestions, not decided yet

- **A hint below the field Your Idea:** "Say what the main person has to do with it." For example, "Rolf finds out that somebody is lying to me" instead of "Somebody is lying to me". This has not been tried.
- **Meetings with MeetAt that are far away.** MeetAt has no limit, so a meeting in a month stops the story for a month. Without MeetAt, the story goes on in this case (see part 2). Should it also go on with MeetAt?
- **Tell the AI about a meeting that was already agreed on.** When a conversation begins, the person knows about their meeting made with MeetAt, so that the AI uses MeetAt again if they choose another time. If the new time cannot be used, the AI is told that the old meeting still stands. Today, it only hears "No meeting was agreed on".
- **Adults whom Mantella takes for children.** The check for people under eighteen left out 10 of the 372 characters in one player's own list, although they are adults. It should look more closely.
- **Success or failure for the last possible step.** Today, only the steps before it are drawn.
- **Friends who only want to tell news.** Should friends of the player come only when they need something, or also just to talk about what has happened?

## 8. Ideas for much later

- **Small plans for ordinary people.** Ysolda tries to get a better price from a Khajiit caravan this week. Such plans make the world feel fuller, but they are also where meaningless events come from. They can be added later as stories with only one or two steps.
- **Stories that meet.** Two running stories share a person, and what happens in one changes the other.
- **Update the memories after a change by hand.** With one button, the judge would write the memories of everybody in a step again, after the player has changed its text. This needs a short prompt of its own.
- **Rumors.** People who are not part of a story hear a version of it that is incomplete or wrong.
- **Visible traces in the game**, such as a letter that the player can find.
- **People who really move in every step**, and not only in scenes with the player.
- **Stories about the player.** For example, Nazeem feels insulted by something the player said, and sets out to ruin the player's reputation in Whiterun. This could be the most exciting kind of story, because it is personal. But the language model might claim that the player did something that never happened, and not every player wants to be schemed against. Today, no story that begins by itself is about the player, and with Your Idea, only the player can start one. Later, this could be a setting of its own that is off at first, with stories that build only on conversations that really took place.

### How can children be in stories?

Children should be able to have their own stories. This needs a strict way to make sure that they are never part of anything sexual or romantic. @Yuji decides how this works. Until then, children and teenagers are not in any story.

## 9. Small known problems, left as they are

These are rare and do little harm:

- **A visit in which the person had no time.** If they were stuck in a fight or in a scene of a quest during the whole visit, the story can still say that the player did not show up.
- **Staying in the same building for days.** It can then count as the place of a new meeting.
- **A forgotten memory.** If a memory file is locked by another program at the very moment when a step or an event is written again, that person can lose the new memory.
- **A search that is not needed.** Mantella looks through all memory files once, even if World Stories and World Events were never turned on.

**Two small changes to World Events were suggested and not made:** 32,000 instead of 35,000 tokens for its models, the same as for World Stories, and a sentence in the handbook that an event which is written again happens today.

**Not in our hands:** Player2 has to add the feature `world-events` on its side, before players can pick a model for World Events in the Player2 app.

## The prompts

These are the whole prompts, with the changes of all parts above. There is only one text of each prompt. What Mantella uses today is in [world-stories-player-doc.md](world-stories-player-doc.md#the-new-texts-for-the-prompts), and for events in [world-events-doc.md](world-events-doc.md#the-prompts).

| Prompt | What is different from today |
| --- | --- |
| New Story Prompt | The line about the days in "The First Step", and the conditions for Your Idea. Some lines are also clearer: the versions are "openings of stories" and independent of each other, the first step is told like "a factual summary of what happened", and nobody's goal may be about moving away for good. |
| Next Step Prompt | One new line about the days in "This Step". Some lines are also clearer: everybody in the scene actively does something, the step is told like "a factual summary of what happened", and the rule about moving away for good is now in the part about the ending. |
| Judge Prompt | One new line about the days in "Fix the Version You Picked", and the part about the player's idea. Some lines are also clearer or in a different order. |
| Answer format of the judge | The new field `days_until_next_step`, and "empty by default" |
| Who Waits for You Prompt | A new text, with a list of who counts and which agreements don't. It includes the current day, and meetings on other days. |
| Answer format of Who Waits for You | The new fields `meeting_day` and `meeting_hour`, and new texts for the name and the reason |
| World Events: New Event Prompt | The conditions for Your Idea |
| World Events: Judge Prompt | The part about the player's idea |

Each prompt is followed by its answer format. Those that are not in this table only change in two ways: all of them now say "use single quotation marks instead if needed", because they share this line, and they do not ask for a drive if there is an idea (see part 4).

**New Story Prompt**

<details>
<summary>New story: the prompt</summary>

```text
## Core Task
- You are creating three different openings of stories that take place in Skyrim.
{if player_idea}
- The main person of each story is {main_person}. Write three stories that all start from the player's idea below.
{else}
- The main person of each story is {main_person}. Write one story for each of the three drives below. The drive is what makes the main person act. It is only a starting point: the rest of the story comes from who these people are.
{end if}
- The stories are alternatives to each other: only one of them will be used. Each story is completely independent and must not reference the other versions.

{if player_idea}
## The Player's Idea
{idea}

- This is the lead of the story, written by the player. It is only the very beginning, and not all of it. Every version follows it as the start of the story, in your own words, and goes on from there in a different way. Your job is to keep writing.
- The main person's goal must be about what happens in the lead, and not about something else.
- {player_name} is not present, and the first step is told to its end without {player_name}. Never make up anything else that {player_name} does or says.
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

## What Makes a Good Story
- A good story has a person who wants something specific, for a reason that comes from their own life or their own motivation, and a real obstacle or conflict that makes it hard to get. You can be creative about the obstacle or conflict. Characters act from believable motives, not cartoonish villainy.
- Use common sense and do not force the plot. Events must happen naturally. Every character needs a real reason to be in a location and must act in a way that fits their personality, desires, and background as defined in their bio—never make someone show up somewhere or do something just because the story needs it.
- Make the story gripping and engaging. Create real tension, intrigue, or personal stakes from the start so the reader actually wants to see what happens next—avoid flat, mundane, or predictable setups
- Let characters be flawed, self-interested, stubborn, petty, or messy in ways that fit their bio and the drive of the story. Do not sanitize the story or force polite, wholesome conflicts. Match the tone to the situation

## Rules
- The story begins because something particular has just happened. It must be one event, and not a mood or a situation that has lasted for a while.
- The goal must be specific: something the main person can clearly achieve or fail to achieve, driven by their own desire and personality.
- Everybody else in the story wants something of their own, which would matter to them even without the main person. Wanting to stop or to help the main person is not enough.
- Do not claim that people know each other if nothing says so. If they are strangers, say how they come to deal with each other.
- Do not repeat what already happened in the past. Write something new and different.
- Do not set up a goal or premise that would permanently relocate a character.

## The First Step
- The first step happens today. It is the first attempt by the main person to try to reach the goal, and it involves other people too. Tell it in full, like a factual summary of what happened: a whole paragraph with the important details, the result, and more if it needs more. Be concrete about where it happens and what happens.
- The next step happens {shortest} to {longest} days later. Do not build the story around an urgent deadline.
- Do not write how the story ends, and do not plan any steps after the first one.

## The Main Person
{main_person_bio}

## Other People{if not only_selected_people} that might get involved{end if}
{people}
```

</details>

**The answer format for a new story.** With an idea, the line `drive` is left out, the first lines say "the fields and the people" instead of "the fields, the people and the drives", and the last two lines say "the second story" and "the third story":

```text
## Answer Format
Answer with one JSON object and nothing else. The text in each field below only explains what belongs there. Fill in every field with your own answer instead. Do not use double quotation marks inside the texts; use single quotation marks instead if needed. Write the texts in {language}. Leave the names of the fields, the people and the drives exactly as they are given.

{"stories": [
 {"drive": "the drive of this story",
  "just_happened": "the one particular event that has just happened, and with which the story begins",
  "goal": "something specific that the main person can clearly achieve or fail to achieve",
  "reason": "why the main person wants it, from their own life or their own motivation",
  "loses_if_fails": "what is personally at stake for the main person",
  "obstacle": "the real obstacle or conflict that makes the goal hard to get",
  "why_no_easy_way_out": "the simplest solution that common sense suggests, and why it does not work here",
  "others": [
   {"name": "full name",
    "wants": "something this person wants for themselves, which would matter to them even without the main person",
    "part_in_story": "this person's real reason to be involved, how they come to deal with the main person, and what they already know about the matter"}],
  "first_step": "the main person's first attempt to reach the goal, which happens today: where it happens, what happens, and the result, told in full",
  "title": "a few words"},
 the story for the second drive, with the same fields,
 the story for the third drive, with the same fields]}
```

**Next Step Prompt**

<details>
<summary>Next step: the prompt</summary>

```text
## Core Task
- You are continuing a story that takes place in Skyrim.
- Write three different versions of the next step of the story. Each version is one event that follows from what has happened so far. The versions are alternatives to each other: only one of them will be used, and none of them knows about the others. The events themselves must be different, not only the way they are told.

## Who Takes Part
- Take as many people as this step needs. Not everybody from the story has to take part. Don't put a character in the scene unless they actively do something.
- Bring in new people only if this step needs them. Under "Other People that might get involved" are some who live in the same region. Use those who fit, and leave the others out.
- You may also use people who are not on that list, if they fit better. They must be people who really exist in Skyrim or are mentioned below. Never invent a person. Write their full names.
- These people cannot take part: {unavailable_people}.
- {player_name} is the player's character. Only mention or reference {player_name} if somebody in the story already has a clear reason in what they know or remember; otherwise, leave {player_name} out. {player_name} is never present during this step. During this step, somebody may mention {player_name} or set up involving {player_name} after this step, but this step must still play out to its full end without {player_name}. Never invent or assume what {player_name} says or does.
- {player_name} knows nothing about what happens in this step. If they need to know or someone wants them to know, someone has to go and tell {player_name} afterwards.

## What Makes a Good Story
- Use common sense and don't make the plot feel forced. Events must happen naturally. Every character needs a real reason to be in a location and must act in a way that fits their personality, desires, and background as defined in their bio—never make someone show up somewhere or do something just because the story needs it.
- Make the story gripping and engaging. Create real tension, intrigue, or personal stakes so the reader actually wants to see what happens next—avoid flat, mundane, or predictable setups
- Let characters be flawed, self-interested, stubborn, petty, or messy in ways that fit their bio and the chosen drive. Do not sanitize the story or force polite, wholesome conflicts. Match the tone to the situation

## Rules
- The person who acts may be anybody in the story, not only the main person.
- People act only on what they know and remember. If somebody believes something false, they act on it as if it were true.
- Look at what people remember (their memories) since the last step. If somebody has learned something about this matter in a conversation, changed their mind, or made a promise, this step must take it into account. This counts more than how the step is supposed to turn out. Ignore conversations that have nothing to do with the story.
- Something must be different afterwards: what somebody knows, wants, feels or can do.
- Everybody new wants something of their own, which would matter to them even without the main person. Wanting to stop or to help the main person is not enough.
- Do not claim that people know each other if nothing says so. If they are strangers, say how they come to deal with each other.
- Do not repeat what already happened in the past. Write something new and different.

## This Step
- Tell this step in full, like a factual summary of what happened: a whole paragraph with the important details, the result, and more if it needs more. Be concrete about where it happens and what happens.
- Do not plan any steps after this one.
- The next step happens {shortest} to {longest} days later. Do not build the story around an urgent deadline.
- This is step {step_number}. The story can have {last_step} steps at most, so step {last_step} is always the ending.
- The last step happened on Day {last_day}. This step happens on Day {this_day}, {days_since} days later.
- What happens in this step: {result}

## When the Story Ends
The story has to wrap up and end with this step if one of these is true:
- This is step {last_step}, the last possible step.
- The descriptions or the memories show that the main person has already reached the goal, can never reach it any more, or no longer wants it.
- This is step 3 or a later one, and the matter is really settled, or another step would only repeat what has already happened.

Otherwise, the story goes on. Do not end it only because it could end here.

If it ends:
- Settle the main person's goal. After this step, it must be clear whether they got what they wanted.
- The ending must follow from what has happened. The main person may get what they wanted, fail, get it but pay a price, or see somebody else benefit instead. Do not choose the ending that is nicest for them.
- Do not let everybody make peace, unless the story has earned it.
- Something stays behind, good or bad, that somebody will still care about later.
- No permanent location change after the story ends.

## The Story
{story}

## What Has Happened So Far
{steps}

{changes}

## People in the Story
{people}

## Other People that might get involved
{possible_new_people}
```

</details>

**The answer format for the next step:**

```text
## Answer Format
Answer with one JSON object and nothing else. The text in each field below only explains what belongs there. Fill in every field with your own answer instead. Do not use double quotation marks inside the texts; use single quotation marks instead if needed. Write the texts in {language}. Leave the names of the fields and the people exactly as they are given. For story_status, write one of the three given answers in English.

{"versions": [
 {"why_now": "what happened earlier that causes this step, who acts because of it, and what they hope to gain",
  "what_happens": "this step: where it happens, what happens, and the result, told in full",
  "story_status": "goes on, goal reached, or goal not reached",
  "people": ["full name of everybody who takes part in this step or learns something from it"]},
 the second version, with the same fields,
 the third version, with the same fields]}
```

**Judge Prompt**

<details>
<summary>Judge: the prompt</summary>

```text
## Core Task
You are the editor of a story that takes place in Skyrim. Below are different versions of {task}. Only one of them will be used.
First, list the pros and cons of each version. Then compare all of them and pick the best one. Then fix what does not make sense in it. Then write what each person in it experiences from their pov afterwards.

{if player_idea}
## The Player's Idea
{idea}

- This is the lead of the story, written by the player. Only pick a version that follows it as the start of the story. It does not have to use the same words. The main person's goal must be about what happens in the lead, and not about something else. Do not change the direction of the story when you fix something.

{end if}
## How to Pick the Best One
- Events happen naturally. Every character has a real reason to be in a location and acts in a way that fits their personality, desires, and background as defined in their bio. Nobody shows up somewhere or does something just because the story needs it. Use common sense. The actions need to make sense.
- It is gripping and engaging. There is real tension, intrigue, or personal stakes, so the reader actually wants to see what happens next. It is not flat, mundane, or predictable.
- Characters are flawed, self-interested, stubborn, petty, or messy in ways that fit their bio. The story is not sanitized, and no polite, wholesome conflict is forced on it.
- People act only on what they know and remember.
- It follows from what has already happened, and does not repeat it. Something is different afterwards.
- No permanent location change after the story ends.
- Judge what happens, not how long or how beautifully it is told. Prose doesn’t matter.

## Fix the Version You Picked
- After selecting the strongest candidate, perform a continuity and logic pass on the winning step before finalizing it using common sense. Even the best version can have loopholes that look obvious to humans. Check it against the character bios, earlier steps, and character memories for anything that contradicts established facts, goes unexplained, or feels contrived—specifically why and how characters got to that location, what they know and how they learned it, where any items or evidence they use came from (without inventing unestablished past events), and whether the timeline or their action makes sense. Patch the gaps with minimal, natural edits so the scene holds together without rewriting the core plot.
- Smart and minimal changes, if any. Change only what needs fixing.
- If the story continues after this step, decide when the next step happens: {shortest} to {longest} days after this one. If the version already says when, stick to it. If that is out of range, correct the version. If the story ends with this step, leave days_until_next_step empty.
- {player_name} is the player's character, and is not around during this step. If a version makes up or assumes what {player_name} does or says in this step, change that.
- {player_name} knows nothing about what happens in this step. If they need to know or someone wants them to know, someone has to go and tell {player_name} afterwards.
- Loose ends may stay open while the story goes on. If the story ends with this version, tie them up.
- If the story ends on this step, check the ending: make sure no one permanently changes their location.

## What People Remember
- For everybody who took part in the fixed version you picked or learned something from it, write what they experienced from their pov, in the third person and with names. This is a whole paragraph, like a summary of a conversation. If they would keep it to themselves, say so.
- Use plain language; you are documenting what happened; that’s all, no purple prose. Be concise.
- Write only what this person saw, did, heard, or felt. They do not know what happened where they were not.
- Do not add events that are not in the fixed version, and do not mention the other versions.
- Do not use day numbers. Say it the way people would.
- If the story ends with this version, something stays behind that this person will still care about later. Say what it is, and toward whom they feel it.

## The story so far
{story_so_far}

## The Versions
{versions}

## The People
{people}
```

</details>

**The answer format of the judge**

```text
## Answer Format
Answer with one JSON object and nothing else. The text in each field below only explains what belongs there. Fill in every field with your own answer instead. Do not use double quotation marks inside the texts; use single quotation marks instead if needed. Write the texts in {language}. Leave the names of the fields and the people exactly as they are given.
In fixed_version, write only the fields that you changed, with the same names as in the version you picked. The drive and the people stay the same. story_status can only change from goal reached to goal not reached, or the other way round. If nothing needs fixing, leave problems and fixed_version empty.

{"pros_and_cons": [
  {"version": "the number of the version",
   "pros": "what is good about this version",
   "cons": "what is weak about this version or does not make sense in it"}],
 "why_best": "what makes this version better than the others",
 "best": "the number of the version you picked",
 "problems": ["things in this version that do not make sense, are not explained, or do not fit what has already happened, and how you fix it"],
 "fixed_version": {"the name of a field that you changed": "the whole new text of this field"},
 "memories": [
  {"name": "full name of somebody who took part in this version or learned something from it",
   "text": "what this person experienced from their pov, in the third person and with names, as a whole paragraph"}],
 "days_until_next_step": "a whole number from {shortest} to {longest}: how many days after this step the next one happens. Leave it empty if the story ends with this step",
 "wants_to_talk_to_player": [
   {"name": "empty by default. Only the full name of somebody who has a real reason of their own to talk to {player_name} in private after this step and before the next step, whatever it is",
    "reason": "what this person wants to tell or ask {player_name}, and why. Leave it empty if the name above is empty"}]}
```

**Who Waits for You Prompt**

<details>
<summary>Question before a step and after the last step: the prompt</summary>

```text
## Core Task
You are tracking whether any character in a Skyrim story is waiting for or scheduled to meet {player_name} (the player's character).
- Today is Day {this_day}.
{if story_is_over}
- Story status: The story has already ended.
{else}
- Story status: The story is still ongoing.
{end if}
- Base your decision strictly on the story, what has happened so far, and what characters remember.
- Do not write what happens next.

## Who Should Be Included
Include a character only if any of these is true:
{if story_is_over}
1. {player_name} must be present for what comes right after the story.
{else}
1. {player_name} must be present for the next step of the story.
{end if}
2. {player_name} explicitly agreed to meet them or to be there for something. This can be today, on a future day, or even on a past day, as long as they have not met yet.

Merely wanting {player_name} to be there is not enough.

## Rules for Agreements
- **Must be explicit:** An agreement requires something {player_name} actually said or did. Never treat a hint as an agreement, and never assume one.
- **Ignore agreements that are over.** An agreement no longer counts if:
  - The meeting already happened.
  - It was called off.
  - The character already waited for {player_name}, and {player_name} did not show up.

## The Story
{story}

## What Has Happened So Far
{steps}

## People in the Story
{people}

## Places Where Somebody Can Wait for {player_name}
{places}
```

</details>

**The answer format of Who Waits for You**

```text
## Answer Format
Answer with one JSON object and nothing else. The text in each field below only explains what belongs there. Fill in every field with your own answer instead. Do not use double quotation marks inside the texts; use single quotation marks instead if needed. Write the texts in {language}. Leave the names of the fields, the people and the places exactly as they are given.

{"waits_for_player": [
  {"name": "empty by default. Only the full name of a character who is waiting for or scheduled to meet {player_name}. Each of these characters gets an entry of their own",
   "reason": "why this character is waiting for or meeting {player_name}. Leave it empty if the name above is empty"}],
 "meeting_day": "null by default. If somebody you named agreed with {player_name} on a day to meet, write that day. Today is Day {this_day}",
 "meeting_hour": "null by default. If they also agreed on an hour, write it, from 0 to 23",
 "waiting_place": "null, or the place where they will wait, exactly as it is written in the list of places"}
```

**How Mantella reads the new fields:**

| Field | What Mantella does with it |
| --- | --- |
| `days_until_next_step` | The next step is due after this many days. A number that is too low or too high becomes the nearest one that is allowed. If there is no number, Mantella draws one, as it does today. The answer is never rejected because of it. |
| `meeting_day` | Decides whether they wait now or later, see part 2. Without a day, they wait now. |
| `meeting_hour` | They wait for 3 hours from then. Without an hour, they wait for the whole day. It is ignored without a day. Both are ignored if nobody waits. Neither of the two is ever a reason to reject the answer. |

**World Events: New Event Prompt**

<details>
<summary>New event: the prompt</summary>

```text
## Core Task
You are creating three different events that take place in Skyrim.{if not player_idea} {player_name} should not be involved.{end if}
{if player_idea}
The main person of each event is {main_person}. Write three events that all start from the player's idea below.
{else}
The main person of each event is {main_person}. Write one event for each of the three drives below. The drive is what makes the main person act. It is only a starting point: the rest of the event comes from who these people are.
{end if}
Each event is a complete, short story that begins and ends today.
The events are alternatives to each other: only one of them will be used, and none of them knows about the others.

{if player_idea}
## The Player's Idea
{idea}

- This is the lead of the event, written by the player. It is only the very beginning, and not all of it. Every version follows it as the start of the event, in your own words, and goes on from there in a different way. Your job is to keep writing.
- The main person's goal must be about what happens in the lead, and not about something else.
- "I", "me" and "my" in it mean {player_name}, the player's character. Apart from what the lead says, {player_name} is not present, and the event is told to its end without {player_name}. Never make up anything else that {player_name} does or says.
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
- You may also use people who are not on that list, if they fit better. They must be people who really exist in Skyrim or are mentioned below. Never invent a person. Write their full names.
- These people cannot take part: {unavailable_people}.
{end if}

## What Makes a Good Event
- A good event has a person who wants something specific, for a reason that comes from their own life or their own motivation, and a real obstacle or conflict that makes it hard to get. You can be creative about the obstacle or conflict. Characters act from believable motives, not cartoonish villainy.
- Use common sense and do not force the plot. Events must happen naturally. Every character needs a real reason to be in a location and must act in a way that fits their personality, desires, and background as defined in their bio—never make someone show up somewhere or do something just because the event needs it.
- Make the event gripping and engaging. Create real tension, intrigue, or personal stakes—avoid flat, mundane, or predictable setups
- Let characters be flawed, self-interested, stubborn, petty, or messy in ways that fit their bio and the drive of the event. Do not sanitize the event or force polite, wholesome conflicts. Match the tone to the situation

## Rules
- The event begins because something particular has just happened, and not because of a mood or a situation that has lasted for a while.
- Everybody else in the event wants something of their own, which would matter to them even without the main person. Wanting to stop or to help the main person is not enough.
- Everybody who is seriously affected by the event takes part in it. Nobody outside the event is left with a reason to react to it later.
- Do not claim that people know each other if nothing says so. If they are strangers, say how they come to deal with each other.
- The goal must be specific: something the main person can clearly achieve or fail to achieve within this one day, driven by their own desire and personality.
- Do not repeat what already happened in the past. Write something new and different.
- No permanent location change after the event ends.

## The Event
- Tell the whole event in full, like a summary of a conversation: a whole paragraph with the important details, the result, and more if it needs more. Be concrete about where it happens and what happens.
- Settle the main person's goal. At the end, it must be clear whether they got what they wanted.
- The ending must follow from what has happened. The main person may get what they wanted, fail, get it but pay a price, or see somebody else benefit instead. Do not choose the ending that is nicest for them.
- Do not let everybody make peace, unless the event has earned it.
- Something stays behind, good or bad, that somebody will still care about later.

## The Main Person
{main_person_bio}

## Other People{if not only_selected_people} that might get involved{end if}
{people}
```

</details>

**The answer format for a new event.** With an idea, the line `drive` is left out, the first lines say "the fields and the people" instead of "the fields, the people and the drives", and the last two lines say "the second event" and "the third event":

```text
## Answer Format
Answer with one JSON object and nothing else. The text in each field below only explains what belongs there. Fill in every field with your own answer instead. Do not use double quotation marks inside the texts; use single quotation marks instead if needed. Write the texts in {language}. Leave the names of the fields, the people and the drives exactly as they are given. For story_status, write one of the two given answers in English.

{"events": [
 {"drive": "the drive of this event",
  "just_happened": "the one particular thing that has just happened, and with which the event begins",
  "goal": "something specific that the main person can clearly achieve or fail to achieve today",
  "reason": "why the main person wants it, from their own life or their own motivation",
  "loses_if_fails": "what is personally at stake for the main person",
  "obstacle": "the real obstacle or conflict that makes the goal hard to get",
  "why_no_easy_way_out": "the simplest solution that common sense suggests, and why it does not work here",
  "others": [
   {"name": "full name",
    "wants": "something this person wants for themselves, which would matter to them even without the main person",
    "part_in_story": "this person's real reason to be involved, how they come to deal with the main person, and what they already know about the matter"}],
  "what_happens": "the whole event, which happens today: where it happens, what happens, and how it ends, told in full",
  "story_status": "goal reached, or goal not reached",
  "title": "a few words"},
 the event for the second drive, with the same fields,
 the event for the third drive, with the same fields]}
```

**World Events: Judge Prompt**

<details>
<summary>Judge of World Events: the prompt</summary>

```text
## Core Task
You are the editor of an event that takes place in Skyrim. Below are different versions of {task}. Only one of them will be used.
First, list the pros and cons of each version. Then compare all of them and pick the best one. Then fix what does not make sense in it. Then write what each person in it experiences from their pov afterwards.

{if player_idea}
## The Player's Idea
{idea}

- This is the lead of the event, written by the player. "I", "me" and "my" in it mean {player_name}. Only pick a version that follows it as the start of the event. It does not have to use the same words. The main person's goal must be about what happens in the lead, and not about something else. Do not change the direction of the event when you fix something.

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
- The event is over at the end of the day, so tie up loose ends.
- Check the ending: make sure no one permanently changes their location.

## What People Remember
- For everybody who took part in the version you picked or learned something from it, write what they experienced from their pov, in the third person and with names. This is a whole paragraph, like a summary of a conversation. If they would keep it to themselves, say so.
- Use plain language; you are documenting what happened; that’s all, no purple prose. Be concise.
- Write only what this person saw, did, heard or felt. They do not know what happened where they were not.
- Do not add events that are not in the fixed version, and do not mention the other versions.
- Do not use day numbers. Say it the way people would.
- Something stays behind that this person will still care about later. Say what it is, and toward whom they feel it.

## The Versions
{versions}

## The People
{people}
```

</details>

**The answer format of the judge of World Events.** With an idea, it says "The people stay the same" instead of "The drive and the people stay the same":

```text
## Answer Format
Answer with one JSON object and nothing else. The text in each field below only explains what belongs there. Fill in every field with your own answer instead. Do not use double quotation marks inside the texts; use single quotation marks instead if needed. Write the texts in {language}. Leave the names of the fields and the people exactly as they are given.
In fixed_version, write only the fields that you changed, with the same names as in the version you picked. The drive and the people stay the same. story_status says how the event ended. It is goal reached or goal not reached, and you only change it if the end of the fixed version is different. If nothing needs fixing, leave problems and fixed_version empty.

{"pros_and_cons": [
  {"version": "the number of the version",
   "pros": "what is good about this version",
   "cons": "what is weak about this version or does not make sense in it"}],
 "why_best": "what makes this version better than the others",
 "best": "the number of the version you picked",
 "problems": ["things in this version that do not make sense, are not explained, or do not fit what has already happened, and how you fix it"],
 "fixed_version": {"the name of a field that you changed": "the whole new text of this field"},
 "memories": [
  {"name": "full name of somebody who took part in this version or learned something from it",
   "text": "what this person experienced from their pov, in the third person and with names, as a whole paragraph"}]}
```

## What the tests have shown

**On December 29, 2026, we tried the newest texts of the prompts** (New Story, Next Step, Judge and Who Waits for You) with Gemini Helium: 8 new stories, 4 next steps, and 36 answers about who waits.

- **Who waits:** 34 of 36 answers were right, with every agreed day and hour. This includes days that are over, meetings that were moved, kept, called off or missed, and the question after the last step. The other two were the meeting to go fishing, which stays as it is.
- **"I" and "me" in an idea** were understood in two of four ideas. We leave this as it is.
- **An idea without the player** ("He tries to sell a broken lute") left them out, although no line says so.
- **The judge kept what the player does in the idea,** and made up nothing else about them.
- **The next step:** the judge chose 1 to 3 days, and used the time that a story named. No story had an urgent deadline, and nobody moved away.
- **Nobody who is a stranger mentioned the player.** One friend wanted to talk to them, to ask for advice.

**On December 29, 2026, we tried the days and hours** with GLM 5.3 Flash: 18 situations in two stories, 72 answers. This was with an earlier text of the Who Waits for You Prompt.

- **It names who waits, on which day and at which hour.** For a meeting on a later day, 10 of 12 answers were right, and the other two named a wrong day. All answers were right for meetings today, a meeting that was moved to an earlier day, a time that was already over, a meeting in a month, and after the last step.
- **Nobody waited without a reason** when a meeting was kept or called off, when the player had only given a hint, or when nothing was agreed on.
- **A meeting that the player had missed** made them wait again in 3 of 4 answers. Once they remembered that they had waited in vain, all 8 answers were right.
- **They also wait for a meeting that has nothing to do with the story,** such as going fishing. This stays as it is, because the player did agree to it, and it is the same with MeetAt.
- **The judge uses the time that a story names** for the next step, in all 16 answers, and corrects times such as "next month", in all 8. Without a time, it always chose 1 or 2 days.
- **Many new stories name a time,** such as "in three days". With "Do not build the story around a deadline", it was 7 of 17, and without it 10 of 15. Both prompts now say "an urgent deadline".

**On December 29, 2026, we also tried the stricter wording of part 5** with GLM 5.3 Flash and made-up people:

- **Who wants to talk to the player:** nobody of 15 strangers, 1 of 16 people who only know the player a little, 11 of 15 friends, and all 10 people with a real reason.
- **Who waits:** 21 of 22 agreements were found. Before a step, somebody waited without a reason in 4 of 36 answers, always because the player had said that they sit in the inn most evenings.

**On December 28, 2026, we tried Your Idea** with Gemini Helium and eight ideas, twice each. Five were for stories and three for events, with up to five selected people, once with a tag, and with ideas from a few words to several sentences:

- **42 of 48 versions followed the idea.** Everybody who was selected took part, and nothing about the player was made up. The six others all belong to "Somebody is lying to me", which was an event. The two other events, "A wedding goes wrong" and "He tries to sell a broken lute", worked in all 12 versions.
- **The goal has to fit the idea.** In one of four stories that we continued, the idea was gone by the second step. So the prompts now say that the goal of the main person must be about what happens in the lead.

## For developers

All paths are in the Mantella repository, if nothing else is said.

### 1. The day of the next step

- **The prompts.** `{shortest}` and `{longest}` have to be allowed for the next step and for the judge in `prompt_definitions.py` (today only for a new story), and get their values in `story_writer.py` and `story_judge.py`. Otherwise, Mantella refuses the request because of an unknown variable.
- **The answer.** `story_checker.py` reads `days_until_next_step`, also if the number comes as text. Only `StoryJudge` gets the field, so World Events stay the same.
- **Where it is used.** In both places in `story_teller.py` that set `next_step_day` after a verdict. `days_until_next()` stays for an answer without a number, and wherever there is no verdict: after a talk or a meeting with the player, and after later steps were deleted.
- **The setting.** The default of `world_stories_days_longest` becomes 5, and the help texts of both settings no longer say that the time is drawn at random. Whoever already has a saved value keeps it.
- **Tests:** a number within the limits, too low, too high, as text, empty, missing, and no number at all; the last step; shortest and longest the same, or both 0; steps written ahead; the numbers in all three prompts.

### 2. The agreed day and hour

- **The answer.** `read_waiting()` in `story_waiting.py` reads `meeting_day` and `meeting_hour`, also as text such as "Day 54". `WaitingAnswer` gets fields for them, and `WAITING_FORMAT` and the prompt get the new lines. `WAITING_FORMAT` now also needs `{this_day}`. `{this_day}` is always the current day, in the prompt and in the answer format. Today, it is the day of the last step once the story is over, so `story_waiting.py` and the explanation of the variable in `prompt_definitions.py` change.
- **The memory of having waited in vain.** `Record.end_waiting()` only makes it after the last step today. It has to make it after every step, also for a missed meeting in `use_meetings()`. `Record.happenings()` counts it as the step after the one it belongs to, which only works after the last step, as this number belongs to the next step otherwise. So it needs a number of its own.
- **On the agreed day,** the game gets the day and the hour with the people who wait, and treats it as if they had just agreed on it with MeetAt. From then on, it is in the game's list of meetings, and what is already there does the rest: the meeting takes the place of the waiting (`MEETING_INSTEAD`), `is_due()` waits for it, and a missed one gets into the next request. So only one part of the program knows how long a meeting takes.
- **MeetAt without an hour.** `hour` is no longer in `required` in `meet_at.json`, and its description says to leave it out if they did not agree on one. In `OnMeetAt()`, a missing hour no longer refuses the meeting: it begins with the day (or now, if it is today) and ends at midnight. The note and the journal then leave the hour out. An hour that makes no sense is still refused.
- **The setting.** The default of `world_stories_days_waits` becomes 1. Whoever already has a saved value keeps it.
- **Before a step.** If the day is later than today and within the limit, `WaitingQuestion.ask()` saves no `WaitsForPlayer`, but moves `next_step_day` to it. `__write_due_step()` must then write nothing. `is_due()` stays as it is, so the question is asked again on that day.
- **The limit** needs the day on which the step was due at first. It is saved with the newest step, so rewinding and older saves need no code of their own. `next_step_day` also has to go back if an older save is loaded.
- **After the last step,** `asks_who_waits` stays on, and the day is saved with the last step, so `__has_question_now()` can wait for it.
- **With a MeetAt meeting,** `is_due()` stops the story before the question is asked, as it does today.
- **Tests:** the memory of having waited in vain after a step in the middle, together with the memories of the next step, and gone after rewinding, writing the step again, deleting the story and loading an older save; with an hour and without one, and an hour without a day; an hour that is still to come today, one that has just begun, and one whose 3 hours are over; MeetAt without an hour, for today and for a later day; no day, today, a day that is over, one within the limit, exactly at the limit, and after it; text and nonsense instead of a number; asked again on the day, with somebody waiting, nobody, and a later day once more; the limit after having moved twice; the same after the last step; an older save from before and after the move; Write the Next Step in the meantime; a MeetAt meeting agreed on in the meantime; Longest Time Between Steps set to 0.

### 3. An added family name

- **The rule.** One function for all places: the name in the list is a single word, the answer begins with exactly this word, and the next word starts with a capital letter. It comes last, after the exact name and the first name, and only counts if it fits exactly one person. So "Tiffany and Cole" or "Tiffany the singer" are not taken for Tiffany.
- **Where names are read.**
  - `find_by_name()` in `story_people.py`, for the people in the writer's answer. The rule is only used for the people in `asked_about`, and after the exact name was looked up in the whole list.
  - `name_reader()` in `story_checker.py`, for the memories, who wants to talk, and who waits.
  - `__is_same_list()` and the fixes for `others` in `story_checker.py`. Today, they only accept the exact name, so the answer is refused if the judge writes "Tiffany Battle-Born", or only a first name, in `fixed_version`. They should read names with `name_reader()`.
- **What is saved** is always the name from the list.
- **Tests:** every row of the table in part 3, in all of these places; "Tiffany and Cole" and "Tiffany the singer"; somebody who was not in the request; the main person with an added family name, in the memories and among the others; the same for an event.

### 4. Your Idea

- **If other parts are built first,** their lines go into the prompts without the conditions. The conditions come with Your Idea, so players never see any that do nothing. Without an idea and without other people selected, the AI gets the same text either way.
- **From the button to the request.** `start_story()` and `start_event()` already take a tag. They also take a person, for Start a Story About This NPC, but so far only one of the two counts. Now both can be given, and also a list of other people and an idea. All of it goes through `_start()` and `__draw_beginning()` in `src/world_stories/daily_work.py` into `Beginning` and `CreationTask`. World Events uses the same base classes.
- **The two lists.** Two `gr.Dropdown`, the second one with `multiselect=True`. The labels come from `_build_labels_and_map()` in `src/ui/start_ui.py`, which the Bio Editor uses, so two people with the same name can be told apart.
- **The selected people.** Each one is checked with `problem_with()` like in Start a Story About This NPC. They are always kept in the request, also when `_fit()` leaves people out. If nobody else can take part, `others` contains only them.
- **Checking the versions.** `check_story()` rejects a version in which somebody who is selected is not in `others`, or not in the text of the first step. If nobody else can take part, it also rejects a version with other people in `others`.
- **The prompts.** The parts are written into the built-in prompts in `world_story_prompts.py` and `world_event_prompts.py`. In `PromptDefinitions`, the four prompt types get their conditions in `PROMPT_CONDITIONS`, with `CONDITION_EXPLANATIONS` and `PREVIEW_SITUATIONS`, so the preview can show them with and without an idea. The next step prompt gets none. The allowed variables get `idea` and `selected_people` for the writer, and `idea` and `player_name` for the judge.
- **Filling them.** `StoryRequest.build()` passes an empty set of conditions so far, and has to take the true ones instead. `{idea}` goes into `texts` and not into `values`, so braces in what the player wrote are left alone.
- **Without drives,** the field `drive` has to leave the answer format and the checks, and a saved story needs a drive that says it came from an idea. `StoryWriter` also uses the drive to see that no two stories are the same one, so this check is left out.
- **Saving.** The idea is saved with the story or event, so `write_step_again()` can use it for step 1, and `write_event_again()` for an event.

**Tests,** with a made-up language model: all combinations of main person, other people, idea and tag; two people with the same name; somebody who is selected and does not have the tag, is dead, a child or busy; the main person also among the others; a version without somebody who is selected, and one with somebody else; the first step written again; an event, also written again; the prompts without an idea, which must be the same as if the conditions were not there; a failed answer, after which the fields stay as they are.

### 6. The message when something happens

- **What is sent.** `GameNews` in `game_news.py` gets a second list with the messages that are only shown a few times, separate from `messages`, which repeat without end. It needs a key of its own in the reply, because an older add-on would show them without end too. `news()` in `world_stories.py` returns nothing today if nobody needs the player, so it also has to look for steps that have not been announced. It also returns nothing if conversation summaries are off (`why_nobody_comes()`), which should not count for these messages.
- **Who took part.** A step has no list of them. For the first step, it is the main person and `others`. For a later one, it is everybody in `memories`, who may also only have heard of it.
- **Where.** `story.hold`, with the name that the game uses for it. If it is not known, the message leaves it out.
- **Only once.** `StoryStep` gets a mark that the message was sent. It is set when the game's next request for news names this news, so nothing is lost if the answer does not arrive. The mark goes away if an older save hides the step. Steps from before the update count as announced.
- **In the game.** `TakeStoryNews()` and `ShowStoryMessage()` in `MantellaListenerScript.psc`: the new messages come first, three times each, and then the others take turns as before. It uses the tick that is already there, so there is no new timer. The switch is saved like `hideStoryMessages`, the other way round, so it is on in existing saves too.
- **Tests:** one, three and five people; only one person; no hold; two stories on the same day; the last step; a step written ahead, whose day has not come yet; the first step written again; Start a Story; the same news after loading a save, and after loading an older one; the switch off; an older add-on; together with somebody who wants to talk or waits.
