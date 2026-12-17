# Stranded in the Arcane
Living design document · 01 · PC / Godot 4 · single player · handcrafted

## Promise
You wake in a cell with an open lock. The same force that freed you brought down the prison ship. Learn the laws of a beautiful, dangerous planet well enough to leave it or stand your ground when the search party arrives.

The player is the sole survivor, a silent blank slate. Human captors know the flight plan and have no crash coordinates. Leave guilt ambiguous. Magic disrupts the operation of advanced technology even when undamaged. Passive mechanical salvage still works. Later experiments can replace failed systems with magical equivalents.

## Priorities
In descending order, exploration and secrets, environmental puzzles, magical experiments, combat, gathering and crafting, cultures, survival, history, settlement building. When scope gets tight, cut from the bottom first. Keep the footprint small and reward revisiting places. Draw on Myst and Riven for readable mechanisms, Outer Wilds for discoveries that change a return trip, and Skyrim for freedom to wander.

## The loop
1. See a phenomenon at work in nature or local architecture. Give it a distinct silhouette, movement and sound.
2. Reproduce it with a material. Let a failed trial teach something. Record observations in the journal without writing out the solution.
3. Apply the rule somewhere else. Open a route, reveal a secret or get out of danger.
4. Decide how far to push it. The route home may be much more dangerous now.
5. Prepare for the human search party or assemble a means of escape.

### Magic and danger
Magic is an established local science. Begin with naturally active materials. Understanding enables hand casting and implements. A returning player can reach advanced casting quickly after acquiring initial materials and proficiency. No advanced casting at spawn. Combine effects through shared physical properties. Candidate families include resonance, attraction, repulsion, heat transfer, light, vitality, density and stasis. Test one before building eight.

The primary cost is wildlife response. Track a persistent disturbance value per region per life. Each cast adds to it, scaled by intensity. A creature can lose sight of you, but waiting or leaving never lowers the regional danger. Signal each threshold before it matters. Curious animals approach, agitated ones stalk, enraged ones attack, extreme use attracts predators. Creatures also hunt one another. Preserve mundane ways to move, hide and fight so players can recover from a bad experiment.

Local peoples are humanoid and alien, initially friendly, aware of other worlds and initially unintelligible. Let gestures and repeated contexts teach language. Witnesses of reckless casting can turn suspicious and then hostile. Distinguish social reactions from animal aggression. Older alien wrecks show what happened to previous arrivals.

### Power and death
Begin fragile enough that avoidance matters. Levels, knowledge and abilities eventually allow overwhelming power. Include swords, spears, bows and shields. Keep equipment weight meaningful. Use stamina, swimming and limited climbing. Omit hunger and thirst. One tuned difficulty.

Death returns the prisoner to the wreck. The cause remains open. Keep discovered principles, journal, explored map, pins and player notes. Reset gear, inventory, levels, bodily proficiency, relationships, regional danger, physical puzzle state and the search clock. A discovered technique still needs a suitable medium. Save and resume the current life. Death replaces that life.

### Search and endings
A countdown advances during active play. Allow discovery time by tuning against exploration playtests. Pause in menus and while closed. On expiry the captors arrive and begin searching. Give players the choice to escape or stay and defend themselves. Account for the same technological failure on the captors' approach. Their landing method, clock length, warnings and end encounters remain open. Avoid an instant loss at zero.

## The world
Dark fantasy in daylight as well as shadow. Frame inviting landmarks through ruined structures, with signs of danger visible on closer inspection. Dynamic weather and day/night cycles. No minimap or quest markers. Reveal the map through travel, allow custom pins and notes, and unlock magical fast travel.

| Region | Suggested discovery | Reason to return |
| --- | --- | --- |
| Crash Basin | A forest that answers vibration | Adapt salvaged ship components |
| The Hollow | Fungal chambers carry light | Find a path to the underside of the basin |
| Drowned City | Flooded machinery responds to buoyancy | Explore upper chambers after changing water levels |
| Ashlands | Heat moves between bodies | Forge implements |
| Inverted Peaks | Floating strata reveal gravitational effects | Survey a launch route |
| Citadel | Working magical engineering and language | Negotiate for knowledge and defenses |

These are connected design targets. Build only a pocket of the Basin first.

## Opening study — The first echo
Proposed encounter. The cell is open. A dead terminal and a transport record establish who was aboard. Beyond the torn hull, a ringing growth sheds a pulse that lifts stone. A matching crystal lets the player reproduce it. A broken crossing and suspended stonework invite an experiment. A nearby animal responds. Reward reaching the far side with evidence of a much older arrival.

Test whether players can infer the rule without an objective marker, whether they understand the animal's response, and whether a second life feels meaningfully faster. Aim for a 10–15 minute opening once expanded. The first graybox tests the interaction at a smaller scale. See README for actual build coverage.
