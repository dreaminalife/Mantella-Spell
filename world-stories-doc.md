# World Stories: People in Skyrim Who Live Through Their Own Stories

December 25, 2026 · @Yuji

**Where it stands (December 27, 2026):** all three stages are written, in Mantella and in the add-on. The automatic tests play whole stories from the first step to the ending, with a made-up language model instead of a real one, and they pass. In the first try in the game, on the same day, three stories began by themselves. Three things are still open:

- Later steps, conversations about a story, and loading older saves have not been tried in the game yet.
- The feature is not in any release yet.
- How people from a story come to the player or wait for them, and how the stories appear in the player's journal, has a document of its own: [world-stories-player-doc.md](world-stories-player-doc.md). It also has the newer prompts.
- Since December 30, 2026, the player can start a story from an idea of their own (see "Your Idea"). This has been tried with real language models, but not in the game.
- Everything that is planned but not built yet is in [world-stories-next-doc.md](world-stories-next-doc.md).

## What it does

People in Skyrim want things, make plans, talk to each other, succeed, fail, and remember what happened, even when the player is somewhere else. One person sets out to do something, other people get pulled in, and what happens next follows from what happened before, until the story reaches an ending. Then the ending leaves something behind, such as a grudge, a debt or a secret, and that can become the beginning of another story.

The player discovers these stories by talking to people. The innkeeper of Whiterun may drop a hint about something she overheard. The man she overheard has no idea that she knows. A third person has never heard of the matter at all.

The first version is made of text only. Nobody walks anywhere because of a story, and nothing in the game world changes. A story changes what people remember, what they know, how they feel about each other, and therefore what they say. Since then, people from a story can also walk up to the player or wait for them somewhere (see [world-stories-player-doc.md](world-stories-player-doc.md)).

This happens again and again for as long as the player keeps playing. Mantella starts the stories, moves them forward, ends them and begins new ones without the player having to do anything.

## Words used in this document

- **Story:** one person's attempt to get something they want, told in a limited number of steps, usually three to six, from a beginning to an ending.
- **Step:** one thing that happens in a story, on one particular day in the game.
- **Main person:** the person whose goal the story is about.
- **Language model:** an artificial intelligence service that writes text, like the one that Mantella already uses to write what people say. In this feature it writes the content of the stories. It works in two roles: as the **writer**, who invents three versions of everything, and as the **judge**, who picks the best one and fixes what does not make sense in it. The player chooses a model for each of the two.
- **Request:** one question that Mantella sends to the language model, and the answer that comes back. Most services charge for each request.
- **Prompt:** the written instructions that Mantella sends to the language model with a request.
- **Bio:** the description of a character that Mantella already keeps, with their personality, family, work and habits.
- **Tag:** a label on a character in Mantella, such as the town they live in, which adds knowledge to their bio.

## The main idea

If we ask a language model to "write an event that happens in Whiterun", we get something small that leads nowhere, such as Nazeem buying cabbage. The model has no reason to write anything else. It does not know what came before, and nothing is supposed to come after.

So we do not ask for events. We first create a story, with a person who wants something, a reason why they want it, and somebody or something standing in the way. After that, every event is the next step of that story. An event always has a purpose, because it is somebody's attempt to reach their goal, or somebody else's reaction to that attempt.

The second part of the idea is about reliability. A language model is good at inventing, and bad at keeping order over a long time. It forgets, it repeats itself, and it likes every plan to succeed. An ordinary program is the opposite: it cannot invent anything, but it never forgets and it always follows the rules. So the work is divided:

- **Mantella keeps order.** It decides when a story starts, who the main person is, which other people are suggested, which drives are offered, whether a plan succeeds or fails, when a story has to end, who knows what, and whether an answer from the language model is acceptable.
- **The language model invents.** It decides what the person wants, how they go about it, what exactly happens, and how each person sees it. It does this in small pieces, and each piece takes two requests. In the first one, the writer invents three versions. In the second one, the judge picks the best version, fixes what does not make sense in it, and writes what each person remembers of it.

## The story used as an example

Many parts of this document use the same story, "The Beggar's Purse". Idolaf Battle-Born wants to be respected by his wife's family, and suspects that her brother Jon is hiding something. He is right, but it is not what he thinks: Jon is secretly in love with Olfina Gray-Mane, whose family is the enemy of the Battle-Borns. So that the days are easy to tell apart, the player in this example has set the time between two steps to two to five days. Normally, it is one or two days. This is how the story goes:

| Day | How the step turned out | What happens | What is different afterwards |
| --- | --- | --- | --- |
| Day 41 | The beginning | Idolaf notices that Jon has come home long after midnight three nights in a row. He gives Brenuin a purse of coins to watch Jon at the Bannered Mare, the inn that belongs to Hulda. | Jon is being watched, and Brenuin is being paid for it. |
| Day 44 | It goes wrong | Brenuin spends the coins on drink, and boasts to Hulda about who gave them to him. | Hulda knows that Idolaf is having Jon watched. |
| Day 46 | A plot twist | Hulda warns Olfina, who works for her on some evenings, and Olfina tells Jon. Jon does not hide. He pays Brenuin more than Idolaf did, so that Brenuin will tell Idolaf a lie. | Brenuin now works for Jon, and Olfina owes Hulda a favor. |
| Day 49 | It succeeds, as far as Idolaf can tell | Brenuin tells Idolaf that Jon has been losing money at dice, and that this is why he comes home late. Idolaf believes him. | Idolaf believes that he has found Jon's secret, and he is wrong. |
| Day 52 | The ending: the main person fails, and never finds out | Idolaf accuses Jon at the family table in front of Olfrid. Jon admits to the gambling he never did, because the truth would be worse. Olfrid swears that he will never pay a single coin toward Jon's music. | Jon has lost his father's trust to protect Olfina. Idolaf is proud of himself. Brenuin knows a secret that is worth money. |

## How the whole system works

### Where it runs

Everything runs inside the Mantella program, the same program that already runs next to the game and handles conversations. The program chooses the people, sends the requests, checks the answers and saves the stories. The add-on inside the game has only one new task. Once a day in the game, and whenever a save is loaded, it sends Mantella a message that says which playthrough this is, which day it is, and in which hold the player is. If Mantella then asks about some people, the add-on answers. The player can go on playing during this. The add-on does not have to keep looking at the clock, because the game wakes it up when a day has passed. So the game does not become slower.

### When it runs

Mantella checks the stories **once a day in the game**. At the game's normal speed, that is once in 72 minutes of playing.

The days in the game are the right measure, because the steps of a story also happen on days in the game. A clock that follows real time would not fit: a player who sleeps for three days would come back to a world in which nothing has moved.

- **The player waits, sleeps or travels, and several days pass at once.** Mantella checks once afterwards, and not once for every day that has passed. Part six explains what happens to the stories.
- **The game is paused or closed.** No time passes in the game, so nothing happens.
- **The player is in a conversation at that moment.** The check takes place anyway, and the stories go on in the background. Only a story with somebody from the conversation waits, and goes on right after it. So its next step can already react to what was said. If the conversation spans several days, this story takes one step at the end, and all others take theirs day by day. Nobody from the conversation becomes part of a new story, or joins another one, until it is over. The conversation itself never waits for the stories.
- **Mantella is not running at that moment.** This check is lost. The next one takes place a day later, or when a save is loaded. For the stories, it is as if several days had passed at once.

The end of a conversation does not start anything. Conversations still change the stories, because every step is written from what the people in it remember, and they remember their conversations. Part five explains this.

### Each step is written on the day it happens

Mantella never writes a step in advance, unless the player asks for it with the button **Write to the End** (see "What the player sees on the World tab"). It only knows on which day the next one is due. When that day comes, the language model writes the step, and the people involved remember it from then on.

This keeps everything simple. There is no plan that could turn out to be wrong, so nothing ever has to be written a second time, no matter what the player does in the meantime.

It also has a small disadvantage. Writing a step takes about a minute. If the player talks to Hulda in the first minute of Day 44, she may not know yet what happened that day. In the next conversation, she does.

The stories move forward even if the player does not talk to anybody for a long time. The advantage is that the world has really changed when the player comes back to a town. The disadvantage is that requests are sent, and may cost money, for stories that the player may never hear about.

### What happens in each daily check, in order

1. Mantella looks at which day it is in the game. If a step is due or a new story is needed, it asks the game about the people for it.
2. **Stories that are running:** if the next step of a story is due today, or was due since the last check, the writer invents three versions of it, and the judge picks one, fixes it where necessary, and writes the memories. Mantella adds them to the people involved, and draws the day of the next step. If this was the ending, the story is over. After an older save has been loaded, some steps are already written. They are only added to the memories again, as part six explains.
3. **New stories:** the player sets how many stories run at the same time. At the start, it is three. If fewer are running, Mantella creates as many new ones as are missing, in the hold where the player is. If the player has set **Most New Stories per Day**, the rest follow on the next days. The first step happens on the same day. If enough stories are running, but none of them where the player is, Mantella creates one there as well. The part about choosing the people explains this.
4. Mantella saves everything. The next section says where.

### Where the stories are saved

There are two places: a new file with the stories, and the memories that Mantella already keeps for each person. Both are in the folder of the playthrough. For a player character called Ado, with the usual World ID of 1, this is `Documents\My Games\Mantella\data\Skyrim\conversations\Ado1`.

| Where | What is written there |
| --- | --- |
| `world_stories.json`, a new file | **The stories.** Every story of this playthrough, running and finished, with its people, everything that has happened in it, and the day on which the next step is due. Nobody in the game ever sees this file. |
| The memories of each person, the same file that holds the summaries of their conversations | **What this person has lived through.** Only what they know themselves. |

**When something is written into the memories.** As soon as the judge has picked a step and written the memories, Mantella adds an entry to the memories of everybody who was part of it. An entry is as long as a normal summary of a conversation. There is no limit. The examples in this document are shortened.

**How it is written.** In the third person and with names, like the summaries that are already there.

**An example.** On Day 44, Brenuin gets drunk and tells Hulda who pays him. Both of them were there, so both of them remember it:

- **In Brenuin's memories:** Brenuin got drunk at the Bannered Mare, and told Hulda that Idolaf Battle-Born pays him to watch Jon.
- **In Hulda's memories:** Brenuin got drunk at the Bannered Mare, and told Hulda that Idolaf Battle-Born pays him to watch Jon. She has not told anybody.

Idolaf's memories do not change, because he was not there and does not know that Brenuin has talked.

The entries can be different for each person, because not everybody knows everything about a step. On Day 46, Hulda warns Olfina, Olfina tells Jon, and Jon pays Brenuin to lie. Hulda only remembers that she warned Olfina. She knows nothing about the money.

**How Mantella recognizes these entries.** Above each entry stands a line that says which story and which step it comes from. In Hulda's file, it looks like this:

```text
[Day 44]
[Story 7, Step 2]
- Brenuin got drunk at the Bannered Mare, and told Hulda that Idolaf Battle-Born pays him to watch Jon. She has not told anybody.
```

The player can see this line in the Bio Editor, and knows at once which memories come from a story. The language model never sees it. Mantella removes it before it sends the memories, in the same way as it already removes the line with the time at which a memory was saved.

**When somebody has another name in the game.** In a game that is not in English, or with a mod that renames people, somebody can have a different name in the game than in Mantella's list. Their conversations are saved under the name from the game, so the entries of the stories belong there as well. Mantella learns this name when the game answers its daily questions about people, or when the player talks to them. If it learns the name only after an entry was written, it moves the entry into the right file. Loading an older save does not make Mantella forget a name.

**Why this is a good place.**

- Everything that reads the memories knows the stories as well, without any extra work.
- When the memories of a person become too long, Mantella already shortens them. This now includes the stories.
- The player can read and change the entries in the Bio Editor, together with the other memories.

**What becomes harder.** When memories become too long and are shortened, the language model turns all of them into a new, shorter text. After that, nobody can say any more which part came from a story. So a story that is already part of shortened memories stays there, even if the story is deleted or an older save is loaded. The summaries of conversations already behave like this: they also stay when an older save is loaded. As long as the memories have not been shortened, Mantella finds the entries by their line and can remove them, even if the player has changed the text below it.

Nothing is saved inside the game's own save files. This is why loading an older save needs the special rule that is explained in part six.

### How Mantella keeps track of a story

The language model does not remember anything. Every request starts from nothing, as if it had never heard of Idolaf before. So Mantella has to remember everything, and has to tell the language model the whole story again with every request.

For this, Mantella keeps a record of each story in its file. The record has three parts:

1. **The form.** It is filled in once, when the story is created, and does not change after that. It says who the main person is, what they want, who the others are, and what the obstacle is.
2. **The list of steps.** Every new step is added to the end of this list, with its day, what happened, and the entry for the memories of each person. These entries also show who knows what.
3. **Where the story stands.** This says whether the story is running or finished, how many steps have happened, and on which day the next one is due.

**An example.** This is the record of the story about Idolaf on the morning of Day 46, just before the daily check:

> **Title:** The Beggar's Purse
>
> **Where it stands:** running, two steps have happened, and the next one is due on Day 46
>
> **Steps:**
> - Step 1, Day 41: Idolaf pays Brenuin to watch Jon.
>   - Idolaf remembers that he pays Brenuin to watch Jon.
>   - Brenuin remembers that Idolaf pays him to watch Jon.
> - Step 2, Day 44: Brenuin gets drunk and tells Hulda who paid him.
>   - Brenuin remembers that he told Hulda about it.
>   - Hulda remembers that Idolaf pays Brenuin to watch Jon.

If the player talks to Hulda on this day, she knows about the money. If the player talks to Jon, he knows nothing about any of this, because he has no entry.

**How Mantella knows what to do next.** In the daily check, it looks at the record and asks itself a few simple questions:

| Question | Answer on Day 46 | What follows |
| --- | --- | --- |
| Is the story still running? | Yes | Mantella continues with the next question. |
| Is the next step due? | Yes, it is due today | It has to be written now. |
| How many steps have happened? | Two | The next one is step 3. From this step on, the story may end when the matter is settled. |
| How does it turn out? | The dice say that a plot twist happens | This is sent along with the request. |

Mantella then sends the whole record to the language model, together with what the people in the story remember, and asks for three versions of step 3. The versions that pass the checks go to the judge. Mantella adds the one it picks to the list, and its entries to the memories. The other versions are not kept. Then it draws the time until the next step, which is three days, so step 4 is due on Day 49.

This is repeated until the last step, the ending. Then the story is finished, and there is room for a new one.

The following sections explain each part in detail.

## Part one: choosing the people

### Which people can be in a story

There are two groups: the characters of the original game, and the characters that mods add.

**Characters of the original game.** The character file that comes with Mantella has 3,224 entries, and 1,549 of them come from the game itself. Some of these cannot be used:

- **Crowds.** An Imperial soldier or a bandit is not one particular person.
- **Animals, dragons, spirits and similar beings.**

After removing all of these, about 977 adults and 38 children with a name of their own remain. This is a rough count, made by a simple test script.

**Characters from mods.** They matter just as much. In one real playthrough that I looked at, the player had talked to 86 characters from mods who have a bio, and to 72 characters of the original game. If the stories left out the characters from mods, they would leave out the people this player cares about most.

**Everybody who exists in the player's game can be in a story, whether the player has ever talked to them or not.** They only need a bio of their own. Without a bio, there is nothing on which a story could be built.

**Mantella chooses people by their tags, and then asks the game about them.** The tags say where somebody lives. But they do not say whether this person is dead in the player's game, is traveling with the player, or comes from a mod that is not installed. Only the game knows this. It works like this:

1. Mantella draws ten possible main persons with the raffle, and asks the game about them: Do they exist? Are they alive? Do they travel with the player?
2. The first of them who can be in a story becomes the main person. If none of the ten can, no story is created on this day, and Mantella draws again in the next daily check.
3. Mantella then draws the others in the same way. It asks about a few more people than it needs. If Nazeem is dead, the next one takes his place.

Before each later step, Mantella asks in the same way about everybody in the story, and about the people who could join.

With the settings at the start, these are at most a few dozen names, so the game has very little to do. It never has to go through all its characters.

**If the game cannot be asked,** Mantella uses the last answer it got about this person. This happens with every story and every step that the player starts with a button, because only the game can begin to talk to Mantella, and not the other way round. It also happens when the language model uses somebody whom Mantella has not asked about. If there is no earlier answer:

- **Characters of the original game, and characters whose bio the player has written,** count as alive and present, unless a quest tag says that they are dead.
- **Other characters from mods** are left out, because the mod may not be installed.

Mantella asks about these people before the next step. If one of them turns out to be dead, the story reacts as described in part five.

**People who only appear during a quest.** About 60 characters of the original game are hidden at the beginning. For half of them, the game can always say whether they have appeared. For the other half, it only knows this while the player is near them. So Mantella has a short fixed list of these people, and leaves them out until the game has reported them as present once.

If something about a character is wrong anyway, the player can add them to the setting **People to Leave Out**.

Guards and other crowds to whom a mod gives a name, such as "Agvar, Whiterun Guard", are still left out, because their bio only describes guards in general.

If the player has an older version of the add-on, no message arrives. Then no stories are created.

### Where a new story starts

**A new story starts where the player is.** Skyrim is divided into nine regions, which are called holds. The add-on tells Mantella in which hold the player is, even if the player is in a cave or on a road. Mantella then only considers people who live in this hold. If the story started far away, the player would probably never hear about it. The island of Solstheim counts as a hold of its own.

**How Mantella knows where somebody lives.** Only the tags count. The game is not asked:

1. **From their tags.** Many characters already have a tag for their hold, such as `whiterun_hold` or `the_rift`. Of the 977 usable characters of the original game, 651 have one. In every hold, there are at least 27 of them, and in the five largest holds between 76 and 106. A player can add such a tag to any character.
2. **From the other tags in the list below,** if they have no tag for their hold. Somebody with the tag `dushnikh_yal`, for example, lives in the Reach. This adds 97 characters of the original game, 34 of them in the four Orc strongholds. It also matters for places that belong to no hold in the game: Volkihar Castle counts as Haafingar here, and Fort Dawnguard as the Rift, because these are the closest holds.

**If somebody has none of these tags,** Mantella does not know where they live. They are not drawn, neither as the main person nor as one of the others:

- **Characters of the original game:** Of the 977, 229 have no tag that says where they live. Most of them are not people one meets in a town. In 126 of their bios, words such as "corpse", "ghost" or "bandit" appear near the beginning. One of them is Lund, who lies dead in his farmhouse.
- **Characters whose bio the player has written:** In the playthrough I looked at, about 270 of 304 have no such tag. The World tab shows their names in the list **People Without a Home Tag**, so that the player can give them one, or add a tag they already have to a hold.

The language model can still use these people if they fit, and the player can start a story about them from the Bio Editor.

**The list of tags for each hold.** It is written by us, and comes with Mantella. It only contains towns, buildings, workplaces, and groups that are at home in one place, including some from well-known mods. If a player does not have the mod, its tag does nothing.

