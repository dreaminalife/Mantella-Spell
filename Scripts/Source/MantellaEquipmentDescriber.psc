Scriptname MantellaEquipmentDescriber extends Quest hidden

Import SKSE_HTTP

string property Equipment = "mantella_equipment" auto
string property Body = "body" auto
string property Head = "head" auto
string property hands = "hands" auto
string property Feet = "feet" auto
string property Amulet = "amulet" auto
string property RightHand = "righthand" auto
string property LeftHand = "lefthand" auto

int[] _armorSlots
string[] _constants
string[] _spells
int _lastSpellsLookedAt = 0 ; Timings log at Full: how many spells the last description listed (LastSpellsLookedAt)

event OnInit()
    _armorSlots = new int[5]
    _constants = new string[5]
    _armorSlots[0] = 32
    _constants[0] = Body
    _armorSlots[1] = 31
    _constants[1] = Head
    _armorSlots[2] = 33
    _constants[2] = hands
    _armorSlots[3] = 37
    _constants[3] = Feet
    _armorSlots[4] = 35
    _constants[4] = Amulet
endEvent

; With measure (the Timings log is at Full), returns how long the spells took, in milliseconds. 0 without measure, and for the player,
; whose spells aren't described. base is the NPC's GetActorBase(), if the caller has it already. With an SKSE_HTTP.dll that has them,
; what they wear and their spells are read in one call each: in Papyrus, each worn item and each spell they have took a frame or more
int Function AddEquipmentDescription(int handle, Actor actorToDescribeEquipmentOf, bool isPlayer, MantellaRepository repository, bool measure = false, ActorBase base = None)
    int equipmentHandle = SKSE_HTTP.createDictionary()
    bool[] trackingOptions
    If (isPlayer)
        trackingOptions = GetPlayerSlotTrackingOptions(repository)
    else
        trackingOptions = GetTargetSlotTrackingOptions(repository)
    EndIf
    if !AddEquipmentInPlugin(equipmentHandle, actorToDescribeEquipmentOf, trackingOptions)
        AddEquipmentOneByOne(equipmentHandle, actorToDescribeEquipmentOf, trackingOptions)
    endIf

    ; Spells
    int spellsMs = 0
    if !(isPlayer)
        float spellsStartedAt = 0.0
        if measure
            spellsStartedAt = Utility.GetCurrentRealTime()
        endIf
        if !base
            base = actorToDescribeEquipmentOf.GetActorBase()
        endIf
        _spells = SKSE_HTTP.GetCastableSpellNames(actorToDescribeEquipmentOf, base, SPELL_CAP())
        if !_spells || _spells.Length != SPELL_CAP() ; An older SKSE_HTTP.dll
            _spells = GetSpellListFromActor(actorToDescribeEquipmentOf)
        elseIf measure ; Only for the Timings log's label
            _lastSpellsLookedAt = CountListed(_spells)
        endIf
        SKSE_HTTP.setStringArray(equipmentHandle, "Spells", _spells)
        if measure
            spellsMs = ((Utility.GetCurrentRealTime() - spellsStartedAt) * 1000.0) as int
        endIf
    endIf

    SKSE_HTTP.setNestedDictionary(handle, Equipment, equipmentHandle)
    return spellsMs
EndFunction

; The most spells described
int Function SPELL_CAP() global
    return 20
EndFunction

int Function CountListed(string[] names)
    int count = 0
    while count < names.Length && names[count] != ""
        count += 1
    endWhile
    return count
EndFunction

; What they wear and hold, in one call. False with an older SKSE_HTTP.dll, which doesn't have it
bool Function AddEquipmentInPlugin(int equipmentHandle, Actor actorToDescribeEquipmentOf, bool[] trackingOptions)
    string[] names = SKSE_HTTP.GetEquippedNames(actorToDescribeEquipmentOf, _armorSlots)
    if !names || names.Length != 7
        return false
    endIf
    int i = 0
    while i < 5
        if trackingOptions[i] && names[i] != ""
            SKSE_HTTP.setString(equipmentHandle, _constants[i], names[i])
        endIf
        i += 1
    endWhile
    if trackingOptions[5] && names[5] != ""
        SKSE_HTTP.setString(equipmentHandle, RightHand, names[5])
    endIf
    if trackingOptions[6] && names[6] != ""
        SKSE_HTTP.setString(equipmentHandle, LeftHand, names[6])
    endIf
    return true
EndFunction

Function AddEquipmentOneByOne(int equipmentHandle, Actor actorToDescribeEquipmentOf, bool[] trackingOptions)
    int i = 0
    While (i < 5)
        if(trackingOptions[i])
            Armor equippedArmor = actorToDescribeEquipmentOf.GetEquippedArmorInSlot(_armorSlots[i])
            If (equippedArmor)
                SKSE_HTTP.setString(equipmentHandle, _constants[i], equippedArmor.GetName())
            EndIf
        EndIf
        i += 1
    EndWhile
    
    ;Right Hand
    if(trackingOptions[5])
        Weapon equippedWeapon = actorToDescribeEquipmentOf.GetEquippedWeapon(false)
        If (equippedWeapon)
            SKSE_HTTP.setString(equipmentHandle, RightHand, equippedWeapon.GetName())
        EndIf
    EndIf
    ;Offhand
    if(trackingOptions[6])
        Weapon equippedWeapon = actorToDescribeEquipmentOf.GetEquippedWeapon(true)
        If (equippedWeapon)
            SKSE_HTTP.setString(equipmentHandle, LeftHand, equippedWeapon.GetName())
        EndIf
    EndIf
