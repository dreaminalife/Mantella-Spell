# Your LLM Services: Save a Service Once, Switch Any Time

Dec 5, 2026 · @Yuji

## What it does

Players can save any online LLM service, or a program on their PC, under a name of their own, with its address, its key and its models. Saved services show up by name in every LLM Service list, next to OpenRouter, OpenAI, NanoGPT, KoboldCpp and textgenwebui. Switching between them takes one click, and nothing is lost on the way.

What players get:

- **No more retyping.** Save DeepSeek once. From then on it's in every LLM Service list, under its name.
- **One key per service.** DeepSeek for conversations and Groq for summaries, each with its own key, at the same time.
- **A model list for every saved service.** Mantella asks the service which models it has, the same way it asks OpenRouter. The player can add their own model names to the list too.
- **Each box keeps your model.** Switch Single NPC from OpenRouter to DeepSeek and back, and you're on the model you had, not the default. This applies to every service, built-in ones included.

Players who only use OpenRouter see no change, except the last point.

## How it works today

All of this was checked in the code on Dec 5, 2026.

- **An address typed in an LLM Service box is lost on switching.** The box's list only holds the five built-in services, so after you switch to another service the address you typed is gone. To go back, you type it again.
- **The model is lost too.** Whenever the service in a box changes, its Model box goes back to the new service's default. For a typed-in address that is the placeholder "Custom model", so the model name has to be typed again as well. The same happens with built-in services: switch Single NPC from OpenRouter to NanoGPT and back, and it's on `openrouter/free` again.
- **Every typed-in address shares one key.** Your keys on the Game page has a single "Other LLM service" key box. Its help text says "Every typed-in address uses this one key, so use one such service at a time."
- **Typed-in addresses get no model list.** Mantella only asks OpenRouter, OpenAI and NanoGPT for their models. Every other service gets "Custom model" and the player types the name.
- **Per-character overrides only know three services.** In the character files, the llm_service column takes "or", "nano" or "openai". Any other value is ignored and the character uses the normal settings.

## What the player sees

### Your LLM services, on the Game page

A folded section right under Your keys, called **Your LLM services**, with a short intro and a folded **How it works**. A new player has no services saved yet.

It works like the voice setups on the Text-to-Speech page: one form, and a list at the top to pick what it shows.

- **Service to edit**: **New service**, then every saved service by name.
- **Name**: what the service is called in every list, for example "DeepSeek". Greyed out for a saved service: it can't be changed after saving (see Rules below).
- **Address**: where Mantella sends its requests, for example `https://api.deepseek.com/v1`. Can be changed.
- **Key**: the key from the service's own site. It works like the boxes in Your keys: it says whether a key is saved, never shows the key, and a new one replaces it. Left empty for a program on your PC (LM Studio, Ollama, KoboldCpp on another port…), which needs none.
- **Add service** (for New service) or **Save** (for a saved one), and **Remove service**.
- **Your models** (saved services only): the model names the player added, with **Add model** and **Remove model**.

**Each time the player presses Add service or Save, Mantella asks the service for its model list** and says what happened under the buttons:

- "Saved DeepSeek. DeepSeek answered with 2 models. It's in every LLM Service list now."
- "DeepSeek refused the key. Check the key on DeepSeek's site and save it again."
- "Nothing answered at http://localhost:1234/v1. Is the program running, with a model loaded?"
- "DeepSeek answered, but doesn't list its models. Add the ones you want under Your models."

Asking for the model list costs nothing on any service and sends no chat request. Mantella asks when it starts (to fill the Model lists, as it does for OpenRouter), on Add service and Save, when a service is picked in a list, and on **Update** next to a Model list. Update always asks again, so a program on the PC started after Mantella shows its models.

**Worked example.** Lydia should talk through DeepSeek, and summaries should use Groq because it's cheap.

1. The player opens Your LLM services. Service to edit shows New service. They type "DeepSeek", `https://api.deepseek.com/v1` and their DeepSeek key, and press Add service. The page says DeepSeek answered with 2 models.
2. They pick New service again and do the same for "Groq", `https://api.groq.com/openai/v1` and their Groq key.
3. On the LLM page, Single NPC LLM Service now lists OpenRouter, OpenAI, NanoGPT, KoboldCpp, textgenwebui, DeepSeek and Groq. They pick DeepSeek, and the Model list shows deepseek-chat and deepseek-reasoner.
4. Summary LLM Service: they pick Groq and a Groq model.
5. A week later they try OpenRouter for Single NPC, then switch back to DeepSeek: the Model box is on deepseek-chat again.