| Hold | Its own tag | Tags that belong to it |
| --- | --- | --- |
| Whiterun Hold | `whiterun_hold` | `whiterun`, `the_companions`, `companions_circle`, `riverwood`, `dragonsreach`, `rorikstead`, `bannered_mare`, `temple_of_kynareth`, `chillfurrow_farm`, `honningbrew_meadery`, `frostfruit_inn`, `pelagia_farm`, `drunken_huntsman`, `sleeping_giant_inn`, `whiterun_hall_of_the_dead`, `greybeards` |
| The Reach | `the_reach` | `markarth`, `understone_keep`, `cidhna_mine`, `karthwasten`, `markarth_treasury_house`, `markarth_warrens`, `silver-blood_inn`, `left_hand_mine`, `temple_of_dibella`, `hags_cure`, `kolskeggr_mine`, `soljunds_sinkhole`, `old_hroldan_inn`, `dushnikh_yal`, `mor_khazgur` |
| The Rift | `the_rift` | `riften`, `thieves_guild`, `mistveil_keep`, `ragged_flagon`, `ivarstead`, `haelgas_bunkhouse`, `black-briar_meadery`, `riften_fishery`, `shors_stone`, `redbelly_mine`, `vilemyr_inn`, `temple_of_mara`, `riften_beggars_row`, `elgrims_elixirs`, `riften_jail`, `honorhall_orphanage`, `bee_and_barb`, `heartwood_mill`, `largashbur`, `sarethi_farm`, `3DNPC_robbers_refuge`, `dawnguard` |
| Eastmarch | `eastmarch` | `windhelm`, `kynesgrove`, `candlehearth_hall`, `palace_of_the_kings`, `darkwater_crossing`, `steamscorch_mine`, `argonian_assemblage`, `braidwood_inn`, `new_gnisis_cornerclub`, `temple_of_talos`, `mixwater_mill`, `narzulbur`, `eldergleam_sanctuary` |
| Haafingar | `haafingar` | `solitude`, `dragon_bridge`, `blue_palace`, `bards_college`, `castle_dour`, `thalmor_embassy`, `katlas_farm`, `winking_skeever`, `penitus_oculatus`, `red_wave`, `temple_of_the_divines`, `solitude_stables`, `radiant_raiment`, `four_shields_tavern`, `3DNPC_ironheart_cave`, `volkihar` |
| Falkreath Hold | `falkreath_hold` | `falkreath`, `falkreath_longhouse`, `dead_mans_drink`, `MaS_little_vivec`, `lakeview_manor`, `dark_brotherhood` |
| Hjaalmarch | `hjaalmarch` | `morthal`, `highmoon_hall`, `stonehills`, `moorside_inn`, `CRF_frost_river`, `windstad_manor` |
| The Pale | `the_pale` | `dawnstar`, `the_white_hall`, `iron-breaker_mine`, `quicksilver_mine`, `angas_mill`, `nightgate_inn`, `windpeak_inn`, `mortar_and_pestle`, `CRF_heljarchen`, `ETaC_dawnstar_dibella_temple`, `blood_horkers`, `heljarchen_hall` |
| Winterhold | `winterhold_hold` | `college_of_winterhold`, `winterhold`, `winterhold_longhouse`, `whistling_mine`, `frozen_hearth` |
| Solstheim | `solstheim` | `raven_rock`, `skaal_village`, `thirsk`, `raven_rock_mine`, `tel_mithryn`, `frostmoon_crag`, `retching_netch`, `raven_rock_temple`, `AE_ashfalls_tear` |

All other tags are ignored here, such as those for quests, for what somebody knows, or for a job. A blacksmith or a vampire can live anywhere in Skyrim.

The Dark Brotherhood is in the list of Falkreath Hold, where its first home is. If its members move to the Pale during their quests, they still count as Falkreath Hold.

**Players can add their own tags to each hold.** This is done on the World tab, under **Your Tags for Each Hold**. For example, a player has given the tag `my_castle` to twenty characters of their own who live in a castle near Riverwood. They add `my_castle` to Whiterun Hold. From then on, all twenty count as people of Whiterun Hold, even without the tag `whiterun_hold`, and they can be drawn together, just like the Companions. If a player adds a tag that is already in the list of another hold, the player's choice counts. A player could use this to move the Dark Brotherhood to the Pale.

**When the player travels to another hold,** the stories that are already running simply continue where they are. New ones start in the new hold. Without another rule, the player could arrive in Riften and find nothing there for many days, because all the stories are still running in Whiterun. So if the player has been in the same hold for two daily checks in a row, and no story is running there, Mantella starts one, even if the number set in **Stories at the Same Time** is reached. How many additional stories this can be is set in **Additional Stories in a New Hold**, two at the start. With three stories at the same time, there are then never more than five, apart from those that the player starts with a button.

### How the people are chosen

**First, Mantella draws the main person at random from the hold.** It works like a raffle, in which everybody has one or more tickets. Somebody with three tickets is three times as likely to be drawn. The tickets are only numbers that Mantella uses for the draw, and the player never sees them. Everybody in the hold who can be in a story gets one ticket, with these exceptions:

- Somebody who was in a story that has ended gets three tickets for the next sixty days in the game, because an ending often leaves something behind, such as a grudge, a debt or a secret. Without an end to this, the same people would be drawn again and again after a while.
- Somebody who was the main person of a story during the last thirty days in the game gets no tickets. If nobody else is left, for example because many stories run in a small hold, Mantella takes the person for whom this was the longest time ago.
- Somebody who is already part of a running story gets no tickets. Nobody is part of two running stories at the same time, so one story cannot interrupt another.

If the player has put people on the list **People I Want Stories About**, the main person is drawn from this list, as long as somebody on it lives in this hold and can be drawn.

**Then Mantella draws up to seven other people who share a tag with the main person:**

1. It looks at the tags of the main person, and keeps only those in the list of this hold (see "Where a new story starts"). The tags that the player has added count as well.
2. It picks one of these tags at random. Every tag has the same chance. A tag that nobody else has is skipped. The same goes for a tag whose other people are all dead or cannot take part for another reason.
3. It draws the others from the people with this tag, with the same raffle. Seven is the number at the start, and the player can change it on the World tab. Here, somebody who was a main person recently can be drawn again. Whether the player has talked to somebody makes no difference.

**An example:** Vilkas has twenty-six tags, and three of them are in the list of Whiterun Hold: `whiterun`, `the_companions` and `companions_circle`. If Mantella picks `the_companions`, the seven others are drawn from the twelve other members of the Companions.

**If fewer than seven people have the tag, Mantella does not add anybody else.** Hulda has the tag `bannered_mare`, which only three other people have. If it is picked, the language model gets these three. Others can join in the later steps.

**If the main person has none of the tags in the list,** the seven others are drawn from the whole hold. In the original game, this is the case for about one in eleven people, for example for the traveling merchant Ri'saad.

**Then the language model reads the whole bios and the memories of all of them, and creates a story for the main person.** It chooses at least one other person. They can be family, friends, rivals or strangers. If two people do not know each other, the language model has to say how they come to deal with each other. The people it does not need are left out.

**The other people are only suggestions.** The language model may also use somebody who is not among them, for example a sister whom a bio mentions, or somebody it knows from the game. Mantella then looks for this name among the bios. The person must exist in the player's game, be an adult, be alive, have a bio, not travel with the player, and not be part of another running story. If one of these is not true, Mantella leaves this version out, and the judge only sees the others.

The language model has not read the bio of such a person when it invents the story, so it could get something wrong about them. Therefore, Mantella adds their bio to the request for the judge, who can then pick another version. From the second step on, their bio is always sent.

Both halves are needed. If the language model chose the main person, it would choose the most striking bio every time, and quiet people would never have a story. If Mantella chose everybody, it might put people together who have no story to tell.

**Why Mantella uses tags, and does not search the bios.** People with the same tag live or work in the same place, or belong to the same group. So they often know each other, or at least have a reason to meet. Mantella does not have to search the bios for names. Many characters, above all those that players have written themselves, have no friends or family in the game, and a search would hardly ever find anybody for them.

**An example with strangers.** Mantella draws Tamda, the barmaid from the mod, as the main person, and picks her tag `whiterun`. Among the seven others is Belethor, who has a shop in Whiterun. Nothing says that they know each other. The language model could decide that Tamda wants to leave Whiterun and needs money, and offers Belethor a silver bowl that belongs to a guest of the inn. Belethor buys it, and then the guest comes into his shop.

**In the later steps,** other people can join. The request for each step contains:

- the whole bios and all memories of everybody who has been part of the story so far;
- the whole story so far, with what everybody in it wants;
- the bios and memories of people whom the story has already mentioned by name, if they exist in the game. This is how Olfina came into the example. She was part of the matter from the beginning;
- the bios and memories of four more people from the whole hold, drawn at random. The player can change this number as well, and with 0, nobody is drawn. They do not need to share a tag with anybody, so a story can also reach people from other places. This is how Hulda came into the example.

The language model only uses new people if the step needs them. As in the beginning, it may also bring in somebody else who exists in the game, and Mantella checks the name in the same way.

**There is no limit to the number of people.** A story can grow as far as it needs to. But nobody is only there to be mentioned: everybody who enters a story must do something or learn something in that step, and it is added to their memories.

People must also have been able to meet. If somebody lives far away, the contact happens through a letter or a messenger.

## Part two: creating the story

### What drives the main person

If the language model could freely decide what a story is about, it would soon repeat itself. But a list of finished ideas for stories, such as "a family feud" or "a strange letter", would feel repetitive as well, and many of them would not fit people without a family or a position. So Mantella only suggests **what drives the main person**. Everybody can feel envy or fear, and everything else about the story comes from the bios.

| Drive | What it means |
| --- | --- |
| Money | They need it, owe it, or want more of it. |
| Affection | There is somebody they care about, miss, or want to be closer to. |
| Sex | They desire somebody, or want to be desired. |
| Pride | They cannot bear to look small, or want to be respected. |
| Reputation | They want to earn, protect or repair their reputation, or destroy somebody else's. |
| Fear | Something threatens them, or somebody they care about. |
| Secret | They are hiding something, and it drives what they do. |
| Guilt | They did something wrong, and it does not leave them alone. |
| Envy | Somebody else has something they feel they earned themselves, such as praise, luck, an advantage, a better life or love, and they want to match or undercut it. |
| Anger | Somebody has just wronged them, and they will not let it go. |
| Resentment | Something from long ago still hurts, and they have never forgiven it. |
| Loyalty | They stand by a person or a group, even when it costs them something. |
| Curiosity | There is something they have to know, find out or experience, even if it is none of their business. |
| Ambition | They want to become more than they are now. |
| Politics | They disagree with how things are run, and want to talk about it, convince somebody or change it. If they have power themselves, they may want to do good with it, use it for their own benefit, or scheme against their rivals. |
| Restlessness | They are tired of their life as it is, and something has to change. |
| Adventure | They crave adventure and new experiences. |
| Sadness | They have lost somebody or something and cannot get over it, or they are just in a bad mood. |
| Honor | They will do something for honor defined by themselves. |
| Gratitude | Somebody did right by them, and they want to pay it back. |
| Loneliness | They feel alone and want company, attention, or somebody who understands them. |
| Suspicion | They think somebody is lying or up to something, and want to figure it out. |
| Rivalry | They want to outdo or defeat somebody, or prove they are the better one. |
| Obsession | One person, thing, or idea has taken hold of them, and they cannot let it go. |
| Compassion | They see somebody struggling and cannot bring themselves to look away. |
| Mischief | They want to stir things up, test a boundary, or see what happens. |
| Obedience | They feel bound to follow an order, a rule, or somebody in charge. |
| Boredom | Their days feel dull and uneventful, so they look for something to occupy or amuse them. |

The language model gets the name and the sentence of the three drives that were drawn.

For each new story, Mantella leaves out the drives of the last three stories, and draws three of the other twenty-five at random. The writer invents one story for each of the three, and the judge picks the best story. Only the drive of the picked story counts as used.

**If fewer than six drives are in use,** leaving out the last three would leave fewer than three to draw from. In this case, Mantella allows the drives again that were used the longest time ago, until there are three.

**Players can change the list on the World tab.** They can turn off drives, add their own, and change the text of every drive. How this looks is described under "What the player sees on the World tab".

### What the language model receives

- The main person and the others who were drawn, seven at most unless the player has changed the number, each with their whole bio and what they remember, including earlier stories.
- The names of people who cannot take part, such as people who travel with the player, are in another story, or are dead.
- The three drives that were drawn.
- The description of the world, if the player has written one.

The section "Picking the best story" says what the judge receives.

### How quests come into the stories

Mantella already follows many quests. The quest tags say what has happened, for example that the player has brought back the Golden Claw, or that Whiterun has fallen to the Stormcloaks. Mantella adds this to the bios or to the memories of the people who know about it, depending on the player's settings. Every request of World Stories contains the whole bios and memories, so the quest updates are already in them. Nothing has to be sent separately.

**People may react to them.** Somebody can be afraid, relieved, angry or greedy because of what has happened, and a new story can even begin with it. A running story can change direction because of it, in the same way as after a conversation. But nobody has to react. If an update has nothing to do with the story, it is ignored.

**Who knows about an update** is decided by the tags, as in conversations. For example, only the Gray-Mane family knows that Avulstein Gray-Mane, who was hiding at home, has fled from Whiterun. So Olfina can be worried about it, and Idolaf cannot use it against her unless somebody tells him.

**What can go wrong:** a story can retell a quest, or contradict one. In the first trial, half of the stories simply retold a quest. The prompts say nothing about this today, and Mantella does not check it.

**A limit:** Mantella only knows about quests that are covered by the quest tags. It learns what has happened in a quest, but not what the quest is about before that. This is only in the bios, as far as they mention it.

### What the language model has to answer

The language model does not answer with a finished story. It answers by filling in a form that says how the story begins, once for each of the three drives. Mantella keeps the form of the story that is picked, and sends it along with every later request about this story. Whatever is missing or vague in the form will be missing or vague in every step that follows, so this is the most important answer of the whole feature.

The main person is not part of the answer, because Mantella has already chosen them. Mantella adds the name to the form.

The form asks for four things, in this order. The order matters, because a language model writes from top to bottom, and everything it has already written helps it with the next answer. This is why the goal and the obstacle come before the first step. Each field contains a short explanation of what belongs there, in the same words as the prompt. The explanations contain no examples, because a language model tends to copy them.

#### First: the drive

| Field | What the language model has to write | What Mantella uses it for |
| --- | --- | --- |
| Drive | The drive of this story. Each of the three drives that were drawn gets one story. | To leave this drive out of the next draws. |

#### Second: what the main person is trying to do

| Field | What the language model has to write | What Mantella uses it for |
| --- | --- | --- |
| What has just happened | One small event that makes the main person act now, and not a year ago. | It explains the first step. |
| Goal | One thing that the person wants to achieve. At the end, it must be possible to say yes or no to the question whether they achieved it. | Every step moves toward it or away from it, and the ending settles it. |
| Reason | Why this matters to this person in particular. | It tells the later requests how far the person is willing to go. |
| What they lose if they fail | Something that already matters to them, such as somebody's trust, their reputation or their money. | It explains why they do not simply give up after the first failure. |
| What makes it hard | The obstacle or conflict. It can be another person, but it does not have to be. | Without it, the goal would be reached in the first step. |
| Why there is no easy way out | The simplest solution that common sense suggests, and why it does not work here. | It prevents stories that would be over if somebody simply did the obvious. |

#### Third: everybody else

The language model fills in one block for each of the other people. There is at least one, and there is no other limit:

| Field | What the language model has to write | What Mantella uses it for |
| --- | --- | --- |
| Name | The full name. | To check that the person exists. |
| What they want | Something of their own, which would matter to them even without the main person. | It gives them a reason to act in later steps. |
| Their part in the story | Their real reason to be involved, how they come to deal with the main person, and what they already know about the matter. | It shows the later requests on whose side everybody is, and what they can act on. |

#### Fourth: the first step and the title

| Field | What the language model has to write | What Mantella uses it for |
| --- | --- | --- |
| First step | What the person does today to reach the goal. It involves another person. | This is step 1. The story begins with somebody acting, and not with somebody thinking. |
| Title | A few words. | It is shown in the list on the World tab. |

This is the complete form for the story about Idolaf:

> **Main person:** Idolaf Battle-Born
>
> **Drive:** Pride
>
> **What has just happened:** Jon has come home long after midnight three nights in a row, and will not say where he was.
>
> **Goal:** Idolaf wants to find out where Jon goes at night, and whether he is helping the Gray-Manes.
>
> **Reason:** He believes that the Gray-Manes would use any weakness of the family, and he wants Olfrid to see him as the one who protects it.
>
> **What he loses if he fails:** He has accused the son of the man whose respect he wants, and has nothing to show for it.
>
> **What makes it hard:** Jon is hiding his love for Olfina, and will lie to protect it. Idolaf is looking for a betrayal that does not exist.
>
> **Why there is no easy way out:** He has already asked Jon, who will not say. If he goes to Olfrid without proof, he only looks like somebody who spreads suspicion in the family.
>
> **The others:**
>
> *Jon Battle-Born*
> - What he wants: to keep seeing Olfina without either family finding out.
> - His part in the story: he is the brother of Idolaf's wife, and lives in the same house. He knows that he meets Olfina at night, and will lie to hide it.
>
> *Brenuin*
> - What he wants: money for drink, from whoever pays.
> - His part in the story: he is a beggar who spends his nights at the same inn as Jon, so Idolaf can pay him to watch. He knows that Jon is there on most nights.
>
> **First step:** Idolaf goes to the Bannered Mare, the inn that belongs to Hulda. He gives Brenuin a purse of coins to watch Jon there.
>
> **Title:** The Beggar's Purse

#### What a good answer looks like, compared with a weak one

The difference between an interesting story and a boring one is usually visible in the form already. The examples below only explain this to readers of this document. The prompt contains no good examples, because the language model would build its stories around them. It only names a few weak answers that it should avoid:

| Field | A weak answer | A good answer | Why it is better |
| --- | --- | --- | --- |
| What has just happened | Idolaf has been worried about his family lately. | Jon has come home long after midnight three nights in a row, and will not say where he was. | It is a particular event, and it raises a question that somebody wants to have answered. |
| Goal | Idolaf wants to protect his family. | Idolaf wants to find out where Jon goes at night, and whether he is helping the Gray-Manes. | Nobody can ever say that a family is now protected. But we can say whether Idolaf found out where Jon goes. |
| Reason | Family is important to him. | He wants Olfrid, his wife's father, to see him as the one who protects the family. | The first reason fits nearly everybody in Skyrim. The second one fits only Idolaf. |
| First step | He decides to keep an eye on things. | He offers money to somebody who drinks at the Bannered Mare, so that this person will watch Jon. | Another person becomes involved immediately, and that person can fail, talk, or change sides. |
| What another person wants | Jon wants to stop Idolaf. | Jon wants to keep seeing Olfina without either family finding out. | In the first answer, Jon exists only because of Idolaf. In the second, he has a life of his own, and he will act even when Idolaf does nothing. |

#### What the form deliberately does not ask for

- **The ending.** If the ending were decided at the beginning, nothing that goes wrong on the way could change it.
- **The later steps.** Only the first step is written down. Everything after that depends on how the steps before it turned out.
- **How many steps there are, and on which days they happen.** The number depends on how the story goes, as rule five explains. Mantella draws the days.

### Picking the best story

Mantella first checks everything that a program can check by itself. These checks cost nothing:

- Every field is filled in.
- Each of the three drives has one story.
- There is at least one other person.
- Everybody who takes part exists in the player's game and can be in a story, whether they were drawn or not.
- Every one of them has something that they want, and a part in the story.

A story that does not pass is left out, and the judge only sees the others. The writer gets a second attempt only if none of the three stories passes.

A program can see that a field is filled in, but not whether the story is a good one. So a second request goes to the judge. It contains the stories that passed, and the whole bios and memories of everybody who takes part in them. The people who were drawn but not used are left out. The judge does three things:

1. **It picks the best story.** It first writes down the pros and cons of each story, and only then names its choice. This makes the choice easier to check, but it does not prove how the choice was made: a model that thinks before it answers may already have decided. It looks at whether everything happens naturally, whether people act as they would, whether a reader would want to know what happens next, and whether the people know what they claim to know. The prompt is under "The prompts".
2. **It fixes the picked story.** If something in it does not make sense or is not explained, the judge changes it. The section "The judge fixes what it picks" explains how.
3. **It writes the memories.** Everybody who took part in the first step of the picked story gets an entry. The writer does not write any memories, because two thirds of them would be thrown away.

The judge always picks one. It cannot send all of them back. This keeps the process short, and three different ideas already make it unlikely that all of them are weak.

The judge is a separate request because a language model that is asked to judge its own work in the same answer nearly always says that the work is good. Mantella also shuffles the versions before it sends them, because language models tend to prefer the first one in a list.

## Part three: moving the story forward

This is the part that makes the difference between a story and a collection of random events. It rests on five rules.

### Rule one: every step must change something

After each step, something must be true that was not true before: somebody has learned a secret, somebody has changed sides, a promise was made, a plan is no longer possible. The prompt demands this. Mantella cannot check it by itself, because a program does not understand what a text means.