EndFunction

; How many spells the last description listed (AddEquipmentDescription), for the Timings log at Full
int Function LastSpellsLookedAt()
    return _lastSpellsLookedAt
EndFunction


bool[] Function GetPlayerSlotTrackingOptions(MantellaRepository repository)
    bool[] result = new bool[7]
    result[0] = repository.playerEquipmentBody
    result[1] = repository.playerEquipmentHead
    result[2] = repository.playerEquipmentHands
    result[3] = repository.playerEquipmentFeet
    result[4] = repository.playerEquipmentAmulet
    result[5] = repository.playerEquipmentRightHand
    result[6] = repository.playerEquipmentLeftHand
    return result
EndFunction

; For SKSE_HTTP.BuildActorsDetails: the slots AddEquipmentInPlugin reads
int[] Function ArmorSlots()
    return _armorSlots
EndFunction

; For SKSE_HTTP.BuildActorsDetails: the keys AddEquipmentDescription writes, in its order: the 5 slots, the right hand, the left hand, then
; the key of the whole and of the spells
string[] Function BatchKeys()
    string[] keys = new string[9]
    int i = 0
    while i < 5 && _constants && i < _constants.Length
        keys[i] = _constants[i]
        i += 1
    endWhile
    keys[5] = RightHand
    keys[6] = LeftHand
    keys[7] = Equipment
    keys[8] = "Spells"
    return keys
EndFunction

; For SKSE_HTTP.BuildActorsDetails: the NPCs' options (GetTargetSlotTrackingOptions), then the player's (GetPlayerSlotTrackingOptions)
bool[] Function BatchTracking(MantellaRepository repository)
    bool[] npc = GetTargetSlotTrackingOptions(repository)
    bool[] player = GetPlayerSlotTrackingOptions(repository)
    bool[] both = new bool[14]
    int i = 0
    while i < 7
        both[i] = npc[i]
        both[i + 7] = player[i]
        i += 1
    endWhile
    return both
EndFunction

bool[] Function GetTargetSlotTrackingOptions(MantellaRepository repository)
    bool[] result = new bool[7]
    result[0] = repository.targetEquipmentBody
    result[1] = repository.targetEquipmentHead
    result[2] = repository.targetEquipmentHands
    result[3] = repository.targetEquipmentFeet
    result[4] = repository.targetEquipmentAmulet
    result[5] = repository.targetEquipmentRightHand
    result[6] = repository.targetEquipmentLeftHand
    return result
EndFunction


; The spells the NPC can cast, for CastSpell. Up to 20, the spells added to this NPC first (AddSpell), then those of their kind. Left out:
; abilities, which are always on and can't be cast (other mods give NPCs many, mostly without a name), and hidden spells mods cast by
; script. Otherwise they take the places of the real spells, and the NPC is told it knows spells it can't cast
string[] Function GetSpellListFromActor(actor currentActor)
    int spellCap = SPELL_CAP()
    string[] spellNames = Utility.CreateStringArray(spellCap) ; Places left empty are skipped by Mantella
    int spellIndex = 0

    int i = 0
    int actorSpellCount = currentActor.GetSpellCount()
    ActorBase currentActorBase = currentActor.GetActorBase()
    int actorBaseSpellCount = currentActorBase.GetSpellCount()
    while (i < actorSpellCount) && (spellIndex < spellCap)
        spellIndex = AddCastableSpell(currentActor.GetNthSpell(i), spellNames, spellIndex)
        i += 1
    endwhile

    int j = 0
    while (j < actorBaseSpellCount) && (spellIndex < spellCap)
        spellIndex = AddCastableSpell(currentActorBase.GetNthSpell(j), spellNames, spellIndex)
        j += 1
    endwhile
    _lastSpellsLookedAt = spellIndex

    return spellNames
Endfunction

; Puts the spell's name in the next free place if it can be cast and isn't listed yet. Returns where the next one goes
int Function AddCastableSpell(Spell currentSpell, string[] spellNames, int spellIndex)
    if !CanBeCast(currentSpell)
        return spellIndex
    endIf
    string spellName = currentSpell.GetName()
    if spellNames.Find(spellName) >= 0
        return spellIndex
    endIf
    spellNames[spellIndex] = spellName
    return spellIndex + 1
EndFunction

bool Function CanBeCast(Spell currentSpell)
    if !currentSpell
        return false
    endIf
    string spellName = currentSpell.GetName()
    if spellName == "" || spellName == "MantellaIsTalkingSpell"
        return false
    endIf
    MagicEffect mainEffect = currentSpell.GetNthEffectMagicEffect(currentSpell.GetCostliestEffectIndex())
    if !mainEffect
        return false
    endIf
    if mainEffect.GetCastingType() == 0 ; Constant Effect: an ability
        return false
    endIf
    return !mainEffect.IsEffectFlagSet(0x00008000) ; HideInUI: a spell mods cast by script, never shown to the player
EndFunction