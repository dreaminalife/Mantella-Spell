# World Stories: The Player in the Stories

December 27, 2026 · @Yuji

**Where it stands:** everything here is built and tested without the game. In the game, MeetAt has been tried: it passed all 15 checks of its test, and real meetings with Hulda at Jorrvaskr worked too, one the player came to, and one the player missed. The journal was tried in the game with a small test add-on and made-up stories, but not yet with real ones. Still to be tried in the game are both cases, meetings on an agreed day and hour, and agreeing on a meeting before Mantella has the list of places. All of this builds on World Stories, which is described in [world-stories-doc.md](world-stories-doc.md).

**This document only describes what is built.** Everything that is planned but not built yet, also changes to what is described here, is in [world-stories-next-doc.md](world-stories-next-doc.md).

## What it does

At first, the prompts of World Stories said that the player should not be involved. This changes that a little: the player is still not there when a step happens, but somebody can come to them after it, or wait for them before the next one. This can happen in two ways:

1. **Somebody wants to talk to the player.** After a step, somebody in the story might want to talk to the player in private, for whatever reason. The story itself does not have to mention it. When the player is in their town, they walk up and start the conversation. The story does not wait for this.
2. **The player has to be present in the next step, or agreed to be.** When this step is due, the people who need the player or agreed on it with them wait at a place, the game tells the player, and the story waits.

**The player is not around when a step happens.** Every step is told to its end without them. If somebody in it wants to talk to the player, find them, or needs them for anything else, the step can mention that, and then simply moves on. It never stops at that moment. Everything with the player happens afterwards, in the game.

**The AI never makes up or assumes what the player does or says.** It can mention what the player really said or did in a conversation. Otherwise, nobody in the story could tell somebody else about it.

**A story only involves the player if somebody in it has a reason.** The reason has to be there already, in what this person knows or remembers. Friends of the player could plan a birthday party for them, for example. But most people in Skyrim have never even talked to the player, so their stories leave the player out. Involving the player is something nice that can happen, and not the purpose of World Stories.