This single rule removes most of the meaningless events. "They argued about the feud again" changes nothing, so it cannot be a step. "Hulda knows that Idolaf is having Jon watched" changes something, and it makes the next step nearly write itself, because now the question is what Hulda will do with that knowledge.

### Rule two: Mantella rolls the dice

Before each step after the first one, Mantella decides at random how the step turns out:

| Result | How often, at the start | What it means |
| --- | --- | --- |
| It succeeds | 50 times out of 100 | The person gets what they were trying to get with this step. |
| It goes wrong | 30 times out of 100 | The attempt fails, and the situation becomes worse or more difficult. |
| A plot twist | 20 times out of 100 | A plot twist happens, and the story changes direction. |

**The player can change these results on the World tab.** They can change how often each one comes up, turn results off, change their texts, and add their own. How this looks is described under "What the player sees on the World tab". A change counts from the next step on, also for stories that are already running.

Only the sizes of the chances compared with each other matter, so they do not have to add up to 100. If all of them are set to 50, each result is equally likely. A result that is set to 0 is not drawn.

Two rules limit the draw:

- **A story has at most two plot twists, unless the player changes this.** The number is in the table on the World tab, under "Most per story", and an empty field means no limit. After the second plot twist, Mantella only chooses among the other results for the rest of the story. With the values at the start, success then comes up about 63 times out of 100, and failure about 37 times. Every other result can have such a limit too, as long as one result without a limit is left.
- **The same result does not come up three times in a row,** as long as another one is possible. If the player only wants success, and has turned off the others, every step succeeds.

All three versions of a step get the same result, so the judge cannot change how often people succeed. The writer is told the result, and has to write events that fit it. Without this, language models tend to let every plan succeed and every quarrel end in understanding. This is the same reason why people roll dice when they play a role-playing game at a table: the person telling the story does not know either how it will go.

### Rule three: every step follows from the step before it

The request for the next step contains the whole story so far: the complete form from the creation of the story, every earlier step, and what each person remembers by now. The prompt asks the writer to answer two questions for each version before it writes what happens:

- Which earlier change does this step follow from?
- Who acts now, and what do they hope to gain from it?

The person who acts does not have to be the main person. In the example, the third step belongs to Hulda, Olfina and Jon, who react to what they have learned. This makes the story feel as if several people are playing against each other.

### Rule four: people only know what they could know

After the judge has picked a version, it writes separately what each person remembers of it. It has to do this for everybody who took part or learned something, and it has to write it the way that person sees it, even if they are wrong.

After the fourth step of the example, the judge writes this:

> **Idolaf:** Brenuin told Idolaf that Jon loses money at dice. Idolaf believes that this is Jon's secret, and that he was right to look into it.
>
> **Brenuin:** Brenuin told Idolaf the lie that Jon had paid for, and Idolaf believed it. Both men have paid Brenuin, and only Jon knows the truth.

Jon, Hulda and Olfina are not mentioned, because they were not there. Mantella does not add anything to their memories. This is what makes it worthwhile for the player to talk to several people.

### Rule five: every story ends

The story itself decides how many steps it has, within limits:

- **At any time,** a story ends if the main person has already reached the goal, can never reach it any more, or no longer wants it, for example because of a conversation with the player.
- **From step 3 on,** the language model also ends it when the matter is really settled, or when another step would only repeat what has already happened.
- **The last possible step is always the ending,** if the story has not ended before. At the start, this is step 6. The player can change it with **Most Steps per Story**. This document always speaks of step 6. Mantella leaves out a version in which the story goes on.

Each of the three versions says whether the story goes on or ends with it. It does not say whether the goal was reached, because Mantella does nothing with that. The text of the ending says it. So from step 3 on, one version can be an ending while the other two go on. The version that the judge picks decides.

A number that is drawn at the beginning would have nothing to do with the story. A small matter would be stretched, and a complicated one cut off.

The dice do not decide how a story ends either, because an ending that is drawn at random can contradict everything that has happened. If the language model ends the story in step 3, 4 or 5, the dice only say how this one step turns out. For step 6, no dice are rolled at all. The language model chooses the ending that follows from the story:

- The main person gets what they wanted.
- The main person fails.
- The main person gets what they wanted, but pays a price for it.
- Somebody else benefits instead.

The ending must answer one more question: what stays behind? This can be a grudge, a debt, a promise, a friendship, a secret or a damaged reputation. It becomes part of what these people remember. Everybody who was in the story also gets more tickets when people are drawn for the next stories.

### The time between steps

Between two steps there are one to five days in the game. The player can change the shortest and the longest time on the World tab.

1. **The writer knows both numbers.** Its versions can say "tomorrow" or "in three days", but not "next month".
2. **The judge picks a version and decides on the day.** If the version says "in three days", the next step happens three days later. If it says nothing about time, the judge chooses what fits the story.

