RU COMPANION    2.0.1    WoW Forever

INSTALL
Close WoW. Move the old WyattsGift folder outside AddOns if present.
Place RuCompanion directly in World of Warcraft/_forever_/Interface/AddOns/
so the path ends in AddOns/RuCompanion/RuCompanion.toc.

KEEP YOUR PREVIOUS POSITION, SETTINGS AND SOUP COUNT
Before launching the renamed addon, open this character's folder
_forever_/WTF/Account/<account>/<realm>/<character>/SavedVariables/
If WyattsGift.lua exists, copy it in the same folder and name the copy
RuCompanion.lua. Back up any existing RuCompanion.lua first. Repeat for
each character you want to migrate. Skip this for a fresh start.

Start Forever and enable Ru Companion at character selection.
Use /ru help or /rucompanion help. /ru auto is an alias for /ru naps.
Use /ru test for the original poses or /ru tour for the full set.

TRY IT
/ru tour       See the full rotation in about a minute, out of combat.
/ru reset      Stop playback and clear pending reactions.
/ru            Call Ru over.
/ru help       See the commands.
/ru status     Check interface, version, position and settings.

RU'S ROUTINE
Ru chooses a trick after 22 to 44 idle seconds, then every 45 to 85 idle
seconds. He cycles through eligible tricks in shuffled order. He remembers
which ones he chose on this character. Time spent busy pauses the countdown.
Ru may also tilt his head when he notices a backpack opening, dream about
soup while sleeping and stretch after waking. A bag UI that hides bag state
can prevent the backpack reaction. The tilt also appears in his rotation.

Use /ru followed by one word to see a particular animation.
bow     stretch   tilt    belly    zoomies   dream
paw     sneeze    love    stick    walk      sleep
wake    combat    cheer   sad      fetch     soup

/ru tricks     Toggle spontaneous tricks and extra bag and nap reactions.
/ru walks      Toggle wandering and automatic zoomies.
/ru naps       Toggle naps and automatic dreams.
/ru fetches    Toggle loot fetching and spontaneous stick fetches.
/ru soups      Toggle automatic bowls. Dreaming is part of naps.
/ru soupboy    Check the current character's count. The original bowl counts.
Completed /ru soup and automatic food reactions add a bowl. The tour,
dreams, interrupted meals and spontaneous pretend bowls add zero.

Ru fetches a copy of a rare, epic or legendary item's icon when he
recognizes a personal loot message. Repeats count. Up to 40 reactions
can wait in line. A real legendary fetch ends in a celebration.
He recognizes Murloc Fin, Nightfin and Bean Soup from personal loot or
a matching food spell and decrease in that soup's bag count. Restrictions
or unavailable item information can cause missed reactions.

POSITION
/ru unlock     Drag him with the left mouse button.
/ru lock       Resume normal click-through behavior.
/ru size 96    Set size from 24 to 192. Default 48.
/ru move 470 -240   Set the position relative to screen center.
/ru hide       Hide Ru. Use /ru show to bring him back.
/ru defaults   Restore preferences and keep the soup total.

FIRST LIVE CHECK
1. Type /ru tour while alive, visible, locked and out of combat. Check
   that there are no missing sprites or green boxes. Check /ru soupboy
   before and after. The total should stay the same.
2. Run /ru soup, let Ru finish and check for one more bowl. Type /reload
   and verify the total, size and position.
3. Start /ru zoomies, then enter combat. Watch for the alert pose.
4. Check the next qualifying personal drop and next supported soup use.
   Check combat, victory, death and resurrection when they occur.
5. If a reaction is missing, save /ru status, the item name or event,
   and the first Lua error if one appeared.