**The player can also start a story or an event of their own.** The world goes on by itself, and most of it has nothing to do with the player. But whenever they want something special to happen, they can write down an idea for it. This is described in [world-stories-doc.md](world-stories-doc.md#your-idea-starting-a-story-or-an-event-of-your-own).

**All running stories are in the player's journal,** so the player can find the people in them (see "The stories in the journal").

## Words used in this document

- **Story:** one person's attempt to get something they want, from a beginning to an ending, usually in three to six steps.
- **Step:** one thing that happens in a story, on one particular day in the game.
- **Writer:** the language model that writes three versions of every step.
- **Judge:** the language model that picks the best version, fixes what does not make sense in it, and writes what everybody remembers. With this plan, it also says who wants to talk to the player.
- **Question before a step:** a short request to the model of the judge, right before the next step is written: does the player have to be present in it, or did they agree to be?

## The two cases compared

| | Case 1: somebody wants to talk to the player | Case 2: the player has to be present in the next step, or agreed to be |
| --- | --- | --- |
| When it is decided | After a step, together with what everybody remembers | Before a step, when it is due |
| Who decides it | The judge, in the answer it gives anyway | The model of the judge, in a short request of its own |
| Does the story wait? | No | Yes: for the day and hour they agreed on, or else for 24 hours at the start. This is a setting. |
| What happens in the game | The person walks up to the player in their town | The people wait for the player at a place |
| What the player sees | A message, such as "Jon Battle-Born wants to talk to you", and later the person coming to them | A message, such as "Jon Battle-Born is waiting for you at the Bannered Mare" |
| When it is possible | After every step, also the last one | Before every step except the first one |

**One often leads to the other.** Jon comes to Ado and asks for company when he faces Idolaf. If Ado agrees, Jon waits for Ado when the next step is due. If Ado refuses, or never talked to him, the story goes on without Ado, unless the next step cannot happen without Ado.

**What it costs:** case 1 costs nothing additional, because it is part of an answer that Mantella receives anyway. The question before a step costs about 1 to 1.5 cents with Gemini Helium. This is an estimate. A step costs about 9 cents with it today. The question after the last step is asked once in each story and cost about 2 cents in our test.

Both examples below use the story of Idolaf and Jon Battle-Born. Idolaf suspects that Jon, the brother of his wife, is hiding something, and pays the beggar Brenuin to watch him. The player's character is called Ado. The examples were written by hand.

## Who decides whether the player is involved

**The AI does, and only the AI.** It already receives the bios and memories of everybody in the story, so it can see who knows the player, and whether the story gives anybody a reason to involve them. Mantella checks nothing beforehand. It only reads the answer, and does what it says.

**The prompt says as little as possible about the player.** The more it talks about them, the more the stories would be about them. So one short line takes the place of the sentence that is there today (see "The new texts for the prompts"). It is the same for every story.

**The writer does not decide who talks to the player or waits for them.** It writes three versions of the step, as it does today. A step can mention the player if somebody in it has a reason, but the writer does not have to say what comes of it in the game.

**Why the question comes before a step, and not after the last one:** the player may talk to somebody between two steps, and agree to something. Only right before the next step is everything known. The end of a story is different, because no other step follows. So the question is asked once more there (see "After the last step").

**Why it is a request of its own:** if the writer had to answer it, it would have to decide and write three versions at once. In our tests, it then often wrote about somebody else instead. The decision model of the Game Master can only choose between given options, and cannot write a reason or pick a place.

## Case 1: somebody wants to talk to the player

**An example**

1. **Day 44, a step is written.** Jon notices that Brenuin is following him, confronts him, and gets no answer. The step is told to its end. The judge picks it, and adds that Jon wants to talk to Ado, and why: he hopes that Ado can find out who is paying Brenuin.
2. **Day 45, Ado comes to Whiterun.** Jon walks up to Ado, tells what happened, and asks for help.
3. **Ado answers.** Ado can agree, refuse, ask for money, or go straight to Idolaf and tell him everything.
4. **Day 46, the next step is written.** It follows from this conversation, like from every other one.

**If they have not met before the next step,** it is written anyway. The request says that Jon could not find Ado (see "What is new since the last step"). The writer decides what follows from that, and the judge says again who wants to talk to Ado now, if anybody.

**After the last step,** somebody can still want to talk to the player. The judge decides it, like after every other step. This stays until they have talked. The only exception is somebody who also waited for the player in vain (see "After the last step").

### How the person comes to the player

1. The player arrives in the town, village or city where the person lives, or is already there.
2. If the person is far from the player, they are put somewhere close that the player cannot see, such as behind the nearest door.
3. They walk up to the player and start the conversation. An event in the conversation says why they want to talk to the player, and what they remember of the step. What they say or ask comes from that.

**They come from anywhere in the town,** also from inside another building. Whoever is within 30 meters simply walks over from where they are. If there is no spot nearby that the player cannot see, nobody comes this time.

This works like NPC Initiative, but does not depend on whether it is on. Mantella already knows who comes and why, so no language model has to decide it. They also walk up if NPCs Walk Over to Talk or NPCs Stop to Talk is off.

**Nobody comes** while the player is in a dungeon or in open country, fighting, sneaking, in a menu, or already talking to somebody. The person does not come while they are asleep, fighting, part of a scene of a quest, or an enemy of the player. Only one person comes at each arrival, and each one at most once a day. Somebody the player has already talked to on this day does not come later that day either.

**The player can also go to the person.** Then the person brings it up.

**Several people from the same step** can want to talk to the player. They come one at a time, each with a conversation of their own, and each of them is ticked off separately.

## Case 2: the player has to be present in the next step, or agreed to be

**An example**

1. **Day 50, a step is written.** Jon finds out that Idolaf is behind it. The step is told to its end, and Ado does not appear in it.
2. **Day 51, Ado talks to Jon,** and says: "When you face Idolaf, I want to be there." Jon is glad about it.
3. **Day 52, the next step is due.** Before it is written, Mantella asks whether Ado has to be present in it, or agreed to be, and on which day. The answer names Jon, says why he waits, names no day, and picks the Bannered Mare. Nothing is written yet.
4. **A message appears in the game:** "Jon Battle-Born is waiting for you at the Bannered Mare."
5. **Ado goes there, walks up to Jon and talks to him.** Jon knows what he is waiting for. What they decide and do is up to Ado and the conversation.
6. **A few days later, the next step is due again,** and so is the question. Ado has not agreed to anything new and is not needed for what comes next, so the step is written, and follows from what happened. Ado is not around in this step either.

**There are two reasons to wait, and one of them is enough:**

- The player **has to be present**, because what happens next cannot happen without them.
- The player **agreed to be present**, even if it could also happen without them.

This is decided from the story so far, and from everything that people remember about the player. Wishing for it is not enough, and neither is a hint. But somebody who wants the player to come along can go to them and ask, which is case 1.

**An agreement that was kept, missed or called off no longer counts.** People still remember it, so the request has to say this.

**Every step is a normal step.** It counts like all others, and has its success or failure like all others. The story only waits before it is written.

### The place

**The answer picks the place from a list.** The game gives Mantella the names of all indoor places that have a door, including those from mods, and Mantella adds those in the hold to the question before a step. So the model can copy a name exactly, such as "House of Clan Battle-Born" instead of "Jon's house", and this also works if the game is not in English. Whiterun Hold has 65 such places in the original game.

**Places outside are not on the list,** because spots such as the market in Whiterun have no name of their own in the game.

**If the name does not match exactly,** Mantella ignores capital letters, punctuation, and a missing "The". If two places have the same name, it takes the one in the town where the person who is waiting lives. If it still does not find the name, the meeting takes place where the person who is waiting is at that moment (the first one, if there are several), and the message says where that is.

**Everybody can wait at a place of their own.** Whoever has the same day, hour and place waits together.

### When they wait, and for how long

It depends on what they agreed on with the player:

| What they agreed on | How long they wait |
| --- | --- |
| A day and an hour, such as "tomorrow at eight in the evening" | 3 hours from then |
| Only a day, such as "the day after tomorrow" | That whole day, until midnight |
| No day, such as "I want to be there when you face Idolaf" | 24 hours from the moment the player gets the message, or as many days as they chose in Days a Story Waits for You |

**With the action MeetAt, the game knows the time.** Without it, the agreement is only in what people remember. So the answer to the question before a step also says on which day and at which hour they meet. For example, the next step is due on Day 52:

| They agreed on | What Mantella does |
| --- | --- |
| No day | They wait now. |
| Day 52 | They wait today, from the agreed hour if there is one. |
| A time that is over, but they have not met | They wait now, as if they had not agreed on a day, because nobody was sent to the place at that time. |
| Day 54 | Nobody waits yet, and no step is written. The next step moves to Day 54. On that day, Mantella asks again, and they wait then. |
| Day 80 | The next step is written now, and Mantella asks again before the one after it. Otherwise, one agreement could stop the story for a month. |

- **Everybody has their own day, hour and place.** If Eitra agreed on Day 52 at eight in the evening, and Ysolda on Day 54 at noon, each of them waits at their own time, and the next step comes after both meetings.
- **If the player misses one of two meetings,** the other one still takes place.
- **They only wait once,** at the time they agreed on. With an hour, the message and the line in the journal say it, as with MeetAt.
- **If they call it off or choose a later day in the meantime,** the AI sees it when Mantella asks again. If they choose an earlier day, Mantella only notices it on the old one.
- **The limit is the setting Longest Time Between Steps,** 5 days at the start. It counts from the day on which the step was due at first, so a story cannot be put off again and again. With two meetings, it counts for the later one too: if only the first one is within the limit, the next step comes after the first one.
- **The same limit counts for MeetAt.** If the meeting is in a month, the story goes on in the meantime, and the meeting still takes place.
- **After the last step,** it works in the same way, but without a limit, because there is no story to hold up.
- **It costs one more small request,** and only if the day is still to come.
- **The AI first writes down how it counts the day,** for example "agreed on Day 50 for Day 53, then moved by one day to Day 54", and only then the day itself. Otherwise, it was often one day too early after a meeting was moved.

### The people

- **Nobody is moved before the player arrives.** Until then, everybody has a normal day.
- **When the player enters the building,** they are put there while the game loads it, so they are already there when the player can see the room.
- **They stand next to each other,** facing the entrance, and do nothing else, so the player sees them at once. Without anything else, they would turn around and go back to their daily routine. So they get a temporary one that keeps them standing there.
- **A bard stops performing.** For the game, every song is a scene, and nobody is brought in the middle of one. So Mantella ends the song, and the bard plays again the next time the player comes into the inn. Scenes of quests go on, and this person comes a little later if they can.
- **They do not come to the player.** The player walks up to one of them and starts the conversation, as with everybody else.
- **They stay until the player leaves the building,** so the player can also talk to several of them, one after the other. Then they are put back to where they were before, and go on with their normal day. On foot, the way home could take them many hours. If the player has not talked to anybody and returns while the story still waits, they are there again.
- **Who comes:** the people the answer names as waiting for the player, and nobody else.
- **If several people are waiting, each of them knows about the others.** When the player starts a conversation with one of them, an event says who else is waiting there, and why. They do not join the conversation by themselves, but the player can add them as usual. Talking to one of them is enough for the story to go on.
- **If somebody cannot be brought there** (see "Can this be built?"), the others are there without them, and know that they did not come. If nobody who is waiting for the player can be brought, the place becomes the one where the first of them already is, and the message says so.

### How the player finds out

- **A message in the game,** which repeats until the player has been there. If they agreed on a day, the game says it only once, on that day, as with MeetAt: "Jon Battle-Born will meet you at the Bannered Mare today at 8 PM." See "The messages in the game".
- **A line in the journal,** such as "Meet Jon Battle-Born at the Bannered Mare", with an arrow on the map. If they agreed on an hour, the line says it too. It disappears when the story no longer waits. Jon also keeps his line in the quest of his story.
- **The World tab** shows who is waiting for the player, where, what for, and until when. The button **Go On Without Me** stops the waiting.

### When the story goes on

| What happens | How the story goes on |
| --- | --- |
| The player talks to the people there | A few days later, the next step is due again, and Mantella asks again. If the player agreed to something new, or has to be present in what comes next, people wait once more. Otherwise, the step is written and follows from the conversation. |
| The player does not come in time | The next step is written at once, without asking again. The request says that the player did not show up. If somebody else has agreed on a later day, the step still waits for that meeting. |
| The player presses Go On Without Me | The same, but right away. |
| Somebody who was expected there dies or disappears | If it is the main person, the story ends. Otherwise, the next step is written without asking again, and everybody knows about it. |
| One of them agrees on another meeting with the player, with MeetAt | The new meeting takes the place of the waiting, and the story goes on after it. If they have met, Mantella asks again. If the player missed it, this is what the request says. |
| One of them travels with the player | They don't wait anywhere, and only want to talk. If the player never does, nobody says that this person waited in vain. |

**The 24 hours are a setting,** Days a Story Waits for You. A day means 24 hours, and not until midnight: if the player arrives on Day 52 at 10 PM after a long trip, Mantella only learns then that the day has begun, and people wait until Day 53 at 10 PM. The time only begins when the game has received who is waiting, also if the messages are turned off. If the player sleeps for a week right after the question was answered, the time is not already over. It is in the save, so loading one does not start it anew.

**Whoever waited in vain remembers it,** after every step. Their memories get the line "Jon Battle-Born waited for Ado at the Bannered Mare, but Ado did not show up." Without it, the old promise would be the last thing they remember, and in our tests, the AI often let them wait for the same meeting again.

### After the last step

A story can end with something that cannot happen without the player. An example is a birthday party for Ado: when the food, the guests and the place are ready, the story is over, because the AI never writes what Ado does. Without another question, the party would never take place.

**So Mantella asks once more, right after the last step:** does anybody now wait for the player, and where? If somebody does, it works like everywhere else, with the same messages, the same place and the same line in the journal. Linnea stands at the Bannered Mare, and the party takes place in the conversation with her.

**It is the same question as before a step,** with the same prompt, and it only decides who waits. Who wants to talk to the player is decided by the judge, as after every step. If the judge names somebody who also waits, such as Linnea, who wants to tell Ado about the party, they come to the player first and wait there afterwards. That first conversation does not end the waiting. If the player goes to the place before that, one conversation there is enough for both.

**Nothing more is written after it,** because the story is over:

| What happens | What comes after it |
| --- | --- |
| The player talks to the people there | Everybody in the conversation remembers it, like every other conversation. |
| The player does not come in time, or presses Go On Without Me | Nobody waits any more. Everybody who waited remembers that the player did not show up. If one of them still wanted to talk to the player, this is over too, so nobody invites the player to a party that has already ended. |

If somebody still waits, they are not used in a new story until this is over.

## What is new since the last step

The AI has to know what has happened since the last step: whether the player and the people have met, and what these people have learned. Among thousands of words of bios and memories, it sometimes missed it, and wrote a step that contradicted it. So the request for the next step has a part of its own, right after what has happened so far:

```text
## Since the Last Step
- Idolaf Battle-Born wanted to talk to Ado, but could not find Ado.

These people have new memories. They may or may not have to do with this story, depends on the contents. Only the person themselves knows what is under their name, unless the memories of others say it too.

### Jon Battle-Born
[Day 45]
- Jon Battle-Born waited for Ado at the Bannered Mare, but Ado did not show up.

### Brenuin
[Day 44, 3 in the afternoon]
- Ado gave Brenuin a coin and asked who was paying him. Brenuin did not say it, but he promised to leave Jon alone from now on.

[Day 45, 8 in the evening]
- Ysolda told Brenuin that Idolaf was looking for him.
```

**The new memories**

- **Every new memory counts,** no matter who or what it is about: a conversation with the player or with somebody else, a World Event, or another story. The oldest one comes first.
- **A step does not have to be about them.** The AI should only keep them in mind, and not contradict them. The prompt says this in one line (see "The texts of the prompts").
- **They are moved, not copied.** The older memories stay with the person's bio. After the next step, the new ones are there as well.
- **Only people who are already in the story** are listed. Those who could join keep all their memories with their bio.
- **Quest news and the lines that people have heard** (Vanilla Dialogues) stay with the bio, as before.
- **New means:** remembered after the last step was asked for. If somebody talks to the player while the AI is still writing a step, this is new for the step after it.
- **If nothing is new,** this part is left out.

**If the player and the people did not meet**

| What happened | What the request says |
| --- | --- |
| Case 1: the person did not get to talk to the player | "Idolaf Battle-Born wanted to talk to Ado, but could not find Ado." This is a line at the beginning, because nobody remembers it. |
| Case 2: the meeting did not take place | "Jon Battle-Born waited for Ado at the Bannered Mare, but Ado did not show up." Jon remembers it, so it stands under his name. |

- **Nothing else is said about it.** It is also said if the conversation was too short to be remembered, or if the player pressed Go On Without Me.
- **In case 1, several people** are named together. If only one of two has talked to the player, only the other one is named.
- **If somebody still waits** when the player lets the next step be written with a button, they don't remember it yet. Then case 2 is a line at the beginning too.
- **The judge gets the same part,** so it does not pick a version that contradicts it. Its prompt says nothing about it.
- **The line of case 2 stays in the story.** In all later requests, it is part of what has happened so far, right after the step it followed. Otherwise, the old promise would still be in people's memories, and they would wait for the player again and again.
- **What the people make of it is up to the AI.** The lines only say what happened, and not how anybody feels about it or what they should do next.

## The messages in the game

Both cases show a message in the upper left corner of the screen:

- **Case 1:** "Jon Battle-Born wants to talk to you."
- **Case 2:** "Jon Battle-Born is waiting for you at the Bannered Mare."

**How often:** every ten seconds, like "Awaiting player input...". It repeats the whole time, until there is no reason for it any more. For a meeting on an agreed day, there is one note on that day, and then only the line in the journal. The message only repeats if they wait outdoors.

**Messages of the same kind are merged into one,** also if the people are from different stories:

- "Jon Battle-Born and Idolaf Battle-Born want to talk to you."
- "Jon Battle-Born and Idolaf Battle-Born are waiting for you at the Bannered Mare."

People who are waiting at different places get one message for each place. With more than three names, the message says "Jon Battle-Born, Idolaf Battle-Born and 2 others", so that it fits on the screen. If there is still more than one message, they take turns.

**From when until when:** a message begins as soon as the step is written (case 1) or the question before it is answered (case 2), usually within a minute or two after the day has begun. It comes back when a save is loaded. It stops when the player has talked to the person, or the story has gone on without the player. If only one of two people is done, the message goes on with the other name.

**It pauses** during a conversation with Mantella, where "Awaiting player input..." uses the same corner, and during a fight.

**They can be turned off** with **Show Story Messages**, on the page World Stories/Events of Mantella's menu in the game. Everything else stays the same: people still come to the player, and still wait. Who wants to talk to the player or is waiting for them is then only on the World tab, and a meeting is also in the journal.

## The stories in the journal

The messages only tell the player about a story when somebody wants to talk to them or waits for them. The player wouldn't notice any other story, unless they look at the World tab or happen to talk to the right person. So **all running stories** are in the journal, and the player can track the people in them.

**Every story is a quest of its own,** in the list with the other quests and not under Miscellaneous. Its name is the title of the story. Below it are a short text and a line for each person. The lines always end with "in Mantella", so the player can tell the stories from Skyrim's own quests:

> **Idolaf and the Stolen Lute**
>
> *Idolaf Battle-Born's lute was gone when he came home last night, and this morning he saw Brenuin with one just like it.*
>
> - Talk to Idolaf Battle-Born in Mantella
> - Talk to Brenuin in Mantella
> - Talk to Ysolda in Mantella

The meetings are under Miscellaneous.

**The text says what led to the newest step.** Mantella already has both texts, so no prompt changes for this, and it costs nothing:

| Step | The text in the journal |
| --- | --- |
| The first | "What has just happened" from the World tab (`just_happened`). If the player changes it there, it also changes in the journal. |
| Every later one, also the last | What happened earlier that causes this step, who acts because of it, and what they hope to gain (`why_now`). Mantella saves it with every step, and shows it nowhere else. |

For example, in step 2:

> **Idolaf and the Stolen Lute**
>
> *Brenuin swore in front of the whole market that he won the lute from Ysolda. Idolaf doesn't believe him, and goes to her to find out the truth.*
>
> - Talk to Idolaf Battle-Born in Mantella
> - Talk to Ysolda in Mantella

**Each new step replaces the text and the people of the one before.** A step is already over when it appears in the journal. It stays there until the next one comes, whether the player talks to anybody or not. All steps are still on the World tab.

How the newest step turned out, the player finds out by talking to these people. They remember it, but may want to keep it to themselves.

| | How it works |
| --- | --- |
| **Tracking** | The player selects a story in the journal like any other quest, and each of its people gets an arrow, wherever they are. A new story is not selected by itself, so there are no new arrows until the player wants them. A story that is selected stays selected after its next step. |
| **When the lines appear** | When a new story begins, and after every later step except the last one. Skyrim shows its own notice, as for other quests. The lines appear as soon as the step is written, usually within a minute or two after the day has begun. With Write to the End, they wait for the day of the step. |
| **Who is listed** | The main person is always in the first line, so the player can see whom the story is about, also if they are not in the newest step. Below them is everybody who took part in this step or heard of it, eight people per story at most. After the next step, the lines show the people from that one. Dead people are not listed. Without the main person, the story ends anyway. |
| **After the player has talked to somebody** | Their line stays, ticked off, until they are in a new step. |
| **Somebody waits for the player** | They keep their line in the story, and have another one under Miscellaneous for the meeting. If the player selects both, one arrow leads to the person, and the other one to the place. In the first version, only the line for the meeting was left, and it looked as if this person had disappeared from the story. |
| **After the last step** | The quest is completed, like any other, and moves to the completed ones. If somebody waits for the player after it, they have the line for the meeting. |
| **After loading a save** | The journal shows the stories as they were on that day. |

**What the player can do then:** these people remember the conversation, and the next step follows from it. This needs Enable Conversation Summaries. The lines are there without it too, because the people can still talk about what has happened, but then the next step does not know what was said.

**To turn it off,** there is a switch of its own in Mantella's menu in the game, **Show Stories in the Journal**, on at the start. It is on the page World Stories/Events, below Show Story Messages. Some players want to find the stories by themselves. If it is turned off, the running stories disappear from the journal as soon as the menu is closed. If it is turned on again, they come back, with the same people ticked off and the same stories selected. A story that ends in the meantime is never shown. Stories that were already completed stay with the completed quests, also if World Stories is turned off.

**There is room for fifty stories,** more than anybody needs: with the settings at the start, at most five run by themselves. With more, the newest ones are left out, and the log says so. If all fifty quests have been used, the story that was completed first makes room for a new one, and disappears from the completed quests.

**World Events are not in the journal.** An event is over on the same day, so there is nothing left to get involved in.

## Corner cases

| Case | What happens |
| --- | --- |
| The player talks to the person, but only for a moment | A conversation with fewer than five messages is not remembered. In case 1, the person still wants to talk. In case 2, the story goes on waiting. |
| The player talks to them about something else | The person knows what they want, and brings it up. If they have talked for long enough, it counts, and the AI sees that the matter was not settled. |
| In case 2, the player meets one of the people somewhere else | If it is somebody who is waiting for them, this counts like the meeting, unless this person still wanted to talk to them after the last step (see "After the last step"). Otherwise, the story goes on waiting, and the next step takes the conversation into account. |
| The player agrees to something after the step was written | It counts for the step after it. |
| Two people agreed on two different days | Each of them waits on their own day. The next step comes after both, as long as they are within the limit. |
| The AI names a day or an hour that makes no sense | It is ignored. Without a day, they wait now. The answer is never refused because of it. |
| They agreed on a day, but on no place, or on one the game doesn't know | They wait wherever they are at that time. If this is outdoors, they are not brought anywhere, and the arrow leads to them. |
| The player presses Write the Next Step or Write Again | The step is written at once, without the question. |
| The player is already talking to somebody from the story when a step is due | The step waits until the conversation is over, as it does today. |
| Several people want to talk to the player | One comes at each arrival, beginning with the one who has wanted to for the longest time. |
| Somebody wants to talk to the player, and is then named as waiting | Before a next step, only the waiting counts. They stay at the place, do not walk up to the player, and only the message about the waiting is shown. After the last step, both count: they come to the player first, and wait there afterwards. |
| Two stories wait for the player at once | This is possible. They never need the same person, because nobody is in two stories at the same time. |
| The person begins to travel with the player | They can talk at any time, so nobody has to come. The message says that they want to talk to the player, and no longer where they wait. The others still wait at the place. If they are the main person, the story pauses afterwards until they no longer travel with the player, as it does today. |
| The player leaves the hold | In case 1, the person waits for the next visit. In case 2, the time goes on. |
| The player loads an older save | The step disappears with its memories, its message and its journal line, and comes back on its day. The same goes for a waiting that began later. Whoever has talked to the player since then wants to talk again. |
| The player loads a save from earlier on the same day | Everything stays as it was, because World Stories only counts days. If they have talked on this day, it still counts. |
| The player rewinds the story, writes the step again or deletes the story | Nobody wants to talk to the player or waits for them because of the old step any more, and the journal line is gone. |
| A story is written ahead with Write to the End | The question is not asked, and nobody comes to talk to the player. |
| World Stories is turned off | Nobody comes, no story waits, and the journal line disappears. The memories stay. |
| Conversation summaries are turned off | Everything works as usual: people come to the player and wait for them, and once they have talked, that is over. The next step knows that they have met, but not what was said. For example: the player meets Jon and promises to fight beside him. The next step knows that they met, but not about the promise. |
| The add-on in the game is older than this, or MantellaQuestChecks is missing | Nobody comes and no story waits, because the game would never show or do anything. The World tab says why. |
| The writer decides something for the player anyway | The judge has the same rule, and removes it. Mantella itself can only check who is on the list of people, and not what the text says. |

## Can this be built?

I looked at the code of Mantella and the add-on.

| Part | What there is already | Can it be done? |
| --- | --- | --- |
| Who wants to talk to the player | Mantella already reads several fields from the judge's answer | Yes |
| The question before a step | Mantella already sends requests of its own to the model of the judge | Yes |
| A story that waits | Stories already wait for a conversation to end, and for a follower to leave | Yes |
| The next step follows from the conversation | Works today | Yes |
| Somebody nearby walks up and starts talking | NPC Initiative and NPCs Walk Over to Talk already do this | Yes |
| A message right after a step is written | Only the game can begin to talk to Mantella. But it can ask once, and Mantella can answer when the step is ready. Nothing has to be checked again and again. | Yes |
| Bringing people to a place | Other mods already bring people from all over Skyrim, and Mantella has a Teleport action for people in a conversation | Yes, for nearly everybody, see below |
| The line in the journal | MeetAt has one now | Yes |

### Who can be brought from far away

**Nearly everybody.** Distance is no problem: other mods already bring people from the other end of Skyrim to the player, for example Where Are You. The game only has to have created the person already in this playthrough. It creates some people at the start, and the others when the player first comes near the place where they live.

**What the game has shown so far:** on December 27, 2026, Mantella asked it about people of the original game who live in Whiterun Hold. 18 of them were of the kind that is not created at the start. The game knew 16 of these 18, and among them were people from Whiterun, Riverwood and Rorikstead at the same moment. So they were not simply near the player.

**Who is left:** mostly people in places the player has never been to. Stories take place in the hold where the player is, so this will be rare. If such a person is waiting for the player, the place becomes the one where they live or work, and the message says so. When the player arrives there, the game creates them.

**Mantella never creates a copy of somebody.** There would then be two of them, with different belongings, and quests could get confused.

### What the tests have shown, and what is still open

On December 28, 2026, we tried the texts with Gemini Helium, on people and stories made up for this. At that time, the writer still had to say who wants to talk to the player and who waits for them.

- **The steps were told to their end without the player,** and we found nothing made up about what the player does or says.
- **Agreements were kept.** Of about 70 versions with a clear agreement, we found only one in which somebody went ahead without the player.
- **The AI mixed up the two cases.** Some people only wanted to talk to the player, although they needed them for what came next. This is why the question before a step is now a request of its own.

**The same day, we tried the prompts of this document** in 44 cases, with the question asked three times in each story that had already begun:

- **The question found everybody it should.** In 11 cases, the player had to be present or had agreed to be. All 33 answers named somebody, and always the right people.
- **It sometimes found too much.** In the other 28 cases, 75 of 84 answers rightly said that nobody waits. The 9 wrong ones come from two situations: somebody only wanted the player to be there, and the player had only hinted at being around. In both, all three answers were wrong. So the prompt now says that wanting the player to be there is not enough, and that a hint is not an agreement. We asked again in these cases and in the 11 above, and all 42 answers were right.
- **An agreement that was kept, missed or called off** never made anybody wait again.
- **The judge named somebody who wants to talk in 6 of 30 answers,** each time with a real reason, and never a stranger or somebody who only knows the player from everyday life.
- **The stories are not about the player.** Strangers never mentioned them. Of 15 versions with friends and acquaintances who had no reason to involve the player, one did.
- **Every step was told to its end without the player.** In a few versions, small things about them were made up, such as that they had already left the city, although they had only said that they had to.

**Then we tried the question after the last step,** three times each, on nine stories that were over:

- **It found every party.** Five stories ended when a birthday party for the player was ready. All 15 answers said that somebody waits, and where. Before that, the question before each step had never found anybody in these stories, because something was always still missing.
- **Nobody waited without a reason.** In three stories without anything left for the player, all 9 answers were empty.
- **In the ninth story,** somebody else had taken over the party. All three answers said that this person waits. Two of them also named Linnea, who had planned it first and wants to talk to the player.

**Nobody told the player about the party.** In more than 100 versions of the birthday stories, people planned the food, the place and the guests, but nobody planned how the player would hear about it. So the prompt for the next step got its line about what the player knows, and we wrote the last step of the five stories again:

- **Now somebody usually thinks of it.** The party was ready in four of the five stories, and in three of them, Linnea sets out to tell the player, to get them or to send for them.
- **The question after the last step does not always notice it.** It named Linnea as somebody who wants to talk to the player in only one of these three stories. In all three, it named her as somebody who waits. So this question now only decides who waits, and the judge alone decides who wants to talk to the player. The judge had named her in two of the three.
- **Other stories stay as they were.** In five stories that have nothing to do with the player, one of 15 versions mentioned them, as a friend of both sides.

**Then we used one prompt for both questions,** and the judge got the line about what the player knows. Gemini Helium did not answer at that moment, so these tests ran with Gemini 4 Argon:

- **The judge named Linnea in all five birthday stories** as somebody who wants to talk to the player.
- **Before a step, the shared prompt was right in all 29 cases.** It found every agreement, and nobody waited in the middle of the birthday stories.
- **After the last step, it missed some parties.** It found them in 11 of 15 answers, and the separate prompt in all 15, with the same model and the same stories. So the shared prompt now has the rule of the separate one for this moment. With it, all 21 answers found the party, and in four stories without anything left for the player, nobody waited.

**At the end, we tried all the prompts together,** with Gemini Helium: six new stories and six next steps, once each.

- **No answer was rejected, and nothing about the player was made up.** Every step was told to its end without the player.
- **People who have something to tell the player now plan it themselves.** Sigrun finds the amulet that the player had looked for everywhere, and decides at the end of the step to go and find the player.
- **The judge named somebody who wants to talk in four of the twelve,** each time a friend, or somebody with news about something that the player had asked about. In the new stories, it was three of six, and one of six in the same stories before. This can be chance, because each story was only written once.
- **The shared prompt works with Gemini Helium too.** It found all seven parties after the last step, both people who should wait before a step, and nobody in the other six steps.

**The same stories with DeepSeek V4.1 Flash 1214,** three times each, at about a tenth of the price of Gemini Helium:

- **The stories work.** No answer was rejected, and nothing about the player was made up. They are shorter and plainer than those of Gemini Helium.
- **The judge asked for the reason in the new words,** "what this person wants to tell or ask". Every reason now says what the person wants from the player.
- **It misses many meetings.** After the last step, it found the party in 6 of 21 answers. Before a step, it found every clear agreement, but if the player had to be present without having agreed to it, only 4 of 13 answers said so. Nobody waited in stories without anything left for the player.
- **It often names no place,** although somebody waits. Then the meeting takes place where this person is.

**A small test with Kimi K3.2 Flash,** which costs about 1 cent per step too:

- **It noticed everybody who waits,** and always named the place: all seven parties after the last step, and all four answers in which the player had to be present before a step. Nobody waited after the player had called an agreement off.
- **The judge is weaker.** When the party was ready, it named Linnea as somebody who wants to talk to the player in one of four stories, and gave no reason.
- **More reasoning did not help.** All of this was with medium reasoning. With high, the results were the same, and it took longer and cost about a third more.

**The newest question,** with the day, the hour and the place for each person, on December 28 and 29, 2026:

- **With GLM 5.3 Flash:** all 42 answers were right. This includes meetings that were moved, called off, missed, or only "maybe", and two people who meet the player at different times.
- **A meeting that has nothing to do with the story,** such as going fishing, also makes somebody wait. This stays as it is, because the player did agree to it, and it is the same with MeetAt.
- **What does not work:** "tomorrow at midnight" and "on Fredas", see [the small known problems](world-stories-next-doc.md#9-small-known-problems-left-as-they-are).
- **With Hy4.1 flash,** high reasoning: 99 of 102 answers were right, with all moved meetings and both people at different times. Two of the others were the meeting to go fishing. In the last one, the hour for "at dawn" was missing.

**The journal,** tried in the game on December 29 with two made-up stories, first under Miscellaneous and then as normal quests

- **Normal quests:** both were in the list with the other quests, with the right name and three lines each. A script can give a quest its name while the game runs.
- **Tracking:** one story can be tracked without the other, and its arrows lead only to its own people. They found all six, in Whiterun and in Riften, although none of them were near the player.
- **Skyrim's own notice** was easy to see, with the right name.
- **The next step** showed the right people, and the story stayed selected.
- **A line that is ticked off** stays in the list. Under Miscellaneous, it disappeared.
- **Turned off,** both stories were gone. Turned on again, both were back, but nobody was ticked off any more. So Mantella now does that again.
- **The end:** Skyrim showed a notice, and the quest was with the completed ones.
- **The text:** a script can put it into the journal and change it later. The journal showed all of it, also with 616 letters.
- **The order:** the line that is added last is at the top.
- **Not selected by itself:** a new story, as a normal quest, was only selected once the player did it.

**Not tried yet:** more models, long lists of memories, agreed days in the game, and the journal with real stories. What is left to try is in [world-stories-next-doc.md](world-stories-next-doc.md#what-still-has-to-be-tested).

## The settings

The first two are on the World tab. The other two are in Mantella's menu in the game, on a page of their own, World Stories/Events, so they work at once. World Events have no settings there, and the page says that everything else is on the World tab. There is no switch for involving the player: whoever turns on World Stories gets all of it.

| Setting | At the start | What it does |
| --- | --- | --- |
| Days a Story Waits for You | 1 | If you do not come within this many days of 24 hours, the story goes on without you. With 0, it waits until you come. It does not count for people who agreed on a day: they wait that whole day, or 3 hours if they also agreed on an hour. Whoever already has a saved value keeps it, such as the 3 days from before. |
| Longest Time Between Steps | 5 | Also the limit for how long a story waits for a meeting on an agreed day, counted from the day on which the step was due at first. |
| Show Story Messages | On | Shows a message every ten seconds while somebody in a story wants to talk to you or is waiting for you. |
| Show Stories in the Journal | On | Every running story is a quest in your journal, with a line for each of its people. |

## The order in which we build it

1. **Try the prompts without the game.** This is done with Gemini Helium (see "What the tests have shown, and what is still open"). After a change of the prompts, the same questions count again: do friends of the player only involve them when they have a reason, and do strangers leave them out? Does the judge name the right people, and nobody without a reason? Is an agreement always noticed, also in a long list of memories? Does somebody wait if the player has to be present, and nobody if the player would only be useful? Does nobody wait after a hint, after a meeting that took place, or after one that the player missed?
2. **Case 1, with people who are nearby.** This is built. The new part of the judge's answer, the message with its switch, the World tab, and the person walking up. This uses what NPC Initiative already does.
3. **A small test add-on,** which the player runs once in the game. It answers the questions below. This is done.
4. **The action MeetAt,** described below: finding places by their name, bringing people there, keeping them there, putting them back, and the line in the journal. With this, people in case 1 also come from the other end of the town. This is built.
5. **Case 2:** the question before a step, the waiting, and the message. It uses what was built for MeetAt. This is built.
6. **Meetings on an agreed day and hour,** 24 hours of waiting, and MeetAt without an hour. This is built, on December 30, 2026.
7. **The stories in the journal.** First tried in the game with a small test add-on. This is built, on December 30, 2026.

**Why MeetAt comes before case 2:** both need the same difficult parts, and MeetAt is much easier to try. The player agrees on a meeting, goes there, and sees whether the person comes. With case 2, they would first need a story in which they agree to something.

**What the test add-on has to answer:**

- Can people still be brought after the player has traveled far away, saved and loaded?
- How many people can be brought in a new playthrough, in which the player has hardly been anywhere?
- Can somebody be put near the player while they are in another building or another town, and do they walk up from there?
- Do they stand next to each other in a place that is easy to see, not in the door and not inside a table or a wall, and do they stay there?
- Do they go back to their normal day afterwards, also if the player saves or leaves in the middle?
- Does the line in the journal show the right name, and does the arrow point to the right place?
- Does Mantella find the right building by its name, also those from mods?

**What it has shown,** on December 28, 2026, in two runs with the same results:

- **Bringing people works.** Orgnar, Mjoll and Farengar, who live in three different towns, were in a shop, in a place from a mod and in the Bannered Mare within a third of a second.
- **They stand well.** They were next to each other, not in the door and not inside of anything, and stayed near their spots. This was still so after the player had been away and had come back, and after saving and loading.
- **Walking up works.** Somebody put 14 meters away, where the player was not looking, was there after 6 seconds inside and 13 seconds outside.
- **The journal works in both ways.** The name of an alias in the text and the text written by the plugin both showed the person and the place, and the arrow led there. MeetAt lets the plugin write the text, because many places from mods could not be named with an alias. The text is written again after every load.
- **Letting them go works, but the way home is long.** All three went on with their usual routine at once. But three hours later they were still in Whiterun, also Orgnar, who works in Riverwood all day. So whoever was brought is put back to where they were, once the player has left.
- **768 of the 1302 people on Mantella's list could be found.** 318 of the others are not in this game, for example because they come from a mod that is not installed. 216 exist, but the game has not created them yet. Many of these live on Solstheim, or are guards and other people without a fixed place.
- **The game listed 939 places.** 31 names are used more than once, and 18 places have an empty name.

**What it has not tried:** closing the game and starting it again, a whole meeting of three hours, a place full of people, and people with a busy day or in the middle of a quest.

## MeetAt: an action to meet somebody at a place and a time

This is useful without any story. The player says to Hulda: "Meet me at the Bannered Mare tomorrow at eight." With a new action, **MeetAt**, she is really there, waits for three hours, and knows why they are meeting. If the player does not come, she knows it at their next conversation, and remembers it from then on.

- It works for everybody, with or without a story, and also while World Stories is off.
- Like TravelTo, it is off at the start and needs Advanced Actions, because the action has to carry a place and a time.
- A note in the game shows what was understood: "Hulda will meet you at the Bannered Mare tomorrow at 8 PM."
- A line in the journal says when and where, such as "Meet Hulda at the Bannered Mare on the 19th of Last Seed at 8 PM", with an arrow to the door.
- **They don't have to agree on an hour.** If the player only says "tomorrow", Hulda is there the whole day, until midnight. The note and the journal then leave the hour out. If the meeting is today, she waits from now on.
- A new time replaces the old one. The action CancelTravel also calls off a meeting, but only the one with the person who uses it.
- If the place is unknown, the time is over, or there are twelve meetings already, nothing is agreed on. A note says who cannot come, where and why, and the person knows it too and can propose something else.
- If the person is in a story, the story does not go on before the meeting. The only exception is a meeting that is too far away: later than Longest Time Between Steps, counted from the day on which the next step was due at first. Then the story goes on in the meantime, and the meeting still takes place. If the player does not come, the next step is written without the question, and the request says that the person waited in vain, as in case 2.
- If this person already waits somewhere because of a story, the meeting they agreed on themselves takes the place of it. The message and the journal line of the old place disappear. After the meeting, Mantella asks again whether somebody waits.

**What happens at the meeting:**

- **The player comes in during these three hours,** or on that day if there is no hour: she already stands near the door. If the player has been there since before, she comes in through the door.
- **She lives there:** she stands near the door too when the player comes in. If the player has been there since before, she walks over. If she does not get there within about 20 seconds, she is put there.
- **The player walks up to her and talks to her.** She knows that they agreed to meet, and why. The line in the journal is gone.
- **The player leaves the building:** she is put back to where she was before, unless she now travels with the player.
- **The player leaves without having talked to her, and returns in time:** she is there again.
- **The player does not come, or does not talk to her:** a note says "Hulda waited for you at the Bannered Mare." At their next conversation, she knows that she waited in vain.
- **She is fighting or in the middle of a scene of a quest:** she comes a little later if she can. If she never could, she does not think that she waited.
- **She already travels with the player:** she is not brought, because she comes along anyway.
- **She dies:** there is no meeting any more.
- **The player loads an older save:** everything is as it was in that save, because the game itself remembers the meeting.

Case 2 uses the same way to find places by their name, and to bring people there and keep them there.

## The texts of the prompts

These are the texts that come with Mantella. They say what is allowed in broad words and give no examples, because a language model copies every idea it is given.

Each prompt is followed by its answer format, which Mantella sends as a message of its own after the prompt. Both can be edited on the Prompts tab. How that works is in [world-stories-doc.md](world-stories-doc.md#the-prompts). `{language}` is the language in which the texts are written.

**The prompt for a new story** has two lines about the player at the end of "Who Takes Part". The first one is left out if the player has written an idea, because the idea can be about them. The conditions `player_idea`, `people_selected` and `only_selected_people` belong to [Your Idea](world-stories-doc.md#your-idea-starting-a-story-or-an-event-of-your-own). This is the whole prompt:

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
- You may also use people who are not on that list, if they fit better. They must be people who really exist in Skyrim. Never invent a person. Write their names as they are displayed in the game.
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

**The answer format for a new story.** With an idea, it does not mention any drives:

```text
## Answer Format
Answer with one JSON object and nothing else. The text in each field below only explains what belongs there. Fill in every field with your own answer instead. Do not use double quotation marks inside the texts; use single quotation marks instead if needed. Write the texts in {language}. Leave the names of the {if player_idea}fields and the people{else}fields, the people and the drives{end if} exactly as they are given.

{"stories": [
{if player_idea}
 {"just_happened": "the one particular event that has just happened, and with which the story begins",
{else}
 {"drive": "the drive of this story",
  "just_happened": "the one particular event that has just happened, and with which the story begins",
{end if}
  "goal": "something specific that the main person can clearly achieve or fail to achieve",
  "reason": "why the main person wants it, from their own life or their own motivation",
  "loses_if_fails": "what is personally at stake for the main person",
  "obstacle": "the real obstacle or conflict that makes the goal hard to get",
  "why_no_easy_way_out": "the simplest solution that common sense suggests, and why it does not work here",
  "others": [
   {"name": "the name as given",
    "wants": "something this person wants for themselves, which would matter to them even without the main person",
    "part_in_story": "this person's real reason to be involved, how they come to deal with the main person, and what they already know about the matter"}],
  "first_step": "the main person's first attempt to reach the goal, which happens today: where it happens, what happens, and the result, told in full",
  "title": "a few words"},
 {if player_idea}the second story{else}the story for the second drive{end if}, with the same fields,
 {if player_idea}the third story{else}the story for the third drive{end if}, with the same fields]}
```

When the judge has picked a story, it also says who wants to talk to the player after the first step. The question before a step is not asked, because there is no story yet that could need the player, or in which they could have agreed to anything.

It says that this is the player's character, because the AI only sees a name otherwise, and could take them for anybody in Skyrim.

**The prompt for the next step** has two lines about the player at the end of "Who Takes Part". The second one is there because otherwise nobody thinks of telling the player about something they have to be at. The story and what has happened so far come after all the instructions, together with the people. This is the whole prompt:

<details>
<summary>Next step: the prompt</summary>

```text
## Core Task
- You are continuing a story that takes place in Skyrim.
- Write three different versions of the next step of the story. Each version is one event that follows from what has happened so far. The versions are alternatives to each other: only one of them will be used, and none of them knows about the others. The events themselves must be different, not only the way they are told.

## Who Takes Part
- Take as many people as this step needs. Not everybody from the story has to take part. Don't put a character in the scene unless they actively do something.
- Bring in new people only if this step needs them. Under "Other People that might get involved" are some who live in the same region. Use those who fit, and leave the others out.
- You may also use people who are not on that list, if they fit better. They must be people who really exist in Skyrim. Never invent a person. Write their names as they are displayed in the game.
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
- Keep in mind what is new under "Since the Last Step", if any, and don't contradict it.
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
Answer with one JSON object and nothing else. The text in each field below only explains what belongs there. Fill in every field with your own answer instead. Do not use double quotation marks inside the texts; use single quotation marks instead if needed. Write the texts in {language}. Leave the names of the fields and the people exactly as they are given. For story_status, write one of the two given answers in English.

{"versions": [
 {"why_now": "what happened earlier that causes this step, who acts because of it, and what they hope to gain",
  "what_happens": "this step: where it happens, what happens, and the result, told in full",
  "story_status": "goes on, or ends",
  "people": ["the name, as given, of everybody who takes part in this step or learns something from it"]},
 the second version, with the same fields,
 the third version, with the same fields]}
```

**The prompt of the judge** has two lines about the player in "Fix the Version You Picked". It is the same for a new story and for a next step. The condition `new_story` is only true for a new story, because later steps have no field `just_happened`. The condition `player_idea` can only be true for a new story as well. The part about the idea comes right after "Core Task", so that the judge does not change the direction by accident. This is the whole prompt:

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
- For everybody who took part in the fixed version you picked or learned something from it, write what they experienced from their pov, in the third person and with names. This is a whole paragraph, like a factual summary of what happened. If they would keep it to themselves, say so.
{if new_story}
- Begin with everything just_happened says, as far as this person was there or knows about it.
{end if}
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

**The answer format of the judge** has the field `wants_to_talk_to_player` at the end:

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
   "text": "what this person experienced from their pov, in the third person and with names, as a whole paragraph{if new_story}. Begin with everything just_happened says, as far as this person was there or knows about it{end if}"}],
 "days_until_next_step": "a whole number from {shortest} to {longest}: how many days after this step the next one happens. Leave it empty if the story ends with this step",
 "wants_to_talk_to_player": [
   {"name": "empty by default. Only the name, as given, of somebody who has a real reason of their own to talk to {player_name} in private after this step and before the next step, whatever it is",
    "reason": "what this person wants to tell or ask {player_name}, and why. Leave it empty if the name above is empty"}]}
```

**The question before a step** is a prompt of its own, called Who Waits for You on the Prompts tab. It is also used when Mantella asks once more after the last step. The condition `story_is_over` is only true then. `{this_day}` is always the current day:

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

**The answer format of the question before a step** is the same after the last step. It begins like the others:

```text
## Answer Format
Answer with one JSON object and nothing else. The text in each field below only explains what belongs there. Fill in every field with your own answer instead. Do not use double quotation marks inside the texts; use single quotation marks instead if needed. Write the texts in {language}. Leave the names of the fields, the people and the places exactly as they are given.

{"waits_for_player": [
  {"name": "empty by default. Only the name, as given, of a character who is waiting for or scheduled to meet {player_name}. Each of these characters gets an entry of their own",
   "reason": "why this character is waiting for or meeting {player_name}. Leave it empty if the name above is empty",
   "how_the_day_was_counted": "Set to null if this character did not agree with {player_name} on a meeting day. Otherwise, show step by step how you calculated the meeting day: the day they talked, the timing they agreed on, any later changes, and the resulting final day.",
   "meeting_day": "null by default. If this character agreed with {player_name} on a day to meet, write that day. Today is Day {this_day}",
   "meeting_hour": "null by default. If they also agreed on an hour, write it, from 0 to 23",
   "waiting_place": "null, or the place where this character will wait, exactly as it is written in the list of places"}]}
```

The list is built like `memories` in the answer of the judge. In the normal case, the name and the reason are empty, and the fields say so, so that the AI does not think that there has to be a name.

**How Mantella reads them.** Every name, reason and place has a field of its own, so nothing has to be taken apart:

| Field | What Mantella does with it |
| --- | --- |
| `wants_to_talk_to_player` is empty, `null` or missing | Nothing. This is the normal case. |
| `waits_for_player` is empty, `null` or missing | Writes the next step right away. This is the normal case. |
| `wants_to_talk_to_player` | Finds these people in the game, in the same way as the names in `people` today. They walk up to the player, one at a time. |
| `waits_for_player` | Finds these people in the same way. The story waits, and their names are in the message. |
| `reason` | Saves it with the name. It is used in the conversation and on the World tab. Without a name, it is ignored. |
| `how_the_day_was_counted` | Nothing. It only makes the AI count before it writes the day. The log shows it. It can be deleted from the answer format. |
| `meeting_day` | Decides whether they wait now or later, see "When they wait, and for how long". Without a day, they wait now. |
| `meeting_hour` | They wait for 3 hours from then. Without an hour, they wait for the whole day. It is ignored without a day. Neither of the two is ever a reason to reject the answer. |
| `waiting_place` | Finds the place with this name in the game. This is where this person is brought. Without a place, or with one that the game doesn't know, they wait wherever they are. |

**Why there is a reason:** the memory only says what happened, and not what this person wants from the player now.

From the example with Jon, Mantella receives this:

```json
{"waits_for_player": [
  {"name": "Jon Battle-Born",
   "reason": "Jon wants to face Idolaf, and Ado agreed to be there",
   "how_the_day_was_counted": null,
   "meeting_day": null,
   "meeting_hour": null,
   "waiting_place": "The Bannered Mare"}]}
```

And it makes this message from it: "Jon Battle-Born is waiting for you at The Bannered Mare."

The prompts and the answer formats are always the same. If the add-on is too old, Mantella ignores who wants to talk to the player, and does not ask the question before a step.

Once somebody who wanted to talk to the player has done so, or somebody who waited has met them, a line follows the step in the list of everything that has happened. The next steps, the judge and the question before a step all get it. It is there with and without conversation summaries. An ordinary talk does not get one:

```text
Afterwards: {name} waited for {player_name} at The Bannered Mare, and they met and talked on Day 54.
Afterwards: {name} wanted to talk to {player_name}, and they talked on Day 54.
```

**In the conversation,** the prompt does not change. Mantella adds an event at the start, like the events that say who is in combat or what time it is:

```text
{name} wants to talk to {player_name}. Reason: {reason}
{name} is waiting here for {player_name}. Reason: {reason}
{name} and {others} are waiting here for {player_name}. The reason of {name}: {reason}
```

A second line follows in all three cases:

```text
What {name} remembers of it: {memory}
```

`{reason}` is what the answer says about this person. `{memory}` is what they remember of the last step, word for word as the judge wrote it. Without it, the AI would not know which of the many memories is meant.

The first one is for case 1, the second for case 2, and the third for case 2 if several people are waiting. If somebody could not be brought there, "{name} did not come." follows before the reason. If the player meets one of them somewhere else, it says where they wait instead: "{name} is waiting for {player_name} at The Bannered Mare."

**In the prompt for conversation summaries,** one rule is added: always keep promises, and plans to meet. This also helps in conversations that have nothing to do with a story.

## For developers

The structure of World Stories is in the developer section of [world-stories-doc.md](world-stories-doc.md#for-developers).

### Case 1, as it is built

**In Mantella**

- **What is saved.** `StoryStep` in `src/world_stories/story.py` has a list of `WantsToTalk`: the person, the reason, and the day on which they have talked. `Story.who_wants_to_talk()` says who still wants to. Only the newest step that has happened counts, and nobody does while steps written ahead are waiting. `Record.go_back_to()` forgets a talk from after the loaded save.
- **The judge's answer.** `story_checker.py` reads `wants_to_talk_to_player`, and accepts every way to say nobody. An unknown name is dropped, and never a reason to reject the answer. Only `StoryJudge` gets the new field and the name of the player, so the requests of World Events are the same as before.
- **Who has talked.** `player_talks.py` tells the conversation about the people in it (`tell()`), each of them once, and ticks off whoever was in it for long enough for a summary (`conversation_ended()`), whether or not one was saved. `Conversation.talked_with` names these people, also if a conversation is saved in several parts. The limit is `FEWEST_MESSAGES` in `summaries.py`. `have_talked_texts()` writes the line after a step from what was ticked off. If several people waited and only some of them talked to the player, nobody waits any more, but the line names only those who talked (`Waiter.has_talked`).
- **Meetings the game takes care of** (an agreed day, or MeetAt). The game ends them as soon as the two talk at that place and time, and its next request for news no longer has them. The game mostly says so just before Mantella hears of the conversation. `PlayerTalks.meetings_changed()` therefore keeps these until a conversation with that person is over, and `Record.note_meeting()` then saves that they have met. What ended more than `LONGEST_START` seconds before a conversation has nothing to do with it. A talk before the hour does not end the meeting, so it does not count. The day is only compared at the end, as the game says that a new day has begun a few minutes after midnight. Once a save was loaded, nothing from before it counts (`save_was_loaded()`), and neither does what is missing in the first request after it (without the ID of any news): the meeting may not have been agreed on yet in that save.
- **An older save.** If they talk after one was loaded, `StoryKeeper.has_talked()` has the later steps written anew. `forget_what_changed()` only notices a conversation with a summary.
- **The event in the conversation** has a place of its own (`story_events` in `context.py` and `UserMessage`), like the lines people have heard. Max Count Events and Ignored In-Game Events don't drop it, and it is left out of the summary.
- **What the game hears.** `game_news.py` makes the finished messages and the list of who can come. The game has one request open all the time while World Stories is on (`__wait_for_world_stories_news()` in `mantella_route.py`). Mantella answers it when the news are no longer the ones the game has, which every request names by their ID. It looks again after every saved change and every changed setting, never at intervals, and the request holds up no other one. A newer request ends the older one.
- **Older add-ons.** The daily message says whether the add-on can do both cases (`world_stories_can_come_and_wait`). If it doesn't, nobody is saved with a step. `why_nobody_comes()` in `world_stories.py` has the text for the World tab.
- **Since the last step.** `since_last_step_text()` in `story_texts.py` writes the line and the new memories, under a heading of its own in the variable `{changes}`. The judge gets it through `story_so_far_text()`, with one more # in front of each heading.
- **Which memories are new.** `StoryStep.known_until` is the real time at which a step was asked for. For a story from before this was saved, it is the time at which the step was added to the memories (`last_known`). `StoryBios` in `story_context.py` compares it with the `ts=` line of each memory. What people remember of the steps of this story is never new. `new_memories()` returns the new ones, and `describe_without_new()` the bio with the others.
- **Each memory is sent once.** If the player's own prompt has no `{changes}`, or for the judge no `{story_so_far}`, the new memories stay with the bios (`StoryRequest.has()`). The question who waits for the player also gets all memories with the bios.

**In the add-on**

- **`MantellaListenerScript.psc`** asks for news after the daily message, which is also sent when a save loads, and again after each answer. Each request has a number, so the answer to one from before a save was loaded is ignored. `ShowStoryMessage()` runs on every second tick of five seconds. `LookWhoComesOnArrival()` looks for somebody on arrival, before NPC Initiative does, and `OnUpdate()` does it once when somebody new wants to talk. Both only do so if somebody wants to come. `StartApproach()` starts the conversation for NPC Initiative and for stories.
- **`MantellaQuestChecks.dll` 1.2.0** has `FindWhoCanCome()`. It returns the people themselves who live in the town, city or village the player is in, are within the distance, and don't follow the player, in one call. The place where somebody lives is that of `GetEditorLocation()`.
- **Show Story Messages** is saved the other way round (`hideStoryMessages` in `MantellaRepository.psc`). So it is on in every save from before without a new version of the menu.
- **The page World Stories/Events** of the menu is `MantellaMCM_WorldSettings.psc`. `OnConfigOpen()` in `MantellaMCM.psc` adds it to a save from before, as soon as the menu is opened.

**The test in the game** is `tests/ingame/story_player/story_player_ingame.py` in Mantella, together with `MantellaStoryTest.psc`. It says at its top how it works.

**The test add-on** is in the folder `MeetingTest`, with a script of its own that builds it (`build-meeting-test.ps1`). It is never part of Mantella. `startquest MantellaMeetingTest` in the console starts it, and `startquest MantellaMeetingTestNew` only counts how many people can be brought in a new playthrough. The results are in `MantellaMeetingTest_results.txt` in `SKSE\Plugins\StorageUtilData`. It needs `MantellaQuestChecks.dll` 1.3.0, which has everything that finds people, places and spots to stand at (`places.cpp`, `ground.cpp`). The spots come from the ground where the game lets people walk. Tried with the data of `Skyrim.esm`, without the game, there is room for three people in 534 of 544 places.

### MeetAt and people from the whole town, as they are built

**In Mantella**

- **The action** is `data/actions/meet_at.json`. It is off at the start (`OFF_BY_DEFAULT` in `action_definitions.py`), and left out where nothing may involve the player (`INVOLVE_PLAYER` in `action_rules.py`).
- **The place.** `resolve_to_id: "place"` lets `function_manager.py` look up the name with `Places.find()` in `src/world_stories/places.py`. Capital letters, punctuation and a "The" at the beginning don't matter. With the same name twice, the one in the town the player is in wins, then the one in their hold, then one that is in a town at all. The action is always sent to the game, also with an unknown place, so that the game can say why nothing was agreed on.
- **The list of places** comes from the game. The reply to the daily message asks for it if it is missing and either MeetAt is ticked somewhere, also while World Stories is off, or people in stories can wait for the player. It is kept until Mantella is closed.
- **If somebody agrees on a meeting before the list is there,** such as when MeetAt was ticked after the save was loaded, the game gets `places_missing` with the action. `AskForPlace()` in `MantellaMeetings.psc` sends the list together with the name of the place and a number. Mantella looks the place up and answers with the same number (`world_stories_places()` in `game_manager.py`), and the game goes on with the meeting. So the player only asks once. If no answer comes within ten seconds, a note says so.

**In the add-on**

- **`MantellaMeetings.psc`** is the only script that knows how a meeting works. There is room for twelve people, those of case 2 included. What was agreed on and whether somebody stands at the place are kept apart, because they go on standing there after the talk.
- **When it looks.** `Look()` runs after a loading screen, and when a meeting begins or is over (`RegisterForSingleUpdateGameTime()`). Only if somebody could not come at that moment, or is still walking to their spot, does it look again ten seconds later. Without a meeting, it listens to no menu and has no timer.
- **Getting to the spot.** Within five seconds after a loading screen, `Bring()` puts everybody right on their spot. Later, they walk, and `MakeSureTheyArrive()` puts whoever is still more than 150 units away there after 15 seconds, at the next look. In the test in the game, Hulda had the right package and the way to her spot, but stayed in the middle of the room for 40 seconds. What held her up is not known. In the second test, she still did not walk there, and was put on her spot as intended.
- **`Mantella.esp`** has a new quest (`MantellaMeetings`) with aliases for people, markers and doors, twelve lines for the journal, and twelve packages that keep somebody standing at their marker. They were added to the file byte by byte, and the rest of the file stayed as it was. So the four packages that Spriggit damages are not touched.
- **What the person knows** is told with ordinary in-game events, right when they join a conversation with the player. So Ignored In-Game Events and Max Count Events can leave them out.
- **People from the whole town.** `StartStoryVisit()` in `MantellaListenerScript.psc` asks `FindWhoCanCome()` without a distance. `PutNearPlayer()` puts whoever is far away at the spot from `FindHiddenSpot()`. An older `MantellaQuestChecks.dll` still brings those within 30 meters.

**The test in the game** is `MantellaMeetTest.psc`. `setpqv MantellaQuest storyTestRun 3` in the console starts it. It takes about four minutes, needs no Mantella window, makes a save of its own called `mpm_middle` and loads it. It shows a message at the end, and writes the results to `MantellaMeetTest_results.txt` in `SKSE\Plugins\StorageUtilData`. `test_story_meetings.py` in Mantella plays this script in its made-up game first, also with mistakes put into `MantellaMeetings.psc` on purpose, which it has to notice.

### Case 2, as it is built

**In Mantella**

- **What is saved.** `StoryStep` has a list of `WaitsForPlayer`, one for each place and time: who waits and why, the place, the day it began, whether they agreed on that day and at which hour, the day the game heard of it, and how it ended (talked, not come, skipped, person gone, not possible, meeting instead, travels with the player). All that come from the same answer have the same `round`. A step can have several rounds, as people can wait again after a talk. Rewinding, writing again and deleting need no code of their own, because it all belongs to the step. An older save hides a waiting that began later, or opens one again that ended later, and both come back on their day (`Record.go_back_to()`).
- **The question** is `WaitingQuestion` in `story_waiting.py`, with the client of the judge. `world_stories.py` asks it before `write_step()`, and writes nothing if somebody waits. If the question fails, the step is not written either, and Mantella tries again like after any other failed request.
- **When it is asked.** Not before the first step, not with the buttons that write a step before another one, and not after a waiting that ended without the player. After the last step, it waits until no meeting with somebody in the story is open. After a talk, the day of the next step is drawn again, and the question is asked again on that day.
- **Who is in the question.** The people of the story with their bios and memories. Whoever is dead or not in the game is left out, because they cannot wait. So is somebody who has become part of another story, which can happen if the question after the last step comes late.
- **The answer** is rejected only if it names somebody who is not in the question. `null`, an empty list, an empty text, and texts such as "none" and "nobody" all mean nobody. A name without a reason is accepted, and an unknown place too.
- **When the waiting is over without the player** is decided in `why_nobody_waits_any_more()`. The time begins when the game's next request for news names the news with the waiting in it (`request_for_news()`). See "The agreed day and hour".
- **Followers.** `Waiting.at_place` in `player_talks.py` is who waits without those who travel with the player. `make_news()` adds the others to the message about who wants to talk, and the conversation is told the same. `how_waiting_ends()` notes who traveled with the player at the end (`Waiter.was_with_player`), so only the others have waited in vain.
- **After the last step.** `asks_who_waits` is saved with the last step until the question is answered, so it is asked again after a failed request, and also as long as an agreed day is still to come.
- **Who has talked.** `PlayerTalks` handles both cases. The game says in which building the player is if somebody waits there (`storyPlaceHere` in `MantellaRepository.psc`), so Mantella knows whether a conversation takes place where they wait.
- **What the next request says.** Who waited in vain has it among their new memories. If they don't remember it, `since_last_step_text()` writes a line (`__waited_but_not_in()` in `story_teller.py`). In later requests, `steps_text()` adds it after the step it followed.
- **MeetAt.** The game sends everything that was agreed on with each request for news. `use_meetings()` compares it with the last list, and `is_due()` waits for meetings with people from the story. Only a missed one is saved with the step. If one of the people who wait has agreed on a meeting, the waiting ends (`MEETING_INSTEAD`).

**In the add-on**

- **One request for both.** The answer to the open request (see case 1) also has the lists of who waits, with the ID of the place and the line for the journal. An empty ID means that nobody is brought anywhere: the arrow then leads to the person.
- **`MantellaMeetings.psc`** takes these lists with `TakeStoryPeople()`, and `WaitForStoryPeople()` begins and ends the meetings after each answer. Mantella decides who waits, and the game counts the time.
- **What the game answers.** The next request says for each person "brought", "missing", "over", or "at" and the place where they are. Mantella uses it for the message, and for the place if nobody can be brought (`use_answers()`). Whoever is missing is looked for again with every request.
- **Changes in between.** If a meeting was agreed on or is over, or somebody who waits has died, `TellAboutChange()` makes the game send its request again at once.
- **The names of the holds** come with the list of places, because the question only gets the places of the story's hold, and a game that is not in English has other names for them.
- **No additional load.** Nothing is looked at in intervals, and there is no new timer. One request stays open, as in case 1.

**The test in the game** is run 5 of `MantellaMeetTest.psc` (`setpqv MantellaQuest storyTestRun 5`). It takes about a minute and has nine checks. It sends the news itself, so Mantella must not be running. `test_story_meetings.py` plays it first, like the other run.

**The test of a whole story that waits** is `MantellaStoryWaitTest.psc`, together with the command `waiting` of `story_player_ingame.py` (`bat mpw` in the game). Mantella runs, and only the answers of the AI are made up. It takes about four minutes and has fourteen checks in the game and seven in what was sent. The player comes and talks to one of two people, agrees with one of them on a meeting somewhere else, and at last doesn't come, while one of the two travels with the player. `test_story_player_ingame_driver.py` plays it first, with the real scripts and the real web server of Mantella.

### The agreed day and hour, as they are built

**In Mantella**

- **The answer.** `read_waiting()` in `story_waiting.py` makes a `WaitingAnswer` for each person: reason, place, day and hour. The day and the hour are also read from texts such as "Day 54" and "8 PM", and never make an answer unusable. `how_the_day_was_counted` is only logged, so it is not among the fields that the answer format needs.
- **Who waits now.** `WaitingQuestion.ask()` returns `WhoWaits`. Everybody whose time has come, or who has no day, is in a `WaitsForPlayer`, one for each place and hour. The others are saved with the newest step as `AgreedDay`, and `Story.move_next_step()` moves `next_step_day` to the earliest of their days. On that day, the question is asked again.
- **The limit.** `StoryStep.due_day` keeps the day on which the next step was due before it was moved, and `Story.first_due_day()` returns it. The limit is `world_stories_days_longest` after it. `moved_day` says when it was moved, so an older save from before that day gets the old day back.
- **Several meetings one after the other.** As long as an agreed day is still to come, `next_step_day` is never later than it, also after a kept or a missed meeting (`end_waiting()`, `use_meetings()`).
- **Meetings from MeetAt.** `Record.meeting_before_next_step()` has the same limit. The game sends the day of each meeting in a list of its own (`KEY_WORLDSTORIES_MEETINGDAYS`). An older add-on doesn't, and the story then waits for every meeting. Whoever has a meeting is left out of the answer to the question, because the game already takes care of them.
- **24 hours.** Mantella only knows the day, so the game counts. The news say how many days people wait (`GameNews.days_waits`). When their time is over, the game says "over" in its next request, and `over_day` keeps it. Mantella then ends the waiting and does the rest of the day's check at once, so the next step does not have to wait until midnight. If the game says nothing, such as for somebody it cannot find or with an older add-on, `why_nobody_waits_any_more()` ends it by the day.
- **The memory of having waited in vain.** `Record.end_waiting()` makes it after every step. The mark in the memory file has a third number, such as `[Story 7, Step 2, Waiting 1]`, because two meetings can be missed after the same step (`WaitingEnd.key()`). After the last step, saves from before have the mark of a step that never existed, and Mantella still reads it.

**In the add-on**

- **On the agreed day,** the news name the day, the hour, the name of the place and the reason. `WaitForStory()` in `MantellaMeetings.psc` makes a meeting of it, as if they had just agreed on it with MeetAt. From then on, it is in the game's list of meetings, and takes the place of the waiting (`MEETING_INSTEAD`). So only one part of the program knows how long a meeting takes.
- **Bards.** `StopPerforming()` in `MantellaActorChecks.psc` calls `StopAllSongs()` of the game's own quest BardSongs. If only the scene is stopped, the game begins the next song at once. The game lets a bard begin a moment after the player has come in, so `MakeSureTheyArrive()` looks at them once more. `AddActors()` in `MantellaConversation.psc` does the same for every bard who joins a conversation.
- **Called off.** Mantella says with the news which of these meetings still count (`story_meetings()` in `game_news.py`, `KEY_WORLDSTORIES_STORYMEETINGS`). `IsCalledOffByStory()` finds the others, and the script closes them, such as after the story was deleted, rewound or written again, or when World Stories is turned off. If the player is with these people at that moment, they stay until the player leaves. Meetings from MeetAt are never called off. A missed one counts until these people have talked, so they can still say that they waited, unless the step no longer exists.
- **After an error in Mantella,** or while it is still loading, the answer has no news number. The game then keeps everything as it is: whoever waits, the meetings, and the journal with its ticks. It asks again with the next daily message or the next change.
- **Without a place,** the building where this person is counts. If they are outdoors, they wait where they are, and the game counts their time like the 24 hours.
- **The time** of people from stories is in `_ends`, which is in the save. `PlanNextLook()` wakes the script when it is over, also for people without a place.
- **MeetAt without an hour.** `hour` is not in `required` in `meet_at.json`. In `OnMeetAt()`, the meeting then begins with the day (or now, if it is today) and ends at midnight. An hour that makes no sense is still refused.

### The stories in the journal, as they are built

**In Mantella**

- **What is sent.** `make_journal()` in `story_journal.py` lists all running stories, and those that ended in the last thirty days, with number, step, title, text and people. It is part of `GameNews`, with keys of its own (`KEY_WORLDSTORIES_JOURNAL...`), which an older add-on ignores. The list is always the whole one, so the game removes whatever is no longer in it, such as a story that was deleted or rewound. It is also sent if nobody needs the player.
- **The text** is `why_now` of the newest step whose day has come, and `just_happened` of the story for the first step.
- **The step** is a short text that changes with each new step. With the same one, there is no second notice, and nothing is selected or ticked off anew.
- **Who took part.** A step has no list of them. For the first step, it is the main person and `others`. For a later one, it is everybody in `memories`, who may also only have heard of it. The main person is always the first.

**In the add-on**

- **One quest for each story.** The journal selects a whole quest, and not a single line of it. So `Mantella.esp` has fifty quests of the type Side Quest (8), each with eight objectives, eight aliases for people and one for the text. They have no script. The script `MantellaStoryJournal.psc` is on one more quest, which always runs and is never seen, like `MantellaMeetings`. A quest of a story only runs while it has a story in the journal.
- **The esp.** The quests were added byte by byte, like `MantellaMeetings`, so the four packages that Spriggit damages are not touched.
- **The title** is the name of the quest, set with `SetName()` of SKSE before the first line is shown, because of Skyrim's notice.
- **The text.** The journal shows the text of the quest's newest stage. In the esp, this is only `<Alias=Text>`, which the game replaces with the name of the thing in this alias. So `Mantella.esp` also has fifty things that are never seen (`MISC`, without a model). The script sets the text with `SetName()` on the kind of thing, puts one of them into the alias, and then sets the stage. With `SetDisplayName()` on the single thing, the journal did not show the text. If a story has no text, the name is a single space.
- **Titles, texts and lines are not kept in saves,** so `WriteAgain()` writes them again after every load.
- **The order.** The journal puts the line that was shown last at the top. So `Show()` goes from the last person to the first, and shows everything above a new line once more.
- **Not selected by itself.** The script never calls `SetActive(true)` for a new story. It only puts back what `IsActive()` said before the lines were hidden, after a later step or when the switch is turned on again.
- **The end.** `CompleteQuest()` moves the quest to the completed ones. If no other quest is free, the one that was completed first is used again after `Stop()` and `Reset()`.
- **The switch** is `hideStoryQuests` in `MantellaRepository.psc`, stored the other way round like `hideStoryMessages`, so it is on in existing saves too. A change calls `OnSwitched()`, which does the rest with `RegisterForSingleUpdate()`, as this only runs once the menu is closed. With the switch off, the quests of running stories are stopped and reset. The script keeps taking the news, and remembers who is ticked off and which stories were selected.
- **Somebody the player is about to meet** keeps their line in the story. The script knows nothing about meetings: the line for the meeting is in the quest of `MantellaMeetings`.
- **Ticked off** with `SetObjectiveCompleted()` as soon as a conversation with this person begins.
- **Nothing on a timer.** The lines only change when news arrive, a save is loaded, somebody joins a conversation, a meeting changes, or the switch is used.
- **Long arrays.** Fifty stories with eight people each are 400 entries, and an array that a script makes with `new` holds at most 128. The script makes them with `Utility.CreateFormArray()` and the like, from SKSE.
- **The test add-on** with the made-up stories is in the folder `JournalTest` of Mantella-Spell. It is never part of Mantella.

### Tests

With a made-up language model, as for World Stories. In `tests/world_stories`, those for case 1 are in `test_story_player_wants.py` and `test_story_news.py`, those for case 2 in `test_story_waiting.py`, those for places in `test_story_places.py`, and those for meetings in `test_story_meetings.py`. The last ones run the real `MantellaMeetings.psc`: `tests/papyrus.py` translates it into Python, and the game around it is made up. `test_story_waiting_in_game.py` puts this script and World Stories together, and passes the messages between them. Those for the agreed days are in `test_story_agreed_days.py`. For the journal, `test_story_journal_news.py` checks what is sent, `test_story_journal.py` runs the real `MantellaStoryJournal.psc` and checks that `Mantella.esp` has the quests, lines and things that the script expects, and `test_story_journal_in_game.py` puts both together. `tests/test_game_scripts.py` checks that both sides use the same key names. `test_story_random_play.py` plays whole games in random order, with older saves, talks, meetings that are missed, and the buttons. This is what they cover:

- **Case 1:** with and without somebody who wants to talk; World Stories turned off, and an older add-on; a talk with conversation summaries turned off, long enough and too short; after the last step; the next step before they have met, after which somebody still, somebody else or nobody wants to talk; an unknown name, which is dropped; several people from one step and from different stories, of whom only one has talked.
- **The question before a step:** asked before the second and every later step, and not before the first; not asked after the player did not come, after Go On Without Me, after somebody who was waiting is gone, with the three buttons, and with an older add-on; asked again after a talk, also with conversation summaries turned off, with nobody waiting and with somebody waiting once more; nothing is written while somebody waits; the request fails; several steps due on one day.
- **Case 2:** an unknown place; a list that is `null`, empty, missing, or the text "null"; an unknown name; a name without a reason, a reason without a name, and a name as plain text; somebody who wanted to talk and now waits; a place without a name; the time running out, also when many days are skipped at once, and when the game has not received who is waiting yet; the days set to 0; the button.
- **The agreed day and hour:** no day, today, a day that is over, one within the limit, exactly at it and after it; with an hour and without one; text and nonsense instead of a number; two people with different days, hours and places, also if the first meeting was missed or kept; asked again on the day, with somebody waiting, nobody, and a later day once more; the limit after having moved twice; the same after the last step; older saves from before and after the move; a MeetAt meeting within the limit and after it; the meeting is called off when its story is deleted, rewound or written again, and when World Stories is turned off, before it, during it and after it was missed, while meetings from MeetAt stay.
- **24 hours:** from the morning and from late in the evening, after loading a save, with 3 days, with 0, for somebody outdoors, and for somebody whom the game cannot find.
- **Having waited in vain:** the memory of it after every step, and gone after rewinding, writing the step again, deleting the story and loading an older save.
- **The journal:** one to nine people, two to fifty stories and one more; the next step with other people; the last step; steps written ahead; a new title and text, no text, and a very long one; deleted and rewound stories; loading saves; somebody dead or not found; somebody ticked off who is in the next step; somebody who waits for the player; the switch off and on, with a new step and an ending in the meantime; World Stories or summaries off; an error in Mantella, after which nothing changes; an older add-on.
- **After the last step:** somebody waits, wants to talk (named by the judge), both, or nobody; with both, a conversation away from the place first, and one at the place first; the player does not come, after which those who waited no longer want to talk, but somebody who did not wait still does; the last step written again; the request fails; a new story while somebody still waits.
- **Since the last step** (`test_story_new_memories.py`): the new memories of one and of several people, in the request of the writer and of the judge, each of them only once; from a talk with the player, a talk without the player, an event and another story; nothing new; older memories, quest news, and people who could join; a talk while a step is being written; who could not find the player and who waited in vain, also if this memory was deleted; a step written again, and Write to the End; shortened memories; stories from before; prompts of the player without a place for it. Also the line of case 2 in all later requests, once.
- **Messages:** one, two, three and more people; the same place and different places; one of two people is done; both kinds at once.
- **Places:** the exact name; other capital letters or no "The"; the same name twice in a hold; a name that is not on the list; no list from the game yet.
- **Conversations:** one person waiting, several people waiting, and the event with their names, the right reason and the right memory, once per conversation, and not in the summary afterwards, and in the first request in case 1; with the right person, with somebody else from the story, too short, one that this person joined later, and one that is already running.
- **Changes in between:** the person dies, disappears or becomes a follower, also only one of two, and until the days are over; somebody who waits agrees on another meeting, which the player comes to or misses; older saves from before, during and after the waiting, also from after the last step but before the waiting; rewinding, writing again, deleting and writing to the end; settings turned off; Mantella closed and started again.
- **Prompts** that the player has changed, and answers without the new field.