This needs no additional request. If the judge names a number outside of the two, Mantella takes the nearest one that is allowed. If it names none, Mantella draws the number at random. It also does this whenever the judge was not asked: after the player has talked to somebody who waited for them, and after later steps were deleted. If somebody has agreed with the player on a day to meet, the next step can also wait for that day (see [world-stories-player-doc.md](world-stories-player-doc.md#when-they-wait-and-for-how-long)).

The step can happen later than on its day, for example while people wait for the player, or if the player sleeps or travels past the day. The request for the next step says how many days have really gone by.

| Story | Days in the game |
| --- | --- |
| Three steps | 2 to 10 |
| Five steps | 4 to 20 |
| Six steps, the most | 5 to 25 |

**The player can also set the shortest time to zero.** If the judge then chooses zero, the next step happens on the same day. The game only sends its message once a day, so Mantella writes this step right after the one before, in the same daily check. The people in it then remember both. The player cannot change anything between these two steps. This is why the shortest time is one day at the start.

### Picking the best step

It works in the same way as for a new story. The writer invents three different events for the step. Mantella checks each of them, without a request:

- Every field is filled in, and at least one person takes part.
- Everybody on the list of people exists in the player's game and can be in a story. This is also how Mantella notices who is new. If the text mentions somebody who is not on the list, Mantella does not notice it.
- In step 6, the story ends.

A version that does not pass is left out. The judge then picks the best of the others, fixes it, and writes the memories. If only one version is left, the judge still gets it, because somebody has to do the other two tasks.

After that, Mantella checks the answer of the judge: it has to name a version that exists, the fixed version has to pass the same checks as before, and everybody on the list of people of this version needs an entry for their memories. Entries for anybody else are ignored. A new story has no such list, because some people only appear later. There, the main person needs an entry, and the others can have one.

If none of the three versions passes, or if the answer of the judge cannot be used, this request is sent once more with the reason. If that fails too, Mantella tries again in the next daily check, and the step happens a day later. Nothing is added to anybody's memories before the judge has picked a version.

### Family names that the AI adds

Some people have only one name in Mantella's list, such as Tiffany. If her bio says that she belongs to the Battle-Borns, the AI sometimes calls her "Tiffany Battle-Born". Mantella understands whom the AI means:

| The AI writes | In the list | What Mantella does |
| --- | --- | --- |
| Tiffany Battle-Born | Tiffany | Takes Tiffany. |
| Tiffany Battle-Born | Tiffany, and also a Tiffany Battle-Born | Takes Tiffany Battle-Born. The exact name always comes first. |
| Tiffany Battle-Born | Tiffany Gray-Mane | Doesn't take her. She has another family name, so somebody else could be meant. |
| Tiffany Battle-Born | Two people called Tiffany | Takes neither of them, because it is not clear who is meant. |

This only works for people whose bios the AI was given in the same request. It is the same for World Events.

**The same goes for the corrections of the judge.** "Tiffany Battle-Born" and only a first name, such as "Olfina" instead of "Olfina Gray-Mane", are understood there too. What Mantella saves is always the name from its list.

### Titles in front of a name

Mantella's list has some people with their title, such as "Jarl Elisif the Fair", and others without it, such as "Balgruuf the Greater". The AI can't know which. So if Mantella finds nobody with a name, it looks again without titles, in the answer and in its list:

| The AI writes | In the list | What Mantella does |
| --- | --- | --- |
| Jarl Balgruuf the Greater | Balgruuf the Greater | Takes him. |
| Ulfric Stormcloak | Jarl Ulfric Stormcloak | Takes him. |
| Jarl Balgruuf | Balgruuf the Greater | Takes him. A Jarl is also understood by the first name, if only one person has it. |
| Jarl Idgrod | Idgrod Ravencrone and Idgrod the Younger | Takes neither of them, because it is not clear who is meant. |
| Commander Caius | Commander Caius | Takes him. The exact name always comes first. |
| Captain Olfina | Olfina Gray-Mane | Only takes her if the AI was given her bio. Otherwise, it may have made up a captain. |

This works for everybody in the list, not only for those whose bios the AI was given. It is the same for World Events.

### The judge fixes what it picks

The best of three versions can still have loopholes. This is an example from the third trial, in the story about Nafin, whose private journal was stolen by the bard Mikael:

- On Day 57, Mikael reveals that he has photographed the whole journal. Mabrelle, who is there, is taken by surprise. Neither the step nor anybody's memories say that she recorded him.
- On Day 62, Mabrelle suddenly has a recording from Day 57, in which Mikael admits everything. It decides the ending, and it never existed before.
- Mabrelle lives and works in Riverwood, but she is in Whiterun in five of the six steps.

So the judge fixes the version that it has picked. It already knows some of the problems from its list of pros and cons. It first lists what is wrong, and then changes only that. The list comes first because a language model that is simply asked to improve a text tends to reword all of it.

- **What it may do:** explain something, such as why somebody has come to a place, or change a detail. In the example, Mabrelle could use her own live stream from Day 53 instead. Everybody has seen it, and in it, Mikael waves the pages at the camera.
- **What it may not do:** rewrite the core plot, or change who takes part. The prompt asks for small changes only. Mantella checks that the people are the same. Whether the story ends is up to the writer: if the judge changes it, Mantella ignores that. It cannot check whether a failure has become a success.
- **Earlier steps stay as they are,** because people already remember them. The judge may not claim afterwards that something happened in them. This matters most, because inventing something is the easiest way to close a loophole, and it is how the recording got into the story.
- **Loose ends are only a problem in the ending.** Before that, they give the next step something to work with.

The answer contains only the fields that the judge has changed. Mantella puts them into the picked version, and leaves the other fields as the writer wrote them. The memories are written from the fixed version, and every later request contains only this version.

This cannot catch everything. The judge is a language model as well, and it can miss a loophole. It also cannot undo what earlier steps have already established: it can give Mabrelle a good reason for her fifth visit, but the four others have already happened.

## What the game does not know

The game does not know about the stories. If something in a story should be visible in the game, the player can see that it is not true. For example, Olfrid could forbid his son to visit the Bannered Mare. But in the game, Jon would still sit there every evening.

**Only one thing is forbidden: nobody may change where they live or stay for good.** All three prompts say so, and the judge checks it once more in every ending. This would be the most visible contradiction, because the player would meet this person in the old place every day.

Everything else is left to the language model. Mantella does not search the texts for forbidden words. In a test with a short list of such words, 21 of 113 versions contained one, and nearly all of them were harmless, for example a sabre cat that is dead. The check would also only work in the language of the list.

## Part four: how the people in the game know about it

### What a person receives

When a conversation starts, Mantella already sends the language model what a person remembers. The stories are part of these memories, so nothing has to be added. The game itself never shows a story on the screen. The player only finds out about it by talking to people.

This is what Hulda would have among her memories on Day 47:

> - Brenuin got drunk at the Bannered Mare, and told Hulda that Idolaf Battle-Born pays him to watch Jon. She has not told anybody.
> - Hulda warned Olfina that Jon is being watched. Olfina was frightened, and thanked her. Hulda believes that Olfina owes her a favor. She wants to keep this between the two of them.

If somebody wants to keep something to themselves, the entry says so. Without this, people would tell the whole story to every stranger, and there would be nothing left to discover.

### Where else it shows

Mantella already has features that read these memories, so the stories show up there without extra work:

- **NPC Events**, in which people near the player act out a scene of their own, may turn a story into a scene. The player could be sitting in the Bannered Mare when Jon and Brenuin start whispering about money.
- **NPC Initiative**, in which somebody walks up to the player because they have a reason to talk, may choose somebody who needs help with their story.
- **Private Thoughts and Personal Reflection** are written with the memories in mind, so a story can change how a person feels about their life.

### After a story ends

The last step adds an entry like every other step, and it also contains what stays behind for this person. Jon would keep this:

> Idolaf Battle-Born accused Jon of gambling, in front of the whole family. Jon admitted to it, although it was not true, so that nobody would find out about Olfina. His father has thought less of him since then.

Nothing else has to be done. When the memories of a person become too long, Mantella shortens them, as it already does today. The steps of an old story then become one or two sentences, together with everything else that happened a long time ago.

## Part five: when somebody interrupts the story

A story does not run on rails. The player may tell somebody the truth, warn somebody, or lie to them. Two people from the story may happen to meet in a scene of NPC Events. Somebody may die. The story has to react to this.

### The basic rule

What has happened never changes. What comes next has not been written yet, so it can always react to what happened in the meantime.

### Conversations

When a conversation ends, Mantella already saves a summary of it in the memories of everybody who was there. The request for the next step contains everything that the people in the story remember. So the language model sees both what happened in the story and what these people talked about, and it writes a step that fits both. No additional request is needed.

It makes no difference who was talking:

- the player and one person from the story;
- a group, with or without the player;
- people in a scene of NPC Events;
- two people who talk to each other while the player only listens.

If somebody uses the action ShareConversation to pass news on to a person who is not there, that person remembers it too, so the story can also react to this.

Most conversations have nothing to do with the story. The prompt says that they should then be ignored.

### An example

It is Day 47. Three steps have happened. Brenuin has been paid by Jon to lie to Idolaf. Mantella only knows that step 4 is due on Day 49.

Now the player, whose character is called Ado and who has heard about this, says to Idolaf: "Your beggar takes money from Jon as well. Do not believe a word he says."

1. The conversation ends. As always, Mantella saves a summary in Idolaf's memories: "Ado told Idolaf that Brenuin also takes money from Jon. Idolaf was furious, and wants to see for himself."
2. On Day 49, step 4 is due. The request contains this memory.
3. The language model writes: Brenuin tells the lie about the gambling. Idolaf pretends to believe it, and waits outside the inn himself that night. He sees Jon with Olfina.

Without the warning, Idolaf would have believed the lie. The player has turned the story around with one conversation, and can see the result a few days later.

### When a conversation settles the story

The player could also tell Idolaf the whole truth about Jon and Olfina, or convince him that he is destroying his own family. Then the goal is reached, or Idolaf no longer wants it. The prompt says that the story must end in this case, so the next step becomes the ending, even if the story could have gone on.

### What people believe

The player can also lie. Mantella does not decide whether something is true. If the player tells Idolaf that Olfina is a spy for the Stormcloaks, and Idolaf believes it, then he acts on it in the next step, although it is wrong. Whether he believed it can be seen from the summary.

### When somebody outside the story learns something

If the player tells Nazeem about the beggar and the purse, Nazeem remembers it, but he is not part of the story, so nothing changes for now. If he happens to be one of the four people who could join a later step, the language model sees what he knows, and he can come into the story because of it.

### What the story does not notice

- **Very short conversations.** Mantella only saves a summary of a conversation with at least five messages. If the player only says one sentence to Idolaf and leaves, he does not remember it, and the story does not react to it.
- **What the summary leaves out.** A summary is short. If it does not mention the warning, the story does not know about it.
- **What was said, if conversation summaries are turned off.** Then nobody remembers conversations. A story only knows that somebody who wanted to talk to the player, or waited for them, has done so.

### Interruptions by something that happens in the game

| What happens | What the story does |
| --- | --- |
| The main person dies | The story ends at once. Everybody remembers what happened until then. |
| Somebody else in the story dies | The next step is written without that person, and the others know about the death. If nothing makes the goal hard to reach any more, the next step is the ending. |
| A quest changes the situation, for example when Whiterun falls to the Stormcloaks | Mantella changes the bios or the memories of the people who know about it, as it already does today. They are sent with the next step, so the people in the story may react to it. |
| Somebody in the story begins to travel with the player | This person does not act in the coming steps. If it is the main person, the story waits until they no longer travel with the player. While it waits, it does not count as one of the stories that run at the same time. |
| Somebody in the story stops traveling with the player | They can act again in the next step. |
| Somebody in the story no longer exists, because the player removed a mod | The same as a death, but the others are not told that this person died. |
| The player puts somebody in the story on the list People to Leave Out | The same as with somebody who no longer exists. |

Mantella learns about deaths and followers from the answers of the game before each step. Today, it learns about quests when a conversation begins and when the player speaks. The daily message brings this information as well, so that the stories also know about quests when the player has not talked to anybody. If a quest is not covered by the quest tags, Mantella does not learn about it at all.

**Why followers are left out.** A follower is with the player all day. If a story said that this person spent the evening plotting in Whiterun, the player would know that it is not true. So people who are traveling with the player are never drawn for a new story, and do not enter a story in a later step.

## Part six: what can go wrong, and what happens then

| Situation | What happens |
| --- | --- |
| The language model does not answer, or the service is down | The stories stay as they are. Mantella tries again in the next daily check, and the step happens a day later. If the player loads a save from the same day, Mantella tries again right away, but only what is missing. |
| One of the three versions does not follow the form, or breaks a rule | The judge picks one of the others. If none is left, there is one more attempt with the reason. After that, Mantella waits for the next daily check. |
| The player closes the game while a step is being written | Mantella finishes the step and saves it, as long as Mantella itself stays open. |
| The player closes Mantella while a step is being written | That step is lost. It is written again when the next message from the game arrives, for example when a save is loaded, even on the same day. Everything that was already saved remains. |
| The player loads an older save | The stories go back to that day as well. What happened later in them is taken out of people's memories until that day comes again. See below. |
| Many days pass at once | Only the step that is due happens in each story, and not all those that would have had time. See below. |
| The player skips day after day, several times in a row | The stories move on with the days. See below. |
| The player starts a new character | The new character has stories of their own, if the name is different. For a new character with the same name, the player has to choose another World ID, as they already have to for the memories. |
| Somebody in a story dies in the game | Part five explains this, together with all other interruptions. |
| Conversation summaries are turned off | The stories work anyway, and people still come to the player and wait for them. But they cannot react to what was said, because nobody remembers it. |
| The player turns World Stories off | Nothing new is written by itself. The buttons still work, because whoever presses one wants a story. People still remember what has already happened. The stories stay saved, and continue when the setting is turned on again. |
| The bios and memories are too long for the language model | Mantella first leaves out people who are only suggested, one after the other. Nobody who is already part of the story is left out. If it is still too long, the story waits, and the World tab says why. |
| The language model runs on the player's own computer | Many such programs can only answer one request at a time. If a step is written during a conversation, an answer in the conversation may take longer. |

Some of these need more explanation.

### The player loads an older save

This happens all the time, for example whenever the player's character dies. Mantella notices it because the day in the game is suddenly earlier than before. The message that the add-on sends when a save is loaded contains the day, so Mantella knows it before the first conversation. It also says if no conversation is running in this save. If the player dies in the middle of a conversation, Mantella then knows that it is over, and the stories of these people go on.

**The stories are not deleted. They go back to that day.** Suppose the player has reached Day 60, and loads a save from Day 45:

1. **In the file with the stories, nothing is deleted.** `world_stories.json` still contains every step with its day and the text of every entry. The steps after Day 45 now simply wait until their day comes again.
2. **In the memories, the entries are deleted.** Mantella goes through the memory files of the people in these steps, and removes every entry from a story whose day is after Day 45. It recognizes them by the line above them, such as `[Story 7, Step 3]`. Nothing else in the file is touched. Nobody knows about these steps any more.
3. **When Day 46 comes again, the entries are written back.** Mantella takes them from the file with the stories and adds them to the memories again. No request is needed for this.

**An example.** Step 3 happened on Day 46. Hulda's memory file contains the entry "Hulda warned Olfina that Jon is being watched", with the line `[Story 7, Step 3]` above it. The player loads a save from Day 45, and this entry disappears from her file. Her entry from Day 44 stays. When the player reaches Day 46 again, the entry comes back.

If the player has changed the text of an entry in the Bio Editor, Mantella keeps the changed text in the file with the stories before it removes the entry, and writes that text back.

This has three advantages. Nothing has to be written a second time, so it costs nothing. A player who only looks into an old save for a moment, and then continues with the newest one, does not lose any story. And a player who dies again and again in the same cave does not cause a single request.

**If several days pass at once after this,** all steps that were already written and whose day is over come back together, because they need no request. After that, only the next step is written, as always.

**This also works in two special cases.** If World Stories is turned off, the entries are still removed and written back, because this needs no request. If Mantella was not running when the older save was loaded, it notices the earlier day in the next message from the game or in the next conversation.

**If the player does something different this time,** the later steps must not simply come back. Mantella uses a simple rule: if somebody from this story has had a conversation since the older save was loaded, the later steps of the story are deleted. From then on, they are written anew when they are due, like in any other story. Steps that the player had written with **Write to the End** are an exception: they stay as they are. Stories that began later are deleted as well if somebody from this story is in them, because they may build on an ending that no longer happens.

**If the world is different in the older save,** the later steps must not contradict it. Before a step comes back, Mantella compares it with what it knows about the game now. If somebody in it is dead, does not exist or is traveling with the player, or if a quest that is part of somebody's bio has a different result than before, this step and all later ones are deleted, and written anew when they are due. Here as well, stories that began later with somebody from this story are deleted.

**If somebody is alive again in the older save,** their story goes on. Suppose Idolaf had died, his story had ended, and Hulda from this story had begun a new one after it. The player loads a save from before his death. If he stays alive this time, Hulda's new story is deleted when its day comes, because nobody can be in two unfinished stories. If he is dead again, it comes back.

**What cannot be undone:**

- **Conversations.** Mantella keeps the memories of conversations when an older save is loaded. This is how it works today. If the player warned Idolaf on Day 50, he still remembers it on Day 45, and the story can react to it earlier than it should.
- **Shortened memories.** If the memories of a person were shortened after Day 45, the story is part of the new text and cannot be taken out. This person knows about it too early. Mantella remembers this, and does not add the same entry a second time.
- **Hours.** The stories only know days. If the player loads a save from the morning of the same day, nothing changes, unless the service did not answer on this day. Then Mantella tries again.

### Many days pass at once

The player waits for a month, sits in prison, or uses a mod that skips time. Suppose it is Day 41. The next step of a story is due on Day 44, and the player skips to Day 70.

1. The next step happens now, and gets Day 70 as its day. Only this step is written, even if several would have had time to happen. The step after it follows one or two days later, as always.
2. Mantella does **not** fill the time in between. For the people in the story, there was simply a long pause.
3. The request says how many days have passed, so that the step does not begin with "the next morning".

So a story moves forward by as much as on a normal day, no matter how many days are skipped. If a story has reached its ending, one new story takes its place, and not one for each week that has passed. If Mantella filled the whole month instead, it would have to send far more than a hundred requests at once, for steps the player had no chance to notice or change.

### The player skips day after day

Many players wait 24 hours, and then again, and again. Every new day is a new check, and the stories move on with it, however short the time is on the player's own clock. At the start, only the days in the game count.

**If a new day comes while Mantella is still writing,** it remembers this day, and does the next check when it has finished. If several days have passed by then, it does one check for the newest of them, as if they had all passed at once. Nothing is written twice, and no two checks run at the same time.

Every check can cost money, so ten days that are skipped one after another can cost as much as ten days of playing. Whoever does not want this can set **Pause Between Checks (Real Minutes)**. Mantella then remembers the newest day, and does one check for all skipped days when the pause is over.

### Something changes while the language model is still writing

A request can take a minute, and the player does not wait for it.

- **Days pass in the meantime.** The step gets the day on which the answer arrives. Otherwise, a person could suddenly have been through something yesterday that they did not mention when the player spoke to them.
- **A conversation begins in the meantime.** The step still counts. The people in the conversation only remember it afterwards, so nobody suddenly knows more in the middle of it. Everybody else remembers it right away, and already knows it if they join the conversation later.
- **The story has changed since the first request was sent,** for example because the player loaded an older save. The answer is thrown away.
- **The player loads a save of another character.** The answer is saved with the character to whom the story belongs.

### Knowing who is dead

Before each step, Mantella asks the game about everybody in the story. If somebody dies in between, Mantella learns about it before the next step, or earlier through the quest tags.

## The prompts

There are three prompts: two for the writer, and one for the judge. They describe what a story needs, but suggest no ideas for it, because a language model tends to copy every idea it is given. Earlier versions have been tried out with complete stories (see "Stage two" in the plan). Words in curly brackets are filled in by Mantella. Headings that begin with ## separate the parts of a prompt.

**The newest texts are in [world-stories-player-doc.md](world-stories-player-doc.md#the-texts-of-the-prompts).** Those below are the ones from the first trials, before the player had a part in the stories, before the judge chose the day, before a story only went on or ended, and before Your Idea. They are kept because the results in "The plan" belong to them.

A request has two parts: the prompt, and the answer format, which tells the language model which fields to fill in and what belongs in each of them. The player can edit both on the Prompts tab. Each prompt is followed there by its answer format, for example "World Stories: Judge Answer Format" after "World Stories: Judge Prompt". It works like any other prompt: it has a preview, can be set back to the built-in text, and can be different in each prompt profile.

- **The explanations** in the fields and the sentences at the top can be changed, for example to get longer memories.
- **The names of the fields** have to stay, such as `memories`, because Mantella looks for them in the answer. If one is missing from the text, Mantella refuses to use it and says which one, as it does with an unknown variable in a prompt.
- **The field `pros_and_cons` can be deleted.** The language model only uses it to think, and Mantella does not need it.
- **New fields do no harm.** Mantella ignores them.
- **Conditions work here too.** The Judge Prompt and its answer format know `new_story`, which is true when the story is just beginning, so the judge picks its first step. The prompt and the answer format of Who Waits for You know `story_is_over`. Three more belong to Your Idea (see "The conditions in the prompts").

**The description of the world is not part of the prompts that come with Mantella.** The part "About the World" below describes a Skyrim with a portal to our time, and belongs to one player's own prompts. It is shown here because all trials used it. In the prompts that come with Mantella, this part is missing, and the stories take place in the normal Skyrim. Players who have changed their world write it into their own version of the prompts. They can also use a shared section there, such as `{world_lore}`.

The page "World Stories in one example" shows the same three requests with their real contents instead of the words in curly brackets, for the story about Idolaf.

### The prompt that creates a story

```text
## Core Task
You are creating three different stories that take place in Skyrim. {player_name} should not be involved.
The main person of each story is {main_person}. Write one story for each of the three drives below. The drive is what makes the main person act. It is only a starting point: the rest of the story comes from who these people are.
The stories are alternatives to each other: only one of them will be used, and none of them knows about the others.

## Possible Drives
{drives}

## Who Takes Part
- Take as many people as the story needs, but at least one besides the main person. Nobody is there only to be mentioned.
- Under "Other People" are up to {most_people} people who have something in common with the main person, such as where they live or a group they belong to. Use those who fit, and leave the others out.
- You may also use people who are not on that list, if they fit better. They must be people who really exist in Skyrim or are mentioned below. Never invent a person. Write their full names.
- These people cannot take part: {unavailable_people}.

## What Makes a Good Story
- A good story has a person who wants something specific, for a reason that comes from their own life or their own motivation, and a real obstacle or conflict that makes it hard to get. You can be creative about the obstacle or conflict. Characters act from believable motives, not cartoonish villainy.
- Use common sense and do not force the plot. Events must happen naturally. Every character needs a real reason to be in a location and must act in a way that fits their personality, desires, and background as defined in their bio—never make someone show up somewhere or do something just because the story needs it.
- Make the story gripping and engaging. Create real tension, intrigue, or personal stakes from the start so the reader actually wants to see what happens next—avoid flat, mundane, or predictable setups
- Let characters be flawed, self-interested, stubborn, petty, or messy in ways that fit their bio and the drive of the story. Do not sanitize the story or force polite, wholesome conflicts. Match the tone to the situation

## Rules
- The story begins because something particular has just happened. It must be one event, and not a mood or a situation that has lasted for a while.
- Everybody else in the story wants something of their own, which would matter to them even without the main person. Wanting to stop or to help the main person is not enough.
- Do not claim that people know each other if nothing says so. If they are strangers, say how they come to deal with each other.
- The goal must be specific: something the main person can clearly achieve or fail to achieve, driven by their own desire and personality.
- Do not repeat what already happened in the past. Write something new and different.
- No permanent location change after the story ends.

## The First Step
- The first step happens today. It is the first attempt by the main person to try to reach the goal, and it involves other people too. Tell it in full, like a summary of a conversation: a whole paragraph with the important details, the result, and more if it needs more. Be concrete about where it happens and what happens.
- Do not set a deadline for anything, because the next step happens {shortest} to {longest} days after this one.
- Do not write how the story ends, and do not plan any steps after the first one.

## The Main Person
{main_person_bio}

## Other People that might get involved
{people}

## About the World
=== WORLD LORE: THE CONVERGENCE ===
Approximately 200 years ago, a catastrophic but non-destructive magical event known as The Convergence permanently fused the plane of Mundus (Tamriel/Skyrim) with the planet Earth. Most scholars blame a failed Dwemer aetherical experiment whose resonance finally triggered centuries later

## The Seams (Portals):
- Two permanent portals(the Seams) connect Skyrim to Earth. One is located in Whiterun, the other in Solitude.
- Regular travel is largely the domain of the wealthy, noble, or commercially privileged due to the expensive transit fees

## Culture:
- Earth culture, technology, music, food, social media, and global news are now completely normal parts of life in Skyrim — not exotic, not remarkable. Just background noise. People already adapted to it a long, long time ago.
- Citizens of Skyrim follow Earth news, trends, and pop culture the same way anyone follows foreign news: casually, selectively, and with their own local spin on it.

## Technology & Goods:
- Smartphones, TVs, internet access, modern food, and other basic modern goods are common and widespread in skyrim.
- Modern transportation does not exist in Skyrim. The energy infrastructure simply never made it across
- Modern weapons are banned by Earth. No guns in skyrim.
- Do NOT refer to modern items as “Earth” or "imported".
=== END OF WORLD LORE ===
```

#### The answer format for this prompt

```text
## Answer Format
Answer with one JSON object and nothing else. The text in each field below only explains what belongs there. Fill in every field with your own answer instead. Do not use double quotation marks inside the texts. Write the texts in {language}. Leave the names of the fields, the people and the drives exactly as they are given.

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

### The prompt that writes the next step

```text
## Core Task
You are continuing a story that takes place in Skyrim. {player_name} should not be involved in this step.
Write three different versions of the next step of the story. Each version is one event that follows from what has happened so far. The versions are alternatives to each other: only one of them will be used, and none of them knows about the others. The events themselves must be different, not only the way they are told.
This is step {step_number}. The story can have {last_step} steps at most, so step {last_step} is always the ending.
The last step happened on Day {last_day}. This step happens on Day {this_day}, {days_since} days later.
What happens in this step: {result}

## The Story
{story}

## What Has Happened So Far
{steps}

{changes}

## Who Takes Part
- Take as many people as this step needs. Not everybody from the story has to take part. Nobody is there only to be mentioned.
- Bring in new people only if this step needs them. Under "Other People that might get involved" are some who live in the same region. Use those who fit, and leave the others out.
- You may also use people who are not on that list, if they fit better. They must be people who really exist in Skyrim or are mentioned below. Never invent a person. Write their full names.
- These people cannot take part: {unavailable_people}.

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
- No permanent location change after the story ends.

## This Step
- Tell this step in full, like a summary of a conversation: a whole paragraph with the important details, the result, and more if it needs more. Be concrete about where it happens and what happens.
- Do not plan any steps after this one.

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

## People in the Story
{people}

## Other People that might get involved
{possible_new_people}

## About the World
=== WORLD LORE: THE CONVERGENCE ===
Approximately 200 years ago, a catastrophic but non-destructive magical event known as The Convergence permanently fused the plane of Mundus (Tamriel/Skyrim) with the planet Earth. Most scholars blame a failed Dwemer aetherical experiment whose resonance finally triggered centuries later

## The Seams (Portals):
- Two permanent portals(the Seams) connect Skyrim to Earth. One is located in Whiterun, the other in Solitude.
- Regular travel is largely the domain of the wealthy, noble, or commercially privileged due to the expensive transit fees

## Culture:
- Earth culture, technology, music, food, social media, and global news are now completely normal parts of life in Skyrim — not exotic, not remarkable. Just background noise. People already adapted to it a long, long time ago.
- Citizens of Skyrim follow Earth news, trends, and pop culture the same way anyone follows foreign news: casually, selectively, and with their own local spin on it.

## Technology & Goods:
- Smartphones, TVs, internet access, modern food, and other basic modern goods are common and widespread in skyrim.
- Modern transportation does not exist in Skyrim. The energy infrastructure simply never made it across
- Modern weapons are banned by Earth. No guns in skyrim.
- Do NOT refer to modern items as “Earth” or "imported".
=== END OF WORLD LORE ===
```

In place of `{changes}`, Mantella puts what people in the story have learned since the last step (see [world-stories-player-doc.md](world-stories-player-doc.md#what-is-new-since-the-last-step)), and who has died or is traveling with the player, below the heading "Who Is Not There Any More". If there is nothing of this, it is empty.

In place of `{last_step}`, Mantella puts the number from the setting Most Steps per Story, 6 at the start. If the player has pressed **End This Story**, it puts the number of this step instead.

In place of `{result}`, Mantella puts one of these sentences. The dice choose among the results in the table on the World tab. These are the three that come with Mantella. After two plot twists, the third sentence is not used again in this story, unless the player has changed the limit:

- The person who acts gets what they were trying to get with this step.
- The attempt fails, and the situation becomes worse or more difficult.
- A plot twist happens, and the story changes direction.

If the story has to end with this step, Mantella does not roll the dice, and puts this sentence:

- Nothing is decided in advance. This is the ending, and it must follow from what has happened.

#### The answer format for this prompt

```text
## Answer Format
Answer with one JSON object and nothing else. The text in each field below only explains what belongs there. Fill in every field with your own answer instead. Do not use double quotation marks inside the texts. Write the texts in {language}. Leave the names of the fields and the people exactly as they are given. For story_status, write one of the three given answers in English.

{"versions": [
 {"why_now": "what happened earlier that causes this step, who acts because of it, and what they hope to gain",
  "what_happens": "this step: where it happens, what happens, and the result, told in full",
  "story_status": "goes on, goal reached, or goal not reached",
  "people": ["full name of everybody who takes part in this step or learns something from it"]},
 the second version, with the same fields,
 the third version, with the same fields]}
```

### The prompt that picks the best version

This is the prompt for the judge. It is used for new stories and for every later step.

```text
## Core Task
You are the editor of a story that takes place in Skyrim. Below are different versions of {task}. Only one of them will be used.
First, list the pros and cons of each version. Then compare all of them and pick the best one. Then fix what does not make sense in it. Then write what each person in it experiences from their pov afterwards.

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
- Loose ends may stay open while the story goes on. If the story ends with this version, tie them up.
- If the story ends on this step, check the ending: make sure no one permanently changes their location.

## What People Remember
- For everybody who took part in the version you picked or learned something from it, write what they experienced from their pov, in the third person and with names. This is a whole paragraph, like a summary of a conversation. If they would keep it to themselves, say so.
- Use plain language; you are documenting what happened; that’s all, no purple prose. Be concise.
- Write only what this person saw, did, heard or felt. They do not know what happened where they were not.
- Do not add events that are not in the fixed version, and do not mention the other versions.
- Do not use day numbers. Say it the way people would.
- If the story ends with this version, something stays behind that this person will still care about later. Say what it is, and toward whom they feel it.

## The story so far
{story_so_far}

## The Versions
{versions}

## The People
{people}

## About the World
=== WORLD LORE: THE CONVERGENCE ===
Approximately 200 years ago, a catastrophic but non-destructive magical event known as The Convergence permanently fused the plane of Mundus (Tamriel/Skyrim) with the planet Earth. Most scholars blame a failed Dwemer aetherical experiment whose resonance finally triggered centuries later

## The Seams (Portals):
- Two permanent portals(the Seams) connect Skyrim to Earth. One is located in Whiterun, the other in Solitude.
- Regular travel is largely the domain of the wealthy, noble, or commercially privileged due to the expensive transit fees

## Culture:
- Earth culture, technology, music, food, social media, and global news are now completely normal parts of life in Skyrim — not exotic, not remarkable. Just background noise. People already adapted to it a long, long time ago.
- Citizens of Skyrim follow Earth news, trends, and pop culture the same way anyone follows foreign news: casually, selectively, and with their own local spin on it.

## Technology & Goods:
- Smartphones, TVs, internet access, modern food, and other basic modern goods are common and widespread in skyrim.
- Modern transportation does not exist in Skyrim. The energy infrastructure simply never made it across
- Modern weapons are banned by Earth. No guns in skyrim.
- Do NOT refer to modern items as “Earth” or "imported".
=== END OF WORLD LORE ===
```

In place of `{task}`, Mantella puts "a new story about Idolaf Battle-Born, each with its first step", or "step 4 of the story below, which happens on Day 49, 3 days after the last step", with the real name and numbers. The judge needs the days to notice when something could not have happened in that time. For a later step, the planned result follows in brackets, for example `(planned result: "The attempt fails, and the situation becomes worse or more difficult.")`, so that the judge notices when a failure reads like a success. In step 6, there is no planned result.

In place of `{story_so_far}`, Mantella puts the form of the story and all steps so far, below the smaller headings "The Story" and "What Has Happened So Far". The text of `{changes}` follows, if there is any, so that the judge knows it as well. For a new story, it puts "Nothing yet. This is a new story."

In place of `{versions}`, Mantella puts the versions that have passed its checks, in random order and with the numbers 1, 2 and 3. Each one is shown with the names of its fields, because the judge uses these names when it fixes something.

#### The answer format for this prompt

```text
## Answer Format
Answer with one JSON object and nothing else. The text in each field below only explains what belongs there. Fill in every field with your own answer instead. Do not use double quotation marks inside the texts. Write the texts in {language}. Leave the names of the fields and the people exactly as they are given.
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
   "text": "what this person experienced from their pov, in the third person and with names, as a whole paragraph"}]}
```

### What is sent after a rejected answer

If none of the three versions passes Mantella's checks, or if the answer of the judge cannot be used, Mantella sends the same request again, followed by the rejected answer and this text:

```text
## Your Last Answer Was Rejected
It was rejected for this reason:
{reason}