### Every LLM Service list

Saved services appear by name, after the built-in ones, in:

- Single NPC, Multi-NPC & Radiant, Game Master and Summary.
- Private Thoughts, Personal Reflection, NPC Event Generator, Fallback and Advanced Actions.
- Custom Vision Model Service.
- The Service list of the model profiles.
- The LLM Service list of the Bio Editor.

Not in **Game Master Decision Service**. That one is for decision models, a different kind of model that only OpenRouter, NanoGPT or a decision server on the player's PC have. It keeps taking a typed address, as today.

Typing an address straight into an LLM Service box still works. Mantella saves it as a new service named after the site (`https://api.deepseek.com/v1` becomes "api.deepseek.com"), with no key yet, the list shows that name, and a note pops up: "Saved as api.deepseek.com under Game → Your LLM services. Add its key there." The same address typed again uses the same saved service.

### The Model list of a saved service

The Model list of a box set to a saved service shows:

1. The models the service listed the last time Mantella asked. Mantella asks again whenever the service is picked in a box, the same way it does for OpenRouter today.
2. The model names the player added under Your models.

A model name typed into the Model box is added to the service's Your models, so it's in the list next time. If the service doesn't answer, the list is just the player's own names, and typing a name still works.

Some services list models that can't chat, such as speech-to-text or search models (Groq lists its Whisper models). They show up in the list too. Mantella doesn't hide them, because it can't reliably tell which is which.

### Each box keeps a model per service

Each LLM Service box remembers the last model picked for each service. Switching its service brings back that model. Only a service never used in that box starts on its default.

**Worked example.** Summary is on OpenRouter with `google/gemini-2.5-flash`. The player switches it to Groq and picks `llama-3.3-70b-versatile`, then back to OpenRouter: the Model box shows `google/gemini-2.5-flash` again. Back to Groq: `llama-3.3-70b-versatile`.

If a remembered model has since gone from the service's list, the box shows the service's default, as today. A model the service never listed (typed in by the player) is kept under Your models when the box switches away, so it is picked again. A service that gave no list keeps the remembered model.

### Rules

- **The name can't be changed after saving.** Model profiles and per-character overrides refer to a service by its name, so a new name would quietly break them. To rename, add the service again under the new name and remove the old one.
- **A name can be used once**, whatever its spelling ("Deep Seek" and "deepseek" are the same name). It can't be the name of a built-in service ("OpenRouter", "KoboldCpp"…), nor "or" or "nano", the short names character files and model profiles use for OpenRouter and NanoGPT. Nor "None", "NA", "null" or "nan": character files read those as no service, so characters could never use it. It can't be an address either.
- **A service in use can't be removed.** Remove service then says which boxes still use it, for example "Summary LLM Service and Private Thoughts LLM Service still use DeepSeek. Pick another service there first." Removing a service also deletes its key file.
- **The Other LLM service key box goes away.** Each saved service has its own key instead.

### Per-character overrides and model profiles

- The llm_service column in the character files also takes a saved service's name, for example `DeepSeek`. "or", "nano" and "openai" keep working.
- Model profiles can be made for a saved service's models, like for OpenRouter's.

### Moving existing setups

The first time the new version starts, no player has to set anything up again:

- Every address typed in an LLM Service box (or the Bio Editor's) becomes a saved service, named after its site, and the boxes show it by that name. Two boxes with the same address share one saved service.
- Its key is the key that address was using until now. That's the Other LLM service key if one is saved, otherwise the key in `GPT_SECRET_KEY.txt`. (Before the Other LLM service box existed, players put their DeepSeek or Groq key into `GPT_SECRET_KEY.txt`, and typed addresses still fall back to it today.)
- Each box's model is remembered for its service the first time the player switches that box to another service.
- Addresses on the player's PC (`http://127.0.0.1`, `http://localhost`) become saved services too, with no key, as today.

## Open question

### Should Add service offer ready-made addresses for well-known services?

Today the player has to find the right address on the service's site. That's the hardest part: DeepSeek's is `https://api.deepseek.com/v1`, but Groq's is `https://api.groq.com/openai/v1` and Google Gemini's is `https://generativelanguage.googleapis.com/v1beta/openai/`. Get one part wrong and nothing answers.

- **Ready-made addresses (my recommendation).** A **Fill in for** list next to Add service, with a handful of well-known services: DeepSeek, Groq, Mistral, Google Gemini, xAI. Picking one fills in Name and Address. The player only pastes the key. Nothing is added to the LLM Service lists until they press Add service, so players who don't use them see no extra entries. Each address is checked against the service's own docs when it's added. If a service ever moves its address, the player can fix the address under Your LLM services without waiting for an update.
  *Example:* the player picks Google Gemini in Fill in for, pastes their Gemini key and presses Add service. They never had to find the address.
- **No ready-made addresses.** The player always types both. Mantella has nothing to keep up to date.
  *Example:* the player searches "Gemini OpenAI compatible endpoint", finds `https://generativelanguage.googleapis.com/v1beta/openai/`, and types it in.

## The plan

Built in Mantella only, on the `personal_use` branch (rebased on main on Dec 5, 2026), to be merged into main later. **No change to the game add-on** (Mantella-Spell).

- [x] **Step 1: Saved services and their keys.** Your LLM services on the Game page: add, change the address, save the key, remove. Saved services in every LLM Service list named above, used for every request with their own address and key. Typing an address in a box saves it as a service. The Other LLM service key box goes. Per-character overrides and model profiles take saved names. Existing typed addresses move over (Moving existing setups).
- [x] **Step 2: Model lists for saved services.** Ask the service for its models when it's picked in a box and when it's saved on the Game page, with what happened shown under the buttons. The player's own Your models with Add model and Remove model. Typed names go into Your models.
- [x] **Step 3: Each box keeps a model per service.** For all services, built-in ones included.
- [ ] **Step 4: Tests and docs.** Done: automatic tests for saving, removing and moving services over, for picking the right address and key, for the model lists and for the remembered models, all with a temporary config.ini and a pretend service (no internet, never the player's real config); a FEATURES_README section, the handbook's "another online AI service" part, and plain-English descriptions for the LLM Service settings. Still to do: a line in the release notes, and a check in game with one online service and one program on the PC.

## Later, not in this round

- **Model lists for KoboldCpp and textgenwebui.** They can list their loaded model the same way saved services do, so the "Custom model" placeholder could go for them too.
- **A separate key for OpenAI.** OpenAI and OpenRouter still share `GPT_SECRET_KEY.txt`, so saving one replaces the other. Today a player can work around that by saving OpenAI as a service of their own, with `https://api.openai.com/v1` and their OpenAI key.

## For developers

### Plain words to code names

| Plain word | In code |
| --- | --- |
| LLM Service box | Each `ConfigValueSelection` named `*_llm_api` (`llm_api`, `multi_npc_llm_api`, `game_master_llm_api`, `summary_llm_api`, `thoughts_llm_api`, `reflection_llm_api`, `npc_event_llm_api`, `fallback_llm_api`, `advanced_actions_llm_api`), plus `vision_llm_api`, `profile_selected_service` and `bio_llm_api` (Bio Editor dropdown in `src/ui/start_ui.py`). Not `game_master_decision_service`. |
| Saved service | `LLMService` in `src/llm/llm_services.py`: name, address, key file name, the player's model names |
| Your LLM services | `LLMServices`, one instance `llm_services`, stored as JSON in the hidden setting `llm_services` in config.ini (read each time, so the page and the running game agree). `ConfigLoader` calls `llm_services.use(self)` on load |
| What the service answered | `ModelListAnswer` (`Answer.LISTED`, `NO_LIST`, `KEY_REFUSED`, `NO_ANSWER`) from `LLMService.ask_for_models` (`GET <address>/models`, 10 s); `LLMServices.ask` keeps it 5 minutes |
| Each box keeps a model per service | `RememberedModels`, hidden setting `llm_remembered_models`: `{model setting: {normalized service name: model}}`. The Bio Editor's box is `bio_llm_model` |
| Its key | Its own file next to `GPT_SECRET_KEY.txt`, written with `stt_backends.keys.save_key`. The file name is chosen once from the name (`LLM_<NAME>_SECRET_KEY.txt`, non-letters made `_`, a number added if taken) and stored in the service |
| Other LLM service key | `OTHER_SERVICE_KEY_FILE` / `OTHER_LLM_SECRET_KEY.txt` in `src/llm/key_file_resolver.py`: no box any more; read when moving typed addresses over, and still by `DefaultKeyFileStrategy` for an address that isn't saved (set in config.ini by hand) |
| The Game page form | `LLMServicesUI` in `src/ui/llm_services_ui.py`: `render()` under `render_chat_keys`, `wire()` at the end of `setup_model_dependencies`, once every list exists |
| Every LLM Service list | `LLMServiceLists` (same file): the settings in `SERVICE_SETTINGS`, the Bio Editor's and the model profiles' Service list. Add service, Remove service, page open and a typed address update all of them |

### Where it hooks in

- `ClientBase.__get_endpoint` (`src/llm/client_base.py`): a saved name gives its address, before the "assume it is a direct URL" fallback. `ClientBase.__local_and_key` (used by `__init__` and `hot_swap_settings`) sends an `https` service its key as before, and a saved `http://` service its key only when one is saved (some home servers ask for one), without the missing-key warning.
- `KeyFileResolver.get_key_files_for_service` (`src/llm/key_file_resolver.py`): a saved name gives its own key file only, never `GPT_SECRET_KEY.txt`, so a key is never sent to the wrong service.
- `ClientBase.get_model_list`: a saved name returns `llm_services.model_list`: the listed models (with their context length when the service sends it, which also fills `api_token_limits`), then the player's models; the player's first model is the default. Manual input is always allowed. Nothing listed: `custom_model_list()`.
- `SettingsUIConstructor.setup_model_dependencies` (`src/ui/settings_ui_constructor.py`): the lists in `SERVICE_SETTINGS` get `create_llm_service_change_handler`: `llm_services.name_for` saves a typed address (the list is set to the name, all lists get it, `gr.Info` says so); a change to the same service does nothing, so a page-open refresh of the choices never resets a model; on a real switch the old service's model is kept in `RememberedModels`, and `__create_model_dropdown(switched_to=…)` asks a saved service again and picks the remembered model, else the default (never the old service's model). `create_model_change_handler` remembers each picked model and puts a typed one into Your models (`keep_typed_model`; "Custom model" is never kept).
- Bio Editor (`src/ui/start_ui.py`): the same in `on_service_change_persist` / `update_model_list_for_service(switched=…)` / `on_model_change_persist`, with box `bio_llm_model`. The Update models button (`on_update_models`) is not a switch: it asks a saved service again, then lists.
- Update next to a Model list (`update_model_list` in `SettingsUIConstructor`): asks a saved service again before building the list, instead of the answer kept for 5 minutes.
- A remembered model is picked again only if `LLMServices.can_pick` allows it: a saved service still lists it or has it under Your models (one that gave no list allows anything); Mantella's own services use `LLMModelList.is_model_in_list`. On a switch the old model goes through `keep_typed_model`, so a name the service never listed stays pickable.
- `EMPTY_NAMES` (`llm_services.py`): names a character file reads as no service (None, NA, null, nan…) are refused by `name_problem`.
- Model profiles: the editor's Service list offers OpenRouter, OpenAI, NanoGPT and the saved names. `model_profile_manager.py` needed no change: an unknown service is stored under its lower-cased name, which is why "or" and "nano" are reserved.
- `src/ui/chat_keys_ui.py`: the Other LLM service row is gone from `CHAT_KEY_SERVICES`; its How to get a key points to Your LLM services. `LLMServices` calls `config.notify_keys_changed()` after every save, so the next request uses the new address and key.
- `LLMServiceProviderFactory.get_provider` (`src/llm/service_provider.py`): a name that isn't "or", "nano" or "openai" but is saved gives a `SavedServiceProvider` (built like `OpenAIServiceProvider`), for per-character overrides (`output_manager.py`).
- Moving setups over: `carry_over_typed_addresses`, called by `ConfigLoader.__carry_over_typed_llm_addresses` on every load. It only acts on a list that holds an address, so after the first start it does nothing; config.ini is written when it moved something.
- Tests (`tests/llm/test_llm_services.py`) use a pretend `requests.get` and a temporary mod folder for the keys. `tests/conftest.py` calls `llm_services.use(...)` on the temporary config after loading the real one, so no test saves services into the player's real config.ini.
- Profiles and overrides that name a service that no longer exists fall back to the normal settings with a warning, as unknown services do today.