Write a new, complete answer in the same format that solves this.
```

In place of `{reason}`, Mantella puts one sentence for each check that failed, for example "Halvar the Cooper takes part, but nobody with this name exists in the game. Use somebody else." If the answer could not be read, the sentence is "The answer could not be read. It must be one JSON object with exactly the fields that were asked for."

### What Mantella fills in

- **`{main_person}`:** the name of the person whom Mantella has drawn as the main person.
- **`{main_person_bio}`, `{people}` and `{possible_new_people}`:** the name of each person as a heading. Below it come the whole bio and everything the person remembers, just as Mantella sends them in a conversation. Only what people in the story have remembered since the last step is in `{changes}` instead. So they already contain what has changed through quests, the person's conversations, and what they have been through in stories. There is one difference: every memory shows its day, if it was saved with one, such as `[Day 44]`. In a conversation, only the newest one does, unless the player has changed this. The writer needs the days to see what has happened since the last step. In the request for the next step, `{people}` is everybody who has been part of the story so far, which means everybody who has an entry for their memories from it, or is in the form. In the request for the judge, it is everybody who has been part of the story so far, and everybody who takes part in one of the versions. Headings inside a bio are made smaller, so that they are not mistaken for a new part of the prompt. If the player has chosen sections of bios that Mantella should leave out, under "Bio Sections to Exclude", they are left out here as well.
- **`{story}`:** the form with its names, as shown under "What the language model has to answer". The first step is left out, because it is already part of `{steps}`.
- **`{steps}`:** for each step, its day, how it turned out, and what happened.
- **`{unavailable_people}`:** people who are traveling with the player, and people who are part of another running story. From the hold of the story, also those of whom Mantella knows that they are dead, and those on the list People to Leave Out.
- **`{most_people}`:** the number from the setting People Suggested for a New Story, 7 at the start. If fewer were drawn, it stays the same, because the prompt says "up to".
- **`{drives}`:** the name and the sentence of each of the three drives, one per line.
- **`{step_number}`, `{this_day}`, `{last_day}` and `{days_since}`:** the number of this step, its day, the day of the last step, and the days between them.
- **`{shortest}` and `{longest}`:** the two numbers of the setting Shortest and Longest Time Between Steps, 1 and 5 at the start.
- **`{player_name}`:** the name of the player's character.
- **`{language}`:** the language that is chosen in Mantella's settings, so the memories are written in the language in which the player plays.

## What the player sees on the World tab

The settings page has a tab called **World**, with three tabs inside it:

- **Stories:** World Stories. What is going on comes first, and what is only set up once comes last: the switch, a short description (folded), the state of the last check, **For You**, the list of stories, and then four folded parts: **Start a story yourself**, **Settings**, the table of drives and the table of results. Most players come to read, and stories begin by themselves, so starting one is not at the top.
- **Events:** World Events, in the same order.
- **Where People Live:** the tags of each hold and the people without a home tag. This counts for both.

**The settings are in lines,** like the models on the Large Language Model tab: a line for each topic, with a few short boxes. The question mark next to a box shows the full name of the setting, what it does and its default value.

Everything that already has a place in Mantella stays there:

| What | Where |
| --- | --- |
| The two language models, one for the writer and one for the judge | The Large Language Model tab, with the other language models |
| The prompts and their answer formats | The Prompts tab, with the other prompts |
| The buttons that start a story about a character or a tag | The Bio Editor and the Tag Editor |
| The log | With the other log topics |

Below the switch is **What it does**, with a question mark in front, which unfolds the description. Then comes a panel with three fields next to each other. **Playthrough** says which one the tab is about, for example "Ado1". This is the one that was played last, as in the Bio Editor. **Today in your game** is the day, for example "Day 45", counted from the beginning of the playthrough. **What happened last** says what Mantella did in its last check and when, for example "Yesterday: step 2 of The Beggar's Purse was written", or what went wrong: nobody in this hold can be in a story, or the language model did not answer. On a day with nothing to write, which is most days, the field is left out. Before the first check, it says when Mantella looks for something to write. If it sent an empty answer, the line says why, as far as the service tells: the model has used up its limit of tokens, a content filter has blocked the answer, or the service takes no more requests. Otherwise, a player who has turned World Stories on would have no way to find out why no stories appear.

If something keeps people from coming to the player, for example because World Stories is turned off, it stands under the panel on a yellow strip.

**The settings:**

| Setting | Value at the start | What it does |
| --- | --- | --- |
| Enable World Stories | Off | Turns the whole feature on or off. While it is off, Mantella writes nothing by itself, and never asks the game about anybody. The buttons still work. |
| Stories at the Same Time | 3 | How many stories run at once. There is no upper limit. If the player lowers the number, the stories that are running still come to their end. |
| Additional Stories in a New Hold | 2 | How many more stories than that can start when the player has moved to a hold where no story is running. With 0, a new hold has to wait until a story somewhere else has ended. |
| Most New Stories per Day | No limit | How many new stories Mantella starts by itself on one day in the game. Without a limit, it fills all free places at once. With a limit, the beginnings and the costs are spread over several days. |
| People Suggested for a New Story | 7 | How many people Mantella suggests besides the main person, from 1 to 20. The language model picks those who fit. More people give it more choice, but every one adds a whole bio and their memories to the request. |
| New People Suggested for Each Step | 4 | How many people from the same hold could join in each later step, from 0 to 20. With 0, only people whom the story already mentions, or whom the language model brings in itself, can join. Each one makes the requests longer as well. |
| Most Steps per Story | 6 | The last possible step is always the ending. At least 2, with no upper limit. The language model can end a story earlier. Fewer steps make shorter and cheaper stories. With many steps, a story has more room, but may be stretched. A change counts for new stories. |
| Shortest and Longest Time Between Steps | 1 and 5 days | How many days in the game pass between two steps. The judge chooses the day that fits the story, between these two. Whoever already has a saved value keeps it, such as the 2 days that were the longest time before. With 0 as the shortest time, the next step can happen on the same day. Longer times make the stories slower and cheaper, and leave more time to change them. |
| Pause Between Checks (Real Minutes) | 0, no pause | For players who often skip many days and do not want to pay for every one of them. With 15, for example, at least fifteen minutes on the player's own clock pass between two checks. Days that are skipped in the meantime are checked together afterwards. |
| People I Want Stories About | Empty | The main person of a new story is drawn from this list, if somebody on it lives in the hold where the player is. |
| People to Leave Out | Empty | These people are never part of a story. |
| People Without a Home Tag | | Not a setting, but a list. It contains the characters whose bio the player has written, and who have no tag that says where they live. Mantella does not draw them. |
| Your Tags for Each Hold | Empty | One line for each hold. Next to the tags that come with Mantella, the player can type in their own, separated by commas. People with one of these tags live in this hold, and can be drawn for a story together. |

**The language models** are chosen on the Large Language Model tab. World Stories has two of its own, and does not use the one for the summaries:

| Setting | What it does |
| --- | --- |
| World Stories Writer | Invents the three versions of every new story and every step. |
| World Stories Judge | Picks the best version, fixes it, decides when the next step happens, and writes what people remember. |

Each of them has its own service, model and parameters, like the other language models on this tab. The player can choose the same model for both, or two different ones, for example a creative one for the writer and a careful one for the judge. At the start, both are set to OpenRouter's free model, `openrouter/free`. The trials used other models, so we do not know yet how good its stories are. The answers are long, so the parameters allow 32,000 tokens for an answer at the start.

**The prompts** and their answer formats are edited on the Prompts tab. They can have several versions and use shared sections, like every other prompt.

**The drives.** Below the settings is a table with all drives. At the start, it contains the twenty-eight that come with Mantella, and all of them are ticked. Here are four rows of it, after a player has made changes:

| Use | Drive | What it means |
| --- | --- | --- |
| ☑ | Pride | They cannot bear to look small, or want to be respected. |
| ☑ | Money | They need it, owe it, or want more of it. |
| ☐ | Boredom | Their days feel dull and uneventful, so they look for something to occupy or amuse them. |
| ☑ | Homesickness (added by the player) | They miss a place or a time they cannot go back to. |

- **Remove a drive:** The player unticks it, and it is never drawn again. The drives that come with Mantella stay in the table, so they can be ticked again later. Drives that the player has added can also be deleted, with the button **Delete Drive**.
- **Add a drive:** The player types a name and one sentence below the table, and clicks **Add Drive**. Next to it, the page says: "Describe the feeling or need in broad words. The language model tends to copy examples." Two drives cannot have the same name.
- **Change a drive:** The player clicks the name or the sentence, and changes it. For the drives that come with Mantella, the button **Default** brings back the original text.
- **At least three drives must stay ticked,** because every new story needs three. If only three are left, the page does not let the player untick or delete another one, and says why.

Changes count from the next new story on. Stories that are already running keep their drive as it was.

The drives that come with Mantella are only turned off, and not deleted, because of updates. Mantella saves only what the player has changed. So an update can add new drives and improve the texts that the player has not changed, and it never brings back a drive that the player has turned off.

**How a step can turn out.** Below the drives is a second table. At the start, it contains the three results that come with Mantella. Here it is after a player has added a fourth one:

| Use | Result | What the language model is told | Chance | Most per story |
| --- | --- | --- | --- | --- |
| ☑ | Success | The person who acts gets what they were trying to get with this step. | 50 | No limit |
| ☑ | Failure | The attempt fails, and the situation becomes worse or more difficult. | 30 | No limit |
| ☑ | Plot Twist | A plot twist happens, and the story changes direction. | 20 | 2 |
| ☑ | Partial Success (added by the player) | The person who acts gets part of what they were trying to get, but not all of it. | 25 | No limit |

Below the table, the page shows what the chances mean. For this example: "Of 100 steps: 40 Success, 24 Failure, 16 Plot Twist, 20 Partial Success." The two rules for the draw can change these numbers a little in a real story.

- **Change a chance:** The player types a number from 0 to 100. The numbers do not have to add up to 100.
- **Remove, add and change results:** This works as with the drives. The three results of Mantella can only be turned off, and **Default** brings back their original text, chance and limit. Results that the player has added can also be deleted. A new result needs a name, one sentence and a chance. A limit for each story is possible, but not needed.
- **At least one result without a limit must stay ticked, with a chance above 0.** Otherwise, there could be nothing left to draw in the middle of a story. The page does not let the player remove the last one, and says why.

The last possible step of a story, step 6 at the start, does not use this table, because there the language model chooses the ending that follows from the story.

**For You.** This part only shows while somebody in a story needs the player. It has one line for each of them, with the title of the story: first whoever waits for the player now, with the place and the last day, then whoever wants to talk to them, and then whoever has agreed to meet them later. With many lines, it scrolls. Why somebody waits or wants to talk is in the story itself.

**The list of stories.** It has the stories in this playthrough, both running and finished. Each one shows its title, its main person, the hold and where it stands. The list has a fixed height, about eight stories, and scrolls inside it.

**An open story takes the place of everything else on the tab.** The player clicks a story, and the switch, the list and the settings disappear until they press **← Back to All Stories**. While something is being written in the background, the player can go back or open another story, and stays there when the text arrives.

**An open story is a text to read:**

1. At the top is a panel with its title. Below the title, the fields **Main person**, **Also in it**, **Hold** and **Where it stands** are next to each other, for example "Step 3 is due on Day 47 (in 2 days)". If somebody waits for the player or wants to talk to them, this follows on a green strip, with the reason.
2. Below are the buttons **Write the Next Step** and **Write to the End**, as long as something is left to write. **Go On Without Me** joins them while somebody waits for the player.
3. Then come the steps, one below the other. Each has a heading with its result and its day, for example "Step 2 · Failure · Day 44 (yesterday)", and what happens in it. What everybody remembers is folded under each step.
4. **What the story is about** is folded. It has the drive, the tag by which the first suggested people were picked, the goal, the reason and all other texts of the form. If the main person has no more exact tag, the tag is that of the hold, for example "whiterun_hold (whole hold)". Stories from before the tag was saved show "Not known" there. If exactly the people whom the player selected take part, it says "None". A story that began with an idea shows "Your Idea" instead of a drive.

**Every button stands next to what it is about.** Those for the whole story are at the right of its title, those for one step at the right of its heading, and **+ Add somebody** is under what everybody remembers. They are small grey words, so they do not compete with the story. Before a button deletes or replaces anything, it asks right below its heading, and the question says what will be gone, for example "Delete steps 4 and 5, and go on from step 3? They can't be brought back." How it went stands in the same place.

**A text is changed where the player reads it.** They click it, and it becomes a box in the same spot, with **Save** and **Cancel** below it. See "Changing a story by hand" below.

Every day on the page also says how far away it is: "tomorrow", "in 3 days", "yesterday".

**The buttons:**

- **Start a Story** is in the folded part **Start a story yourself**, below the list. It creates a new story right away. If the fields above it are empty, Mantella draws the people as usual. With the fields, the player selects who takes part, and can write how the story begins (see "Your Idea").
- **Write the Next Step** continues the selected story immediately, without waiting until the next step is due. The step happens on the current day in the game, even if this is the same day as the last step.
- **Write to the End** writes all remaining steps of the selected story right away, for players who want to read the whole story now. It is explained below.
- **Rewind to Here** is next to every step but the last. It deletes everything that came after this step, so that the story can go on differently. It is explained below.
- **Write Again** is next to every step. It replaces the step with a new one right away. It is explained below.
- **End This Story**, next to the title, lets the story come to an ending with its next step. It is gone once the next step is the ending anyway.
- **Delete** is next to it. It removes the story, and its entries from everybody's memories, unless these memories have been shortened in the meantime. What was already said about it in conversations also stays.

The pause between checks does not count for the buttons. The first two buttons are also how we test the feature, as described in the plan below.

**Write to the End.** Only the moment of writing changes. The prompts, the dice, the judge and the time between the steps stay the same, so the story is not rushed. Suppose the first step has happened on Day 41:

1. Mantella draws the days as usual, for example Day 44, Day 46, Day 49 and Day 52, and writes the steps one after another. For the writer and the judge, each step takes place on its own day.
2. Each step appears in the open story as soon as it is written, with the words "has not happened yet". A whole story takes about five minutes.
3. In the game, nothing is known yet. On Day 44, the people in the second step remember it, on Day 46 those in the third, and so on. No further request is needed for this.

**The story then stays as the player has read it.** Conversations do not change it any more. Otherwise, a short chat with somebody in the story would throw away everything that was already written and paid for. There is one exception: if somebody in a waiting step is dead, no longer exists or travels with the player when its day comes, this step and all later ones are deleted, and written again on their days. If the main person dies, the story ends.

Until its last day, the story counts as running, and the people in it cannot be in another one. If Mantella is closed while it is writing, the finished steps stay, and the others are written on their days, or when the player presses the button again. While written steps are waiting for their day, **Write the Next Step** and **End This Story** cannot be used for this story.

**Rewind to Here.** The player reads the story about Idolaf, and does not like step 4. They press the button next to step 3:

1. The page asks whether steps 4 and 5 should really be deleted, because they cannot be brought back.
2. Mantella deletes them from the story, and removes their entries from everybody's memories. Step 3 and everything before it stay as they are.
3. The story continues after step 3. Mantella draws a new day for the next step, but never one that has already passed. The player can wait for it, or press **Write the Next Step** or **Write to the End** at once. The dice are rolled again, and the writer invents three new versions.

**Write Again.** If the player does not like step 4, they can also press this button next to step 4 itself. Mantella deletes step 4 and everything after it, and writes a new step 4 right away. The memories always change with it: the entries of the deleted steps disappear from everybody's memories, and the judge writes new ones for the people in the new step. The player can do this as often as they like, and each time costs two requests. If the day of the step has not come yet, the new step keeps it. Otherwise, it happens on the current day.

For the first step, the button invents the whole story again, because everything is built on this step: with the same main person, the same suggested people and the same three drives, but with a new goal and a new beginning. If the story came from an idea of the player, it uses the same idea and the same selected people again. All memories of the old story disappear, and the people in the new first step get new ones.

The rest of this section counts for both buttons.

This also works with a story that is over. It is then running again, even if the number set in **Stories at the Same Time** is reached. It is not possible if somebody from the steps that stay is part of another running story now, and the page then says which one.

Three things do not change: what was already said about the deleted steps in conversations, memories that have been shortened in the meantime, and other stories that began later. The writer does not know what was deleted, so a new step can turn out similar to the old one.

**Changing a story by hand.** The player clicks any text of the open story, and it becomes a box in the same spot. **Save** or Ctrl+Enter keeps the change, **Cancel** or Escape drops it. Whether it was saved, or why not, stands right under the text. Only one text is open at a time, so nothing that was typed gets lost. What everybody remembers stays unfolded after a change.

| Text | What the change does |
| --- | --- |
| The title | Only the name in the list changes. |
| The form: the goal, the reason, the obstacle, what the others want, and so on | The writer and the judge read the new text from the next step on. |
| What happens in a step | The writer and the judge read the new text from the next step on. |
| What a person remembers of a step | There is one text for each person, folded below the text of the step. The change also goes into the memories of this person, so they talk about it differently in the next conversation. |

A change in a step does not change the memories by itself, and the other way round. If the player writes that Brenuin tells everything to Ysolda and not to Hulda, they also have to change what these people remember. This is why both stand below each other. The player can also remove a person from a step, with the button **Remove From This Step** next to what they remember. With **+ Add somebody** below, they can add one, with a text of what this person remembers.

Steps that are already written do not follow the change. If the player changes step 2 and step 3 no longer fits, they press **Rewind to Here** next to step 2, or **Write Again** next to step 3. If somebody's memories have been shortened in the meantime, the page says that the change does not reach this person any more.

No request is needed for any of this, and Mantella does not check the texts.

**Starting a story from the Bio Editor.** Below the list of characters, there is a button **Start a Story About This NPC**. The character who is open becomes the main person. Everything else happens as usual: Mantella picks one of their tags, draws up to seven others with it, and draws three drives.

**Starting a story from the Tag Editor.** Under "NPCs with this tag", there is a button **Start a Story with This Tag**. The main person is drawn from the people who have the open tag, and so are the up to seven others. This works with every tag, even if it is not in the list of a hold, because the player has chosen it. With `blacksmith`, for example, it becomes a story about blacksmiths from all over Skyrim. If only one person with the tag can be in a story, this person becomes the main person, and the others are drawn as usual.

**For both buttons:**

- The story can start anywhere, not only in the hold where the player is. The four people who can join each later step come from the hold where the main person lives. If Mantella does not know this hold, it uses the one where the player is.
- The story starts even if the number set in **Stories at the Same Time** is reached. It counts as one of them, so Mantella creates no new one by itself until there is room again.
- With the button in the Bio Editor, it does not matter whether this character was the main person of another story in the last thirty days.
- The usual limits still count: nobody who is dead, traveling with the player, without a bio, already in a running story, or on the list People to Leave Out. If the story cannot start, the page says why, for example "Ysolda is already in a story: The Silver Bowl".
- It also works while World Stories is off. The story then only goes on when the player presses **Write the Next Step** or **Write to the End**. Because Mantella does not ask the game about anybody during this time, it only knows about deaths and followers from before.
- Mantella must have heard from the game at least once in this playthrough, so that it knows the day. Skyrim does not have to be running. The first step then happens on the last day that Mantella knows of.
- Mantella uses the saved bio and tags. Changes that are not saved yet are not part of the story.

## Your Idea: starting a story or an event of your own

### What it does

The player writes down how a new story or event begins, and the AI writes the rest. What the player writes is only the **lead**: the very beginning, and not the whole story. It can be about the player or about anything else.

**Why:** the world goes on by itself, and most of it has nothing to do with the player. But from time to time, the player wants something special to happen, such as a story about themselves, and wants to see how it develops. Instead of changing the prompts so that every story is a little more about the player, they can start such a story themselves.

**What stays as it is:** everything that begins by itself. The idea is only for something new. It cannot be used in the middle of a story.

### Where to find it

On the World tab, the folded parts **Start a story yourself** and **Start an event yourself**, below the lists, have four fields each:

| Field | What it does | An example |
| --- | --- | --- |
| **Main Person** | Who the story or event is about. The player selects them from a list of all NPCs, the same one as in the Bio Editor, and can type to search in it. | Ysolda |
| **Other People** | Everybody else who takes part, selected from the same list. Several people can be selected. | Carlotta Valentia, Lydia |
| **Your Idea** | How the story or event begins | "All three are secretly in love with me, and find out about each other." |
| **Tag** (optional) | Suggests other people who have this tag to the AI | Whiterun |

**The empty field Your Idea shows a hint:** "Say what the main person has to do with it." It disappears as soon as the player types. The lists of the main person and the tag begin with "(Nobody selected)" and "(No tag)", to take a selection back.

**An idea needs a main person.** The same goes for other people. If all fields are empty, the buttons draw everybody as usual. If only a tag is selected, the main person and the others are drawn from the people with this tag, as with Start a Story with This Tag in the Tag Editor.

**Who takes part in a story or event with an idea:**

| What is selected | Who takes part |
| --- | --- |
| A main person and other people | Exactly these people |
| A main person, other people and a tag | All of these people. The AI can also add others, and gets people with this tag as suggestions. |
| Only a main person and a tag | The main person, and others whom the AI chooses. It gets people with this tag as suggestions. |
| Only a main person | The main person, and anybody who fits. Mantella picks a tag as usual. |
| No main person | Nothing is written. A message asks the player to select one. |

**The tag is only a suggestion:** the AI may also choose somebody without it who fits better. Every story and every event has at least two people. If nobody with the tag can take part and no other people were selected, Mantella picks another tag.

**Without an idea,** the selected people and the tag count in the same way, and the drives are random as usual.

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
- **What the lead says about the player counts.** The AI does not make up anything else that the player does or says.

**Afterwards**

- **A story** develops by itself over the next days, like every other story. The player can still change its course by talking to the people in it.
- **An event** is told to its end, and is over on the same day.
- **The World tab shows the lead** under **What the story is about** or **What the event is about**, in the place of the drive. Writing the first step or the event again uses the same people, lead and tag again.

### Two examples

Both were written by hand.

**A story**

1. The player selects Ysolda as the main person, and Carlotta Valentia and Lydia as the other people. They write: "All three are secretly in love with me, and find out about each other." Then they press Start a Story.
2. After about a minute, the story is there. In its first step, Ysolda sees Carlotta buying a present and guesses for whom it is. Lydia, who is with Carlotta, says a little too much.
3. The next steps come by themselves on the following days. They depend on what the three do, and on what the player says to them in conversations.

**An event**

1. The player selects Belethor as the main person, writes: "Belethor tries to sell a broken lute," chooses the tag Whiterun, and presses Start an Event.
2. The AI decides who buys the lute, and what comes of it, with people from Whiterun as suggestions.
3. The event is over on the same day, and everybody who took part remembers it.

### Corner cases

| What happens | What Mantella does |
| --- | --- |
| Somebody who is selected is dead or already in another story (for an event: in another event on the same day) | Nothing is written. A message says who it is and why, and the fields stay as they are. |
| Two people with the same name are selected | Nothing is written. A message asks to select only one of them, because the AI can't tell them apart. |
| The idea names somebody who is not selected | The AI can mention them, but they do not take part in the first step. |
| Somebody who is selected does not have the tag | They take part anyway. The tag only says whom Mantella suggests to the AI. |
| The same person is selected as the main person and among the others | They count once, as the main person. |
| So many people are selected that the request is too long for the model | Nothing is written. A message says so. |
| A version leaves out somebody who is selected, or brings in somebody else although no tag is selected | It is not used. If this is true for all three, the AI is asked once more, like after other mistakes. |
| The lead says what the player does, such as "I kiss Ysolda" | It is allowed, because it comes from the player. |
| The answer of the AI fails | The fields stay as they are, so the player can try again. After a success, they are emptied, unless the player has changed them in the meantime. |
| The player has changed a prompt, and it has no `{idea}` or no `{selected_people}` | Nothing is written, because the AI would not get the idea. A message says which one is missing, and in which prompt. Without an idea and without other people, the prompt works as before. |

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

**Only the requests that create the story or event get the lead:** the one to the writer, and the one to the judge who picks from the three versions. The writer and the judge of all later steps do not get it. They only know it as part of what the story is about and what has happened so far. That is why the Next Step Prompt has no conditions.

**The whole New Story Prompt and the whole Judge Prompt, with these conditions,** are in [world-stories-player-doc.md](world-stories-player-doc.md#the-texts-of-the-prompts). The judge of a later step has the same prompt, but there, `player_idea` is never true.

**The two prompts of World Events** have the same conditions in the same places (see [world-events-doc.md](world-events-doc.md#the-prompts)). The New Event Prompt normally says that the player should not be involved. With an idea, this sentence is left out, because the idea can be about the player.

**The answer formats** use `player_idea` too. With an idea, the writer is not asked for a drive, and the judge only reads "The people stay the same" instead of "The drive and the people stay the same".

## What it costs

Every step needs two requests, one for the writer and one for the judge. This includes the first step, which is part of the request that creates the story. A story with three to six steps therefore needs six to twelve requests, plus one or two more when something is rejected. Conversations cost nothing extra.

Asking for three versions instead of one hardly costs more, because most of a request is the bios and memories, and these are only sent once. In a single test with Gemini Helium, three versions of a step cost 7 cents, and one version cost 6. The request for the judge comes on top of that. In the third trial (see "Stage two"), a story with six steps cost about 65 cents in twelve requests, and a little less than half of that was for the judge. At that time, the judge did not fix anything yet. In the fourth trial, in which it did, a story with six steps cost about 80 cents, and half of that was for the judge.

With three stories at the same time, and one or two days between steps, this is about five requests for each day in the game, or two to three steps. With Gemini Helium, that is about 30 cents for each day in the game. With ten stories, it is about 16 requests, or one dollar. With two to five days between steps, three stories only need about two requests a day, because a story then takes more than twice as long. At the game's normal speed, one day in the game takes 72 minutes of playing. Waiting, sleeping and fast travel make days pass more quickly, so they also lead to more requests, unless the player has set a pause between checks. The requests are sent even if the player talks to nobody.

The request that creates a story is long, because it contains up to eight whole bios with the settings at the start. In a test, half of them from the original game and half written by a player, they had about 12,000 tokens together, and 16,000 at most. Tokens are the pieces of text in which language models count and charge. The memories of the eight people come on top of that. The requests for the steps contain the whole bios and memories of everybody in the story and of at least four more people, so they are about as long.

The memories of the people in a story also become longer, by about one paragraph for each step in which they take part. This is as much as one conversation adds. When the memories of somebody become too long, Mantella shortens them with the model for the summaries, as it does today. With World Stories, this happens more often, and each time it is one more request.

## What we cannot promise

Mantella can make sure that a story is complete: that somebody wants something, that something makes it hard to get, that every step changes something, and that there is an ending. It cannot make sure that the story is good. That depends on the prompts and on the language model, and smaller, cheaper models will write simpler stories. This is why the plan begins with reading many stories, before anything is connected to the game.

## How this differs from CHIM

CHIM has a feature called Background Life, which gave us the idea. It asks one person at a time what they are thinking and what they want to do next. In everything I read, nothing plans a story that connects several people and leads to an ending. Its strength is that people can really walk around, work and trade in the game, if the player turns this on.

World Stories does the opposite. Nobody moves, and all the effort goes into stories that belong together and involve several people.

## The plan

### Stage one: create stories, without the game

We build:

- the choice of people, with the tags for each hold and the list of people who are hidden at the beginning;
- the drives, the creation with the first step, and the judge;
- the file with the stories, and the log;
- the World tab, with the settings, the table of drives, and the list of stories with **Start a Story** and **Delete**, **Write Again** for the first step, and the texts of a story that can be changed by hand;
- the two language models on the Large Language Model tab, and the prompts for a new story and for the judge on the Prompts tab;
- the two buttons in the Bio Editor and the Tag Editor.

All three stages were built one right after the other, so the two fields for testing that were planned here, **Day** and **Hold**, were not needed.

Reading stories that a real language model has written is still open. We press the button twenty times and read the results. For each story we ask: Would I want to know how this ends? Does it fit these people? Is it different from the others? We change the prompts until at least fifteen of twenty stories pass. If we cannot reach that, we have lost little, and we know it early.

**A first trial** took place on December 25, 2026, with a script instead of the finished feature. At that time, the language model still chose the main person, and could only use the eight people who were drawn. It only created stories, with an earlier version of the prompt that did not ask for the entries for people's memories, and with the first ten drives. It did not judge them, wrote no later steps, and sent the bios without memories. All people came from Whiterun Hold. Half of the stories used only characters of the original game, and the other half also used characters from one player's mods. The language model was MiMo V2.6 Pro.

| | First prompt | After the two rules below were made stricter |
| --- | --- | --- |
| Answers that could be read | 14 of 16 | 16 of 16 |
| Stories with somebody who was not among the eight | 6 of 14 | 1 of 16 |

- **Quests.** With the first prompt, four of the eight stories about people of the original game retold a quest, for example the poisoned mead of the Honningbrew Meadery. The bios are full of these matters. The prompt was then changed to say how to recognize them, and that the story must be about something new and smaller. After that, no story had a quest as its plot, although some still mentioned one.
- **People.** The prompt was changed to list the eight names, and to say that people who are only mentioned in a bio cannot take part. This rule has been removed again: other people are allowed now, and Mantella checks whether they exist.
- **Repetition.** No two stories had the same plot. But the same objects return at the beginning: a pouch of coins, a letter, a page from a ledger.

**The same trial with Gemini 4 Argon** gave clearly better stories. The people were connected more closely, and everybody wanted something particular. Fifteen of sixteen answers could be read, and nobody took part who was not among the eight. One answer was empty, because the model used all of its 5,000 tokens for thinking, so the limit has to be higher. This trial also showed three weaknesses of the prompt:

- **Deadlines that are too short.** In many stories, something had to happen before the evening. But at that time, a story took about two weeks, with two to five days between its steps.
- **The same goal.** In about half of the stories, somebody had to sign something or agree to a contract. The prompt asks for a goal that can be checked, and a signature is the easiest answer.
- **The same secret.** Two stories in a row were about hiding that the Companions are werewolves, and two others about the Gray-Mane son who is hiding at home. Mantella only sent one sentence about each recent story, and that sentence did not contain the secret. (This was the prompt of that time. The prompts of today send no list of recent stories. Whether stories repeat each other is one of the questions we ask when we read the twenty stories.)

### Stage two: move stories forward, still without the game

We build:

- the later steps, the dice with the table of results, the people who can join, and the endings;
- the entries in people's memories, with the line above them that is never sent;
- the third prompt on the Prompts tab, and the buttons **Write the Next Step**, **Write to the End**, **Rewind to Here**, **Write Again** and **End This Story** on the World tab, and the changing of the later steps and the memories by hand.

Without the game, the test field **Day** moves to the day on which the next step is due, each time we press **Write the Next Step**. We press the button until ten stories have reached their endings, and read them from beginning to end. The question here is whether each step really follows from the one before it, and whether everybody only remembers what they can know. In some of the stories, we also write a conversation into somebody's memories by hand, and look whether the next step reacts to it.

All trials below had two to five days between two steps. Shorter times have not been tried yet.

**A first trial with complete stories** took place on December 26, 2026, again with a script and Gemini 4 Argon, and with earlier versions of the prompts. At that time, the number of steps and the kind of ending were still drawn at random. Three stories were written from the first day to the last. They had three, five and six steps. In two of them, the main person reached the goal, once at a price, and in the third they failed. The judge accepted all three at the first try. The three stories took 19 requests together, and each one cost between 32 and 69 cents and took two to four and a half minutes to write.

In an earlier run, the prompts asked for two or three sentences, and the steps were too short. Now a step has about 310 words. An entry in somebody's memories has about 125 words, which is as long as a normal summary.

The steps follow from each other, the dice change the direction, and every story ends clearly. What still goes wrong:

- **Deadlines that are too short.** Two of the three goals had to be reached on the same evening, but the stories took ten and twenty days.
- **The days in between.** Sometimes nothing has happened for days: somebody says "meet me later", and the next step is four days after that.
- **Endings that the game contradicts.** In one story, Sven leaves for the army recruiters, and Camilla decides for his rival. In the game, he stays in Riverwood, and the player can still settle the matter of the two men in a quest.
- **People without a memory of it.** Sven is at the center of that story, but remembers nothing. One reason is the script, which could not use people whose names appear twice in the character file.
- **Day numbers in the texts.** Some texts say "On Day 52", which nobody in Skyrim would say.

**A second trial with complete stories** took place on the same day, with Gemini Helium at medium reasoning, the prompts of that time, one version of each step, and no judge. Three stories took 18 requests together, and no answer was rejected. Each story cost about 45 cents and took about three minutes. The reasons were stronger than in the first trial, and one event led to the next. What still goes wrong:

- **Every story took all six steps,** although one of them was stretched.
- **Results that the game contradicts.** Ysolda loses her market stall for the season, but the player still sees her there.
- **Day numbers.** 30 of the 67 entries for people's memories say something like "on Day 41".
- **Worries that come true without a good reason.** A medic is afraid of losing the money for her medicine, and in the next step the steward takes it away, although she has done nothing wrong.

**Three versions of one step** were then tried once, with the second step of one of these stories. The three events were really different from each other: one takes place at the city gate, one on the plains and one in a tavern. One of them was better than the original step, and one was clearly weaker. This is why the writer now always invents three, and the judge picks one.

**A third trial with complete stories** took place on the same day, with three versions of everything, the judge, the shorter description of the world, and new people and drives. The model was again Gemini Helium at medium reasoning. The three stories took 36 requests. No version had to be left out, and no answer was rejected. Each story cost between 61 and 69 cents and took five to six minutes to write.

What works:

- **The judge gives sensible reasons.** For example, it turned down versions that repeated an earlier scene, or that depended on a coincidence. It picked the first, the second and the third version equally often, so the order does not influence it.
- **Every step follows from the one before it.** An offer from the first step of one story decides its fifth step.
- **No entry in people's memories contains a day number,** and the language is plain.

What still goes wrong:

- **Results that the game contradicts,** in all three stories. A merchant loses her stall for a week, a bard is thrown out of the inn, and Delphine leaves Riverwood for good and closes her inn. At that time, neither the prompts nor the judge forbade this. All three prompts now say "No permanent location change after the story ends."
- **Loopholes in the versions that were picked.** A recording appears that nobody made, somebody waits two days without a reason, and a goal counts as reached although a part of it failed. This is why the judge now also fixes the version that it picks.
- **Every story took all six steps.** In steps 2 to 5, not a single one of the 36 versions ended the story.
- **Deadlines without consequences.** In one story, three deadlines pass, and each time there is only a new one.
- **The entries for the memories are not shorter,** although the prompt asks for it. They have about 175 words.

**A fourth trial with complete stories** took place on the same day, with the judge that lists pros and cons and fixes the version it picks. Three new stories were written twice, once with Gemini Helium and once with Gemini 4 Argon, both at medium reasoning. Both got the same people, drives, days and results of the dice. The service reported no thinking at all for the answers of Argon, so we do not know whether the setting for reasoning had an effect there.

| | Gemini Helium | Gemini 4 Argon |
| --- | --- | --- |
| Steps in the three stories | 6, 6 and 6 | 3, 3 and 5 |
| Cost of a story | 75 to 84 cents | 46 to 85 cents |
| Cost of a step | 13 cents | 16 cents |
| Steps in which the judge changed something | 18 of 18 | 9 of 11 |
| Problems it found | 54 | 15 |
| Rejected answers | 1 | 0 |

What works:

- **The judge finds real loopholes.** A bandit knows who the main person is, although nobody told him. A dead body is left lying in an alley. A shopkeeper reads a secret code. In one step, Argon noticed that a friendly hunter suddenly wants to murder two people, and gave him a goal that fits him.
- **The fixes stay small.** The texts grew by 11 percent with Helium and by 2 percent with Argon. No fix turned a failure into a success, and we found none that claims something about an earlier step that never happened.
- **A fix can help the story.** The judge explained why nobody could pay with the money of a wounded woman: her pouch was missing. Three steps later, somebody finds this pouch, and it exposes a lie.

What still goes wrong:

- **Helium always finds something.** Many of its problems are trivial, such as a wall of brick instead of stone.
- **"No permanent location change after the story ends" is not enough.** In one story by Helium, Saadia leaves Whiterun for good, which also contradicts her quest. The judge did not notice, and even praised it. Since then, the prompt for the judge asks it to check this in every ending. This has not been tried yet.
- **The judge does not compare the ending with the goal.** In one story, the goal had to be reached before nightfall. It was reached four days later, and this still counted as a success.
- **Deadlines in the first step are ignored.** All 23 later steps name the days that have passed correctly. But in two of the six stories, the first step sets a deadline that nobody keeps: Jenassa has to be treated before nightfall, and is treated four days later, and Saadia wants to leave the city at dawn, and is still there ten days later. The prompt that creates a story did not say that days pass before the next step. It now says so, and forbids deadlines. This has not been tried yet.
- **Loose ends are forgotten.** In one story, crates that were hidden beside the road are never mentioned again.
- **Every story by Helium took all six steps.** In steps 3 to 5, only 1 of its 27 versions ended the story. With Argon, it was 7 of 15. But two of Argon's stories were over after three steps, in which nothing ever went wrong.

Not tried yet: a story in which somebody has talked with the player in between.

### Stage three: connect it to the game

We build:

- in the game: the daily message, the answers to questions about people, and the hold of the player. This changes the scripts of the add-on and one of its plugins, MantellaQuestChecks;
- in Mantella: the daily check, deaths, followers and quests, and the way back to an older save;
- a section about World Stories in the handbook for players.

This is built, and the first stories have begun in the game. Next, we play. We check above all whether the new questions to the game work, also for people who are far away, whether the game stays as fast as before, and whether the stories survive older saves, sleeping, and long journeys. After this stage, the feature can be released.

### The newest texts, tried without the game

On December 28 and 29, 2026, we tried the texts that Mantella has now, with GLM 5.3 Flash:

- **New stories:** all 30 versions from GLM could be used. With an idea, the stories followed it, with exactly the selected people. An idea without the player left them out.
- **The next step:** the judge chose 1 to 3 days, and used the time that a story named. No story had an urgent deadline, and nobody moved away.
- **The ending:** with "goes on" or "ends", none of 24 versions ended too early, and all 6 versions of the last possible step ended the story and settled the goal. With the old answers, two stories by GLM ended much too early, but not when we asked again. So this happens only sometimes, and the new answers may not be what prevents it.
- **Who wants to talk to the player:** no strangers. With GLM, somebody did in 5 of 8 new stories with people who know the player, sometimes for a weak reason, such as to complain about a toll.
- **The beginning in the memories:** GLM used to leave it out of many memories, so somebody could not say where they had found something. "Begin with what has just happened" did not help enough: the main person remembered the beginning in only 6 of 17 tests. "Begin with what just_happened says" worked in all 11 tests, on versions where the other words had worked only once. Nobody remembered a beginning that they could not know about. More of these memories say "he" or "she" before the name. If just_happened tells two scenes, this morning and the evening before, the second one was often still missing. So the line now says "everything just_happened says, as far as this person was there or knows about it". In "The Scryer's Debt", the main person then remembered the most important parts of the evening in 3 of 3 answers, and before in 2 of 4.
- **Your Idea in later steps:** all four stories that we continued stayed on the lead, one of them more weakly.

**The same texts with Hy4.1 flash** (high reasoning, at most 30,000 tokens for each answer), stories and events together:

- **Stories and events:** 5 of 14 were lost, because the model used up its whole limit for thinking. All versions of the other nine could be used. The events were settled on the same day.
- **What they are like:** logical, but dry. Many are about bills, debts and proof, and there is less tension than with GLM.
- **The price:** one token costs half as much as with GLM, but it thinks so much longer that a story costs more than twice as much.
- **Not tried:** the next steps, because the test had reached its cost limit.

What the tests have shown about people who wait for the player is in [world-stories-player-doc.md](world-stories-player-doc.md#what-the-tests-have-shown-and-what-is-still-open), and about events in [world-events-doc.md](world-events-doc.md#what-the-trials-showed).

### After that: the player in the stories

This is built too, and has its own document: [world-stories-player-doc.md](world-stories-player-doc.md).

## What is not built yet

All plans, ideas for later and open questions are in [world-stories-next-doc.md](world-stories-next-doc.md).

## For developers

This section describes the code as it was written on December 27, 2026. File names are relative to the Mantella repository. Scripts are in Mantella-Spell, and the plugin is in its own repository, MantellaQuestChecks.

### Where it connects to the existing program

- **The daily check, on the game's side.** `MantellaListenerScript` uses `RegisterForSingleUpdateGameTime()` and `OnUpdateGameTime()`, which are separate from the five-second `OnUpdate()`. Each time, `SendWorldStoriesDay()` registers for shortly after the next midnight, so nothing is polled. Because it aims at midnight and not at "24 hours from now", loading a save often never delays the next check. `OnPlayerLoadGame()` sends the message as well, so Mantella notices an older save. Tested in the game on December 27, 2026, with a small test add-on: the call came once after waiting, also when a save was made and loaded in between.
- **The daily message.** `mantella_world_stories_day`, with the world identifier, the player's name, the day and the hold. When a save is loaded in which no conversation is running, `mantella_world_stories_no_conversation` is true: nothing else would tell Mantella that a conversation from after this save is over. It is always sent, so the add-on needs no setting. `Mantella.exe` cannot call the game, so its questions are in the reply: people it wants to know about, and whether it needs the quest checks. The add-on sends the answers as `mantella_world_stories_answers`, and the reply to this one can contain the next question. It ends when a reply contains no question. While World Stories is off, there is never a question. If no answer comes within a minute, the check goes on with what it already knows. It is also sent during a conversation. `OnHttpErrorReceived` in `MantellaConversation` ends the conversation if any request fails. But Mantella never answers this one with an error, so it only fails if `Mantella.exe` cannot be reached, and then the conversation cannot go on either. The reply says nothing about the conversation, so `MantellaConversation` ignores it. With an older add-on, no message arrives, and no story begins or continues by itself. The program's side is `src/world_stories/game_messages.py` and `story_questions.py`.
- **Asking about people.** `AskAboutPeople()` in the plugin MantellaQuestChecks (1.1.0) takes several people at once, each with their name, base identifier and reference identifier, and answers with flags, the reference identifier and the name in the game. It does not only look for the person in the world: in the game files, only 457 of 787 people of the original game who have a tag for a hold or a place are marked as always in memory, and for the others, the plugin already answers "not loaded" (`kAnswerNotLoaded`) when the player is far away. The base character (`TESNPC`) is always in memory. `conditions.py` uses it for the same reason, and turns `getdead` into `getdeadcount`. From the base character, the plugin can read whether the person exists, how often they have died, and whether their race is a child's race. For characters from mods, Mantella does not know the name of the file. So the plugin goes through all base characters once after the game has started, and keeps a table with their names and the last digits of their identifiers. Whether somebody is hidden can only be said if the person is in memory. The answer also contains the name that the person has in the game, because the folder of their memories uses it, and in a game that is not in English it differs from the name in Mantella's file. Followers are the people for whom `IsPlayerTeammate()` is true, or who follow the player through Mantella's own Follow action (rank 1 or higher in its Following faction). They are nearly always near the player, and so in memory. A follower who was told to wait far away may not be recognized. With an older plugin, there are no answers, and Mantella uses the last ones it knows. **The new function has not been compiled or tried in the game yet.**
- **Who is dead.** Tested in the game on December 27, 2026: the number of deaths of the base character (`GetDeadCount()`) is right for people who are far away, but it is not enough by itself. Copies of a person count as well: Nazeem was alive with three deaths, most likely because an earlier test of another mod had killed three copies of him. One follower from a mod had -1. So the plugin first looks for the placed person (`ref_id`). If they are in memory, only their own state counts. Only if they are not, somebody with a number above 0 counts as dead. The check for children and the search for people were right for all 94 people, 12 of them from mods.
- **The hold of the player.** `CurrentLocationName()` in `MantellaListenerScript` only returns the name of the current place, in the language of the game. So `RememberHold()` asks each of the ten holds whether the place belongs to it, with `hold.IsChild(place)`, or whether the place is the hold itself, and the daily message contains the identifier of the hold. The game's own `CWScript` finds the hold of a place in the same way. The ten are the locations with the keyword `LocTypeHold` (`016771` in Skyrim.esm): the nine holds and `DLC2SolstheimLocation`. No plugin has to change for this. `Location.GetParent()` cannot be used: SKSE's script lists it, but in the test the game reported "Unbound native function". Mantella translates the identifier into the tag, so this also works in games that are not in English. About 85 percent of the outdoor squares of the mainland have no place, while nearly every interior has one. So looking only once a day would often find nothing. So `OnLocationChange()` remembers the last hold whenever the player enters a place. Tested in the game on December 27, 2026: the right place at all nine stops that have one, no place at the three stops in open country, and `OnLocationChange()` came each time the place changed. `IsChild()` itself has not been tried in the game yet.
- **The tags of the holds.** `whiterun_hold`, `the_reach`, `the_rift`, `eastmarch`, `haafingar`, `falkreath_hold`, `hjaalmarch`, `the_pale`, `winterhold_hold` and `solstheim`. The tag `winterhold` means the town. Thirteen of the 977 people have tags for two holds, and count for both.
- **The list of tags for each hold.** `data\Skyrim\world_stories\hold_tags.csv`, with one line for each tag and the tag of its hold. It is written by hand, and never worked out from the characters while the program runs. What the player adds on the World tab is saved in a file with the same name in their personal Mantella folder, so an update of Mantella does not touch it. Both files are read, and the player's line wins if a tag is in both. Left out on purpose: tags for quests and their outcomes, tags that end in `_status` or `_awareness`, jobs and trainers, groups without a single home such as `khajiit_caravans`, `forsworn` and `imperial_legion`, houses in the cities with only one housecarl, `BS_bruma`, which is in Cyrodiil, the tags with `IW_` and `IWE_`, which cover inns and halls that are already in the list, `druadach_redoubt`, whose people are nearly all prisoners in Cidhna Mine, and `sleeping_giant_inn_delphine_left`, which is a change through a quest and not a place. In `Dawnguard.esm`, the locations of Volkihar Castle and Fort Dawnguard have no hold above them. If the main person has tags for two holds, only the list of the hold in which the story starts is used.
- **The drives.** The drives that come with Mantella are in `data\Skyrim\world_stories\story_drives.csv`, with one line for each drive and an identifier that never changes, even if the name does. The changes of the player are in a file with the same name in their personal Mantella folder: a line with a known identifier turns a drive off or replaces its text, and a line with a new identifier is an added drive. A field that the player has not changed stays empty there, so an update can still change it. Mod authors can add drives in the same way. Each story saves the identifier, the name and the sentence of its drive.
- **The results of a step.** The same solution as for the drives, with `data\Skyrim\world_stories\step_results.csv` and a file with the same name in the personal Mantella folder. The columns are the identifier, name, sentence, chance, and the limit for each story. The limit of the plot twist, 2, is in the file that comes with Mantella. If the player removes it, their file says `none`, because an empty field there means that nothing was changed. Each step saves the identifier and the sentence of its result, so the plot twists can still be counted if the player has renamed them.
- **The buttons in the two editors.** The Bio Editor is built in `src/ui/start_ui.py`, and the button belongs below `npc_dropdown`, whose label already stands for name, base identifier and race. The Tag Editor is `src/ui/tag_editor_page.py`, and the button belongs into `npc_section`. Both call the same function as **Start a Story**, with a given main person or a given tag. The request runs in the background, so the page does not wait for it, and shows the title of the story when it is ready.
- **Finding the right person.** Characters of the original game are found by their base identifier, because their names can be translated. Characters from mods are found by name and base identifier. Of the 1,646 characters from mods in Mantella's own file, 880 have a base identifier. For the others, the name has to be enough, and only if exactly one base character has it. An entry that the player has renamed, for example to "Genevieve-removed", is not found, and is left out by itself. The last answer about each person is kept in `world_stories.json`, with the day.
- **The daily check, on the program's side.** It answers at once, and works on its own background thread, also during a conversation. Only one check runs at a time. A day that arrives during a check is kept as the waiting one, and replaces an older waiting day. The waiting check starts as soon as the thread is free. If the player has set a pause, the last check that sent requests is remembered in real time, and one timer in `Mantella.exe` starts the waiting check when the pause is over. The game is not involved. With 0, there is no timer. The check does nothing if the day is the same as in the last check. A day only counts as checked when its check has finished, so a check that was cut off because Mantella was closed is done again. The same is true if the service failed at least once (`_WaitingCheck.has_failed`): the day stays open, and the next message of the same day, which the game sends when a save is loaded, does another check. An answer that was rejected does not keep the day open, because the service has answered, and every try costs money.
- **What was said in conversations.** `Conversation.end()` in `src/conversation/conversation.py` calls `__save_summary()` as its last action, and `share_conversation()` in `src/remember/summaries.py` writes shared news into the summary file of the person who heard it. So the daily check only has to read the summary files. `__create_new_conversation_summary()` saves nothing for a conversation with fewer than five messages. The newest summary file is always sent as a whole. If the memories have been shortened, the steps of the story are still complete in `world_stories.json`, so the story itself is never lost.
- **The current day.** `GameStateManager.__read_day()` returns the number of days passed in the game, or nothing for Fallout 4 and for older game scripts. Without a day, World Stories does nothing. The feature is for Skyrim only.
- **What a person remembers.** The entries are blocks in the newest summary file of the person, written in the same way as `Summaries.__append_new_conversation_summary()` in `src/remember/summaries.py` does: a line with the real time, a line with the day, and the text. That method also shortens the memories when they are too long. Everything that uses `__build_character_memory()` then reads the entries without a change.
- **"New developments since last meeting".** `get_new_events()` takes the newest block as the last meeting. An entry from a story must not count as a meeting. Otherwise, events from the tags would no longer be shown as new after a story has moved on. `get_new_events()` leaves out the blocks that carry the line `[Story 7, Step 2]`.
- **The line that marks an entry.** It must be removed wherever memories are sent to a language model. There are four such places: `__build_character_memory()`, the shortening in `__append_new_conversation_summary()`, which already calls `_strip_timestamp_markers()`, Generate Reflection in the Bio Editor, which calls `parse_summary_blocks()` in `src/remember/personal_reflection.py`, and the box for own requests in the Bio Editor (`on_send_llm_request()` in `src/ui/start_ui.py`), which takes the summary text as it is in the file. Only a line that consists of nothing but this mark counts, so ordinary text is never removed.
- **The day.** `_DAY_STAMP_RE` expects a time after the day, as in `[Day 256, 10 at night]`. A step has only a day, so the pattern also has to accept `[Day 44]`.
- **During a conversation.** `CurrentConversation` knows who is in it. The game manager names the people before it reads their memories, at the start and whenever somebody joins. Whoever leaves stays on the list until the end, because their memories are saved then. If a story in a check has somebody from the list, the check remembers this, and goes on with it after `end()` has returned (`is_rest`). This second part ignores Pause Between Checks, and begins no additional story in a new hold. The day only counts as checked after it, so nothing is lost if Mantella is closed before. For draws and answers in a check, `StoryPeople` gets the list as it was when the step began, so somebody who joins later does not make an answer useless. The buttons ignore the list, because the player asked for exactly this. A newer check drops an older one that still waits, as it looks at every story again. After an older save, a story that waits for the conversation also holds back the later stories that share somebody with it. They are deleted if the conversation changes the first one, and otherwise come back together with it.
- **Writing at the same time.** Saving a conversation and adding an entry can change the same file, for example when somebody shares the conversation with a person who was not in it. `memory_files_lock` allows only one of them at a time. It is held while a file is read and written, and never during a request. A shortened text is thrown away if the file has changed in the meantime.
- **The order of memories.** Memories are sorted by real time, not by game time. A step therefore needs a real time as well. An entry receives the current real time when it is written. A step is then sorted after the summaries that were written before it, which is correct.
- **Do not use dynamic events for this.** They are shown as "New developments since last meeting" for everybody with the tag, which does not fit private knowledge.
- **Requests that expect a form.** `src/conversation/npc_event.py` is the pattern to follow: a prompt that can be edited, a reply format added by the program (`EVENT_REPLY_FORMAT`), a tolerant reader (`read_event_json()`), and unknown names that are dropped. The answer formats are sent like `EVENT_REPLY_FORMAT`: the prompt is the system message, and the format is the user message after it. Unlike `EVENT_REPLY_FORMAT`, they are settings. The prompt is filled first, and the bios last, as in `request_event()`, so that text in a bio that looks like a variable is left alone. After a rejection, the rejected answer and the text about the reason follow in the same message thread.
- **The bios.** `expand_bio_with_tags()` adds the texts of the tags, and `apply_bio_section_filter()` leaves out the sections in `bio_sections_to_exclude`. Conversations only use this filter when the player is part of them (`should_filter_memory_bios()`). World Stories uses it whenever Enable Bio Section Filter is on, because bios can contain sections that do not belong in a story.
- **Quest updates.** They are part of the text that Mantella already builds for a conversation. With the setting Auto Quest Tag Outcomes on Static, which is the default, `expand_bio_with_tags()` adds them to the bio. With Dynamic, `extract_dynamic_events()` puts them into the timeline of the memories. World Stories uses both functions with the outcomes from `QuestTagTracker.get_outcomes()`, so a request contains the same text as a conversation.
- **Quests in the daily message.** The reply to the daily message asks for the quest checks if a step is due or a new story is needed. The answers are the same as at the start of a conversation, and `apply_report()` handles them with a moment of its own. While World Stories is off, nothing is asked. During a conversation, nothing is asked either: the player's next line brings the change, and only then the NPCs are told about it. How long the checks take outside of a conversation still has to be measured in the game.
- **People who were not drawn.** The name in the answer is compared with the names in the bios, without regard to upper and lower case. A version with a name that belongs to several characters, or to nobody, is left out.
- **Headings inside bios.** Bios that players write often contain headings with ##. They get two more # signs before they are sent.
- **The versions.** Mantella shuffles them before the request for the judge, and remembers which number belongs to which version. Versions that were not picked are only written to the log.
- **The fixed version.** Mantella copies the picked version, replaces the fields that are in `fixed_version`, and runs `StoryChecker` on the result. Rejected are: a field name that the version does not have, a changed `drive` or `people`, and other names in `others`. A `story_status` in it is ignored, so an unnecessary field costs no second request. The list of problems and the original text are only written to the log.
- **The settings for the language model.** `ConfigLoader.__read_memory_task_llm_settings()` and `GameStateManager.__get_npc_event_client()` show how a feature gets its own service, model, parameters and model profile. Two entries in `memory_tasks`, `world_stories_writer` and `world_stories_judge`, both without the option for the summary model, like `npc_event`. Their default parameters get `"max_tokens": 32000`, because the usual 5,000 are too little for three stories and the thinking of the model: the trials used 20,000 and later 32,000. A model profile replaces these parameters. Unlike summaries and private thoughts, World Stories uses the enabled profiles of its model, by their weights (`picks_enabled_profile`), and picks one for every new story and every step. `ReplyEnd` in `src/llm/reply_end.py` says how a reply ended, and `StoryRequest` turns it into the reason for an empty answer. `StoryWriter` and `StoryJudge` each receive their own client. The limit for the length of a request is that of the model to which it goes. All trials so far used one model for both roles.
- **The World tab.** `src/ui/world_page.py` puts the three tabs together. The settings are a `ConfigValueGroup` with a `ModelPart` of `SettingsLine`s (`world_definitions.py`), and `render_around()` of the `SettingsUIConstructor` draws the list of stories between the switch and the folded settings. All of this is in one column that is hidden while a story is open. The tables, the list and the buttons are in `world_stories_page.py`, the short texts in `world_stories_rows.py`. `world_reading.py` makes the HTML of an open story or event and escapes every text in it. `world_editing.py` makes the texts editable: `Editable` marks each one in the HTML, `EDIT_JS` turns the clicked one into a box and presses an unseen button to save it, and the handler reads what was typed as an `Edit`. The page that comes back carries the answer next to the text (`Changed`). `OpenItem` in a `gr.State` is where the player is now, so a handler that is still running doesn't pull them back. The three prompts are registered as prompt types of the `PromptProfileManager`, so the Prompts tab shows them, with profiles and shared sections. The playthrough comes from `pick_world_id()`.
- **The days of the memories.** `shape_day_stamps()` decides which memories show their day, and its settings only keep the newest one at the start. World Stories calls it with `show=True`, `count_days=True` and `latest_only=False`.
- **Requests that are too long.** `request_event()` drops the oldest lines of the conversation until the request fits. World Stories counts the tokens in the same way, and drops people who are only suggested.
- **Names that the language model shortens or makes longer.** `has_added_family_name()` in `story.py` is the rule for an added family name: the name in the list is a single word, the answer begins with exactly this word, and the next word starts with a capital letter. So "Tiffany and Cole" or "Tiffany the singer" are not taken for Tiffany. It comes last, after the exact name and the first name, and only counts if it fits exactly one person whose bio was in the request. `find_by_name()` in `story_people.py` and `name_reader()` in `story_checker.py` use it, also for the judge's corrections. The tests are in `test_family_names.py`. If all of this finds nobody, both functions try again with `without_title()` in `story.py` on both names. `find_by_name()` then also looks through the whole list, and `is_jarl_by_first_name()` lets "Jarl Balgruuf" be found there by the first name. The tests are in `test_titles.py`. If an answer says "Idolaf" instead of "Idolaf Battle-Born", the name is first looked up among the people whose bios were in the request. It counts if exactly one of them has this first name. To find people whom a story mentions, Mantella looks for full names, and for first names that only one person in this hold has.

### The day of the next step

- **The answer.** `StoryChecker.check_verdict()` reads `days_until_next_step` with `DaysAllowed`, also if the number comes as text. Nothing in this field makes an answer unusable. Only `StoryJudge` passes a `DaysAllowed`, so World Events ignore the field.
- **Where it is used.** `StoryTeller.__days_until_next()`, in both places that set `next_step_day` after a verdict. `StoryDice.days_until_next()` stays for an answer without a number, and wherever there is no verdict.

### The answer formats

- **Six settings,** such as `world_stories_judge_format`, each directly after its prompt. The built-in texts are in `world_story_prompts.py` and `world_event_prompts.py`, together with the names of the fields that each one needs (`JUDGE_FIELDS` and so on).
- **Braces.** In an answer format, only a single word between braces is a variable (`PromptDefinitions.ANSWER_FORMAT_VARIABLE_RE`), because the text is JSON with braces of its own.
- **The names of the fields.** `PromptDefinitions.find_missing_field()` looks for each one with its quotation marks, in the text for every combination of its conditions (`every_version()` in `prompt_conditions.py`). The Prompts tab, the prompt profiles and `resolve_prompt()` all use it, so a broken text never reaches a language model.
- **Filling them.** `PromptWithFormat` in `story_requests.py` names the two settings of a request. `StoryRequest` fills the answer format with the same variables and conditions as the prompt. It stays a message of its own.
- **The conditions.** `StoryJudge.pick_story()` sets `new_story`, and `pick_step()` does not. So it is also true when the first step is written again.
- **Whether a story ends.** `ENDS` in `story.py`. `ENDINGS` also has the two old values, for saved stories. `read_status()` only takes "goes on" and "ends".
- **The label.** `form_text()` writes "What has happened:" before `just_happened`, because it is only used in requests after the first step, when the beginning may be days ago. The World tab still says "What has just happened".

The tests are in `tests/world_stories/test_answer_formats.py`, also for World Events.

### Your Idea

- **From the fields to the request.** `StartFields` in `src/ui/world_start_fields.py` has the four fields for both features. `build_labels_and_map()` in `src/ui/npc_labels.py` makes the labels of the lists, also for the Bio Editor, so two people with the same name can be told apart there. `start_story()` and `start_event()` pass everything to `_start()` and `__draw_beginning()` in `daily_work.py`.
- **`PlayerChoice`** in `player_choice.py` is what the player chose: the idea, the people besides the main person, and whether others may join. It knows which conditions of the prompts are true, the texts for `{idea}` and `{selected_people}`, and what is wrong with a version. Without anything in it, everything is as for a story that begins by itself.
- **The selected people** always stay in the request, also when suggested people are left out because it is too long. `{most_people}` counts them too.
- **Checking the versions.** Somebody who is selected has to be among the others, and has to be named in the text of the first step or of the event, also with only a part of their name. This second check only counts if the text names the main person, because otherwise it writes names in another way, for example with other letters.
- **Without drives,** the field `drive` is not needed in the answer format while `player_idea` is true (`FIELDS_NOT_NEEDED` in `prompt_definitions.py`). `StoryWriter` then doesn't check that each version has a drive of its own, and nothing is added to the drives that were used.
- **A changed prompt** without `{idea}` or `{selected_people}` is refused by `StoryRequest` before anything is sent, but only if the variable is needed for this request.
- **What the player wrote** is a text and not a value, so braces in it are left alone.
- **What is saved.** Stories and events have `idea`, `selected` and `may_others_join`. Writing the first step or the event again uses them.

The tests are in `tests/world_stories/test_your_idea.py`, also for World Events, and in `tests/ui/test_world_start_fields.py`. They also check that the prompts without an idea are the same as if the conditions were not there.

### Files that are saved

One file for each playthrough, `conversations/<playthrough>/world_stories.json`, next to `tag_outcomes.json`. The stories belong to several people, so they are not kept in the folder of a single person. Write it with `write_json()` from `src/quest_tags/history.py`, behind one lock, because the background thread and a starting conversation may both use it.

The entries in the memories are found by their mark, with the number of the story and of the step. An entry whose mark is already in the file is never written twice.

The file also keeps the hold from the last daily check, to recognize when the player has stayed in the same one.

Each story keeps its identifier, title, drive, state, the hold in which it takes place, the number of its last possible step, the day on which the next step is due, the real time of its creation, main person, what has just happened, goal, reason, what is lost by failing, the obstacle, why there is no easy way out, the other people (each with what they want and their part in the story), and steps. The last step is marked as the ending. Stories from before December 29, 2026 also say whether the goal was reached. It also keeps the day on which it ended. If it ended because the main person died, and an older save from before that day is loaded, it is running again. Each step keeps its day, the result of the dice, why it happens now, what happened, and the entry for the memories of each person.

People are stored with their reference identifier and their name, and both are always compared. After `utils.mask_load_order()`, the identifier alone is not enough: characters from different mods often have the same one. In the playthrough I looked at, five different people shared `000802`. The names of the memory folders already contain both. `utils.mask_load_order()` has to be applied, as `load_character()` does, because the first part of the identifier changes with the player's list of mods. Of the 3,224 entries in the character file, 973 have no reference identifier. For those, the name has to be enough, and names that occur more than once are left out.

### Older saves

`JsonHeardLinesStore.note_now()` in `src/heard_lines/heard_lines_store.py` recognizes an older save by a day that is earlier than the latest day seen. World Stories recognizes it in the same way but keeps its own latest day, because the heard lines can be turned off. The heard lines are deleted when the day goes back. The steps of a story are not. In detail:

- **Write to the End** uses the same way of waiting as an older save: a step whose day has not come yet is in `world_stories.json`, but not in the memories. Each step also saves whether it was written ahead. For such steps, a conversation or a changed quest does not delete anything, also after an older save has been loaded. When Mantella writes the next step ahead, the entries of the waiting steps are not in the memory files yet, so `StoryMemories` adds them to the memories in the request, with their days.
- **Rewind to Here** deletes the later steps from `world_stories.json`, and removes their entries by their mark, as **Delete** does for all steps. It clears the ending, draws the next day from the last step that stays, with the current day as the minimum, and raises the version number, so that an answer that is still on its way is thrown away. Deleted steps are written to the log.
- **Write Again** is a rewind to the step before, followed by the request for one step. For the first step, it repeats the request for a new story with the main person, the suggested people and the drives of this story, so these are saved with it. The old steps are only deleted when the new one is ready, so nothing is lost if the language model does not answer.
- **Changing a story by hand** goes through `StoryStore`, and raises the version number. The text of an entry is written to `world_stories.json` and, if the entry has its mark in the summary file, there as well. For somebody in a conversation, this happens after it. The page shows the text from the summary file, so changes from the Bio Editor appear as well.
- Whether a step has happened is never saved. It is always calculated from its day and the current day. When the day goes back, only the entries in the memories have to be removed, after their current text has been copied into the file with the stories, and the day of the last check is set to the current day.
- Each step keeps, for each person, the real time of their entry and whether the entry was written. When it is written again, it receives the same real time, so that it returns to its old position. If an entry was written but its mark is no longer in the file when the day goes back, the memories have been shortened, and it is not written again. The player may also have deleted it, and then it should not return either.
- Each step keeps the quest outcomes of its people at the time of writing, from `tag_outcomes.json`. They are compared before the step happens again. `apply_outcomes()` in `src/quest_tags/history.py` already handles older saves, but the outcomes are only reported when a conversation starts. Until then, they are those of the newer save.
- After an older save has been loaded, a story whose first step lies after the current day still counts as a running story, and its people are not drawn for another story. Otherwise, too many stories would run once its day comes.
- The file keeps the real time at which the day went back. If a summary file of somebody in the story has a block that is newer than this and is not an entry from a story, there was a conversation, and the later steps are deleted.
- Each story has a version number that grows with every change. A request remembers the number, and its answer is only used if the number is still the same.

The precision is one day. If no save has been loaded, but the day goes back because of a console command, the same rules apply.

### Who can be in a story

The numbers in this document come from `data/Skyrim/skyrim_characters.csv`. The rough rules were: the author column is "Bethesda", the species is human, elf, Khajiit or Argonian, the name occurs only once, there is a reference identifier, and the name does not contain a word such as guard, soldier or bandit.

The current bio of a person who is not near the player, including the tags for quests that have already happened, comes from `load_external_character_info()` together with the saved quest outcomes. Stories should use this text rather than the plain bio, so that they know what the player has already changed in the world.

### Names in the game

`NamesInGame` keeps what the game calls people, in `world_stories.json` and apart from the answers of the game, because an older save deletes the newer answers. The name from the last conversation counts most, as the memory files are named after it. It is found by the base and the reference identifier together. Next comes the name of somebody who was near the player, as the game only knows the new name of a renamed person while they are in memory, and then the name from far away.

- Each entry, and each removal that has to wait, keeps the folder and the name of the file it was written into. So it is found there even if the name has changed since.
- `StoryKeeper.sync()` moves an entry if the name of its file is not the name in the game. It keeps a text that the player has changed. Everything else in the old file stays there.
- `WorldStories.conversation_starts()` and `joined_conversation()` learn the names and move the entries before the conversation reads the memories. Afterwards, the memories of the people in it stay as they are until it is over.
- An entry that comes back after an older save goes into the file that conversations use now.

### Characters from mods

Their bios come from the override files (`Gameable.__apply_character_overrides()`), which are already merged with Mantella's own file.

Most rows of mod characters in override files have a base identifier but no reference identifier. The name of a memory folder needs the reference identifier. For somebody the player has never talked to, no folder exists yet. The game only knows it while this person is in memory. If it is unknown, the memories go into a folder with only the name. `NpcFolder.path()` already uses such a folder when no folder with name and identifier exists, so the person finds these memories when the player talks to them for the first time. This only works if the name occurs once in the bios. Somebody who shares a name with another character and has no known reference identifier is left out.

### Structure

The folder `src/world_stories/` has one class for each task, so that each can be tested without a language model and without the game.

| Class | Task |
| --- | --- |
| `StoryPeople` | Who can be in a story, in which hold, and the raffle |
| `StoryDrives` | The list of drives, and drawing three of them |
| `StoryWriter` | Sends the requests for the three versions, and reads the forms |
| `StoryJudge` | Sends the versions to the judge, reads which one was picked and what people remember, and puts the fixed fields into the picked version |
| `StoryChecker` | The checks that need no request |
| `StoryDice` | Results of the steps, from the table of results, their chances, and the results the story has had so far, and days between steps. Receives its source of random numbers from outside, so tests can repeat a result |
| `StoryStore` | Saving and loading the stories, and older saves |
| `StoryMemories` | Reading what people remember since a story began, adding the entries of a step, and removing them again |
| `StoryQuestions` | What the game is asked about people, and its answers |
| `StoryContext`, `StoryBios` | What the other classes need from the rest of Mantella, and the text about each person in a request |
| `StoryTeller` | Writes a new story or a step: draws, asks the writer, asks the judge |
| `NamesInGame` | What the game calls people, if it differs from the character list |
| `StoryKeeper` | Keeps the stories and the memories in step with each other: older saves, conversations, waiting entries |
| `StoryEditor` | The changes the player makes on the World tab |
| `PlayerChoice` | What the player chose for a story they start themselves |
| `WaitingQuestion` | Asks who waits for the player, and on which day (see [world-stories-player-doc.md](world-stories-player-doc.md#for-developers)) |
| `WorldStories` | Runs the order described under "What happens in each daily check, in order", one job after the other on a background thread |

### Tests

They are in `tests/world_stories/` and `tests/ui/test_world_stories_page.py`. `story_world.py` holds the made-up world: a few characters, a game that answers questions, and a writer and a judge that read the real prompt and send back an answer in the right form, or a broken one. No test sends a request to a real service. What the add-on does inside the game cannot be tested this way.

- The main person is always the one whom Mantella has drawn.
- Somebody who was not drawn is accepted if they exist and can be in a story. A version is left out if somebody in it does not exist, is dead, travels with the player or is in another running story.
- The bio of somebody who was not drawn is part of the request for the judge.
- The request for the judge contains only the versions that passed the checks, in random order. The number in the answer always leads back to the right version.
- The three stories have the three drives that were drawn, each one once.
- The request for a new story contains the two numbers from the setting for the time between steps.
- A drive that is turned off or deleted is never drawn. A drive that the player has added can be drawn.
- With six or more drives in use, the drives of the last three stories are never drawn. With fewer, there are still always three different ones, and those used the longest time ago come back first.
- The page refuses to turn off or delete a drive if only three are in use, and to add a drive with a name that already exists or without a sentence.
- After an update, a drive that was turned off is still off, a text that the player has changed stays as it is, and new drives are there and ticked.
- **Default** brings back the original name and sentence of a drive.
- A running story keeps its drive, even if the player changes or deletes it.
- The three versions of a step are written with the same result of the dice.
- Only the picked version is saved. The other versions change nobody's memories and add nobody to the story.
- Everybody on the list of people of the picked version has an entry for their memories. Entries for anybody else are ignored.
- If only one version passes the checks, the judge still gets it.
- Fields that the judge has changed replace those of the picked version. All other fields stay exactly as the writer wrote them.
- With an empty `fixed_version`, the picked version is used unchanged.
- An answer from the judge in which the pros and cons of a version are missing is still used. They are only written to the log.
- The saved story, and every later request, contain the fixed version and not the original one.
- An answer from the judge is rejected if the fixed version changes the drive or the people, has an unknown field, or fails one of the checks for versions.
- The judge cannot change whether a story goes on or ends.
- The request for the judge contains the day of this step, and the number of days since the last one.
- The bio and the memories of a person in a request are the same text as in a conversation, except for the size of the headings and the days of the memories, which are always there. A quest update is in them for exactly those people who have its tag.
- A heading inside a bio never has the same size as a heading of the prompt.
- The raffle never draws crowds, people who were left out, or people who are already in a story.
- The three tickets after a story end after sixty days.
- Somebody who was a main person in the last thirty days is only drawn as the main person again if nobody else in the hold can be, and then the one for whom it was the longest time ago.
- After every check, the World tab says what happened, or why nothing did.
- If none of the ten possible main persons can be in a story, nothing is sent on this day.
- A version of a step with an empty field, with an unknown `story_status`, or with somebody who does not exist in the game, is left out.
- Somebody who gets an entry for the first time belongs to the story from then on.
- The number of people who are drawn for a new story and for each step is the one from the settings. The number in the prompt for a new story is the same. With 0 for the steps, nobody is drawn, and people whom the story mentions are still offered.
- The new people for a step live in the hold of the story, and are not in it yet.
- Somebody whom the story mentions by name is offered for the next step, if they exist in the game.
- People who are dead, are not in the world, or travel with the player are never drawn.
- When somebody in a story becomes a follower, they do not act in any step until they stop traveling with the player. If it is the main person, the story waits and its place becomes free.
- A person receives only their own entries.
- A character is only drawn if they have a bio and the game says that they exist and are alive. Whether the player has talked to them makes no difference.
- If somebody who was drawn is dead, does not exist or travels with the player, the next person in the raffle takes their place.
- Somebody about whom the game was not asked is judged by its last answer. Without one, people of the original game and people with a bio from the player are accepted, and other characters from mods are not.
- Somebody on the list of people who are hidden at the beginning is only accepted after the game has reported them as present.
- Without a message from the game, no story is created by itself. While World Stories is off, the add-on is never asked about anybody.
- The request for the judge contains the planned result of a step, except in step 6 and for a new story.
- In the daily check, only people from the player's hold are drawn.
- A character without a tag for a hold or a place is never drawn. If the player has written their bio, they are in the list on the World tab.
- A story from the Bio Editor also works for somebody whose hold is not known. The others and the four people for later steps then come from the hold where the player is.
- The others all share one tag with the main person, and this tag is in the list of the hold. A tag for a quest is never picked.
- If fewer people have the tag than the setting allows, nobody else is added. A tag that nobody else has is skipped.
- If the main person has no tag in the list, the others come from the whole hold.
- Every tag in the list that comes with Mantella exists in its own tag file, and belongs to exactly one hold.
- People with a tag that the player has added to a hold count as people of this hold, and can be drawn together. If the tag is in the list of another hold, the player's choice counts.
- An update of Mantella keeps the tags that the player has added.
- A story from the Bio Editor always has the open character as its main person, in whichever hold they live, and even if the number set in Stories at the Same Time is reached.
- A story from the Tag Editor only draws people with the open tag, also with a tag that is in no list. If only one of them can be in a story, the others are drawn as usual.
- Both buttons start nothing, and say why, if the character cannot be in a story, if nobody with the tag can, or if the game has not sent a message yet.
- The daily check creates new stories until the number set in Stories at the Same Time is reached, or the number in Most New Stories per Day. The rest follow on the next days. Stories from the buttons do not count for the limit per day. If too few people are free for another story, no more are started. Nobody is in two of them. If the player lowers the number, no running story is stopped.
- A story starts in a new hold after two checks in a row there, and the daily check never brings the number of running stories above the two settings together. With 0 additional stories, none starts before a place is free.
- Two people with the same identifier and different names are never mixed up.
- Everybody who was part of a step receives an entry exactly once.
- Deleting a story removes its entries from the memories, and leaves everything else in the file exactly as it was.
- An entry whose text the player has changed is still found and removed. Shortened memories are left alone.
- The mark is never part of a request, in none of the four places.
- An entry from a story does not count as the last meeting.
- Going back to an older day removes exactly the entries of later steps from the memories, and no step from the file with the stories.
- An entry that the player has changed comes back with the changed text.
- Going back and then forward to the old day gives the same memories as before, without a request.
- A conversation with somebody from a story after going back removes all later steps of this story, and stories that begin later and share a person with it.
- A step whose people have a different quest outcome, are dead, or do not exist is not repeated.
- An entry that was already part of shortened memories is not added a second time.
- Loading saves from the same day again and again changes nothing and sends nothing.
- If the service did not answer, loading a save from the same day writes what is missing, and nothing else, also after Mantella was closed. After a rejected answer, it sends nothing.
- An empty answer, or one that was cut off twice, names the reason that the service gives.
- The writer and the judge use the enabled profiles of their models, and Profile 1 if none is enabled.
- After going back, a story that begins later still takes up a place.
- Write to the End sends the same prompts as the daily check, with the drawn days.
- A step that was written ahead is in nobody's memory before its day, and is added on this day without a request.
- The request for a step that is written ahead contains the entries of the waiting steps before it.
- A conversation with somebody in the story does not change steps that were written ahead. If somebody in such a step is dead, missing or a follower on its day, this step and all later ones are deleted.
- Rewinding removes exactly the later steps and their entries, and leaves the earlier ones and everything else in the memories as they were. The next step is never due before the current day.
- After rewinding, only the plot twists in the steps that stay are counted.
- Write Again replaces exactly this step and the later ones, in the story and in everybody's memories. Somebody who was only in the old step remembers nothing of it afterwards. If the request fails, the old steps are still there. For the first step, the main person, the suggested people and the drives stay the same.
- A text that the player has changed is in every later request, and a changed entry is in the memories of this person. Nothing else in the memories changes.
- A person whom the player adds to a step belongs to the story from then on. Somebody who is in another running story cannot be added.
- A story that was over is running again after rewinding, unless somebody from the steps that stay is in another running story.
- A failed request changes nothing in the saved file.
- If Mantella is closed while a step is being written, the step is written after the next message from the game, also on the same day.
- A request that is too long loses suggested people one after the other, and never somebody who is part of the story.
- Every memory that was saved with a day shows it in a request, whatever is set for conversations.
- A step from the button gets the current day, also if the last step was on the same day.
- A story that ended with the death of its main person is running again after an older save from before that day is loaded.
- With World Stories off, every button works, nothing is written by itself, and a story that was written to the end still happens day by day.
- With World Stories off, going back to an older day still removes the later entries.
- A daily message that fails never ends a conversation.
- An answer from the judge with a missing field other than the pros and cons, or with the number of a version that does not exist, is rejected.
- If no version passes, or the answer of the judge cannot be used, this request is sent once more with the reason, and never a second time.
- Requests for new stories and steps go to the model of the writer, and requests for picking a version go to the model of the judge, also when the two are different.
- The answer format is part of every request, also when the player has changed the prompt. If the player has changed the answer format, the changed one is sent. One without a needed field costs no request, and the World tab says which field it is.
- A section that the player has excluded from bios is in no request.
- In step 6, a version that does not say that the story is over is left out.
- A story ends when the answer says that it is over, in any step, and never has more steps than the setting allowed when it began.
- **End This Story** makes the next step the last one, and no dice are rolled for it.
- No story has more plot twists than the limit allows, with any chances, also if the plot twist has been renamed, and after loading an older save. The limit is two at the start, and the player can raise, lower or remove it.
- Plot twists are counted from the saved results of the story's steps. After going back to an older day, only the steps that have happened by then count.
- A result that is turned off, deleted, or has a chance of 0 is never drawn. A result that the player has added is drawn, and its limit for each story is kept.
- The page refuses a change after which no result without a limit and with a chance above 0 is left. If a file is changed by hand in this way, Mantella uses the three results that come with it, and writes this to the log.
- The writer receives the sentence of the drawn result exactly as it is in the table.
- The same result comes up three times in a row only if no other result is possible.
- A new conversation can start while a step is still being written.
- During a conversation, a story without anybody from it goes on, and its people remember the step at once. A story with somebody from it goes on after it, with what was said, and takes one step even if several days have passed.
- Somebody who joins later, and somebody who has left again, count as part of the conversation.
- Nobody from the conversation is drawn for a new story or joins another one, and a version with them is left out. The buttons can use them.
- If somebody joins while their step is being written, the step counts, and they remember it afterwards.
- The part of a check that takes place after the conversation ignores the pause, begins no additional story, and is made up for if Mantella is closed before it.
- During a conversation, the game is not asked for the quest checks.
- If a save from before the conversation is loaded, the conversation is over for the stories: they go on, the memories are written, and quests are checked again.
- If a story waits for a conversation after an older save, a later story with the same person waits as well, so nobody is in two unfinished stories. If the first story changes, also because somebody is dead now, the later one is deleted. It is also deleted if the main person of the first story had died, and is alive in the older save.
- A check that waited for a conversation never runs after a newer one.
- After thirty days have passed at once, only the step that was due is written in each story, and it has the current day.
- If zero days are drawn, the next step is written in the same check and gets the same day. With the same numbers, a story moves by the same number of steps after one day and after thirty.
- The day of the next step is never outside the two numbers in the setting, whatever the judge answers, and the shortest time can never be longer than the longest.
- Days that arrive one after another each get a check, however little real time passes between them. If several arrive while a check is running, one check follows, for the newest day.
- With a pause of fifteen minutes, twenty days in five real minutes lead to two checks: one at once, and one for the newest day when the pause is over. The buttons work during the pause.
- A step gets the day on which its answer arrives.
- An answer for a story that has changed since the request was sent is thrown away.
- The end of a conversation never sends a request for a story.
- The request for a step contains the whole bio and all memories of everybody who has been part of the story.
- Nothing is added to anybody's memories before the judge has picked a version.
- With the feature off, the memory text is exactly the same as before.
- If the game calls somebody by another name than Mantella's list, all entries are in the file of the name in the game, also after older saves, Rewind, Delete, a restart, and if Mantella only learns the name later.
- A drive is not drawn again for the next three stories.
- The game is asked about everybody who could join a step.
- A first name only means somebody if it is clear who is meant.
- `test_story_random_play.py` plays six short games in which days, older saves, conversations, buttons, renamed people and failures come in any order, also while a request is on its way. In every second game, conversation summaries are turned off. After every action, it compares the stories with all memory files. The same number always gives the same game, so a failure can be repeated.

### The log

A log topic of its own, called World Stories. At its short level it says who a new story is about, in which hold, which tag the suggested people share with them, and which drives were drawn. It also says which requests were sent, which story began or got a step on which day, and what went wrong. Nothing that the language models have written is in it, apart from the titles. At its full level it also contains what happens in each step, the pros and cons of each version, why the judge picked this one, what it fixed, why a version was left out, and the requests and the answers.
