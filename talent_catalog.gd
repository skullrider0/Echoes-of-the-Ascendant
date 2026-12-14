extends RefCounted
# Stable order. Each row defines a trigger and five independent named talents.
# A talent grants the stated effect every N qualifying events.
const BOOKS=["Adventuring","Combat","Survival","Wanderer","Bellsmith","Gathering","Herbalism","Hunting","Smithing","Cooking","Farming","Commerce","Stewardship"]
const TYPES=["Universal","Universal","Universal","Class • retained after promotion","Class • earn Mira’s seal","Profession","Profession","Profession","Profession","Profession","Profession","Profession","Profession"]
const DATA="""contract|Claim a guild contract|Guild Stipend:gold:1|Packed Lunch:bread:3|Shop Credit:iron:2|Lodge Care:flasks:4|Wayfarer Fund:gold5:2
kill|Earn monster credit|Bounty Slip:gold:3|Monster Lore:cores:6|Catch Breath:heal:4|Sinew Study:hide:8|Second Wind:haste:7
gather|Collect a wild resource|Field Notes:focus:3|Trail Snacks:berry:5|Stone Sense:ore:9|Patch Kit:heal:6|Lucky Find:gold5:9
hunt|Bring down game|Campfire:wood:3|Field Dressing:meat:5|Hide Roll:hide:6|Salt Pouch:salt:4|Ranger Rations:skewer:7
meal|Eat a prepared dish|Good Digestion:heal:1|Warmth:ward:2|Pepper Rush:haste:2|Calm Mind:focus:1|Full Belly:barrier:3
first|Connect an opening slash|Measure:impact:1|Pursuit:haste:6|Feint:focus:4|Clean Cut:heavy:6|Opening Gambit:power:8
second|Connect a second slash|Crosswind:impact:1|Flow State:focus:3|Backstep:haste:4|Split Guard:heavy:4|Grace Note:heal:6
third|Connect a finisher|Falling Star:heavy:1|Hammerfall:power:5|Steel Veil:ward:4|Momentum:haste:3|Victory Arc:heal:4
boss_hit|Hit a boss|Giant Killer:impact:1|Scale Break:heavy:4|Read Intent:ward:5|Lion Breath:focus:4|Unbroken:barrier:9
multi|Hit two or more foes in one swing|Wide Arc:focus:1|Dervish:haste:2|Vortex:power:3|Surround Guard:ward:2|Crescent Moon:heal:2
dodge|Evade incoming damage during a roll|Sidestep:focus:1|Footwork:haste:2|Soft Landing:heal:3|Riposte:power:2|Mist Cloak:barrier:5
hurt|Take damage and survive|Brace:ward:5|Rebound:focus:4|Retreat:haste:5|Adrenaline:power:7|Last Reserve:barrier:12
low|Survive a hit with 25 HP or less|Steady Nerves:focus:1|Run Free:haste:2|Staunch:heal:3|Hold Fast:ward:3|Phoenix Guard:barrier:8
flask|Use a healing flask|Deep Draught:heal:1|Mint Tonic:focus:1|Sugar Rush:haste:2|Iron Tonic:ward:2|Bottled Courage:power:3
night|Defeat a monster at night|Night Eyes:gold:2|Midnight Pace:haste:3|Dark Harvest:cores:5|Moonlit Steel:power:4|Dawn Promise:heal:4
solo|Defeat a monster without a companion|Lone Road:gold:3|Private Cache:cores:6|Solitude:heal:5|Quiet Step:haste:4|Own Strength:power:6
region|Defeat a regional monster|Local Guide:gold:1|Border Patrol:sigils:5|Camp Supply:wood:4|Road Medicine:herb:3|Frontier Purse:gold5:4
mine|Harvest minerals|Rock Pick:iron:5|Seam Reader:coal:5|Quartz Pocket:ore:7|Strong Back:haste:6|Glitter Dust:gold:2
plant|Harvest wild plants|Trail Mix:berry:4|Green Thumb:herb:6|Dry Kindling:wood:5|Seed Swap:seed_wheat:4|Hedge Supper:bread:9
party|Earn a kill with your companion nearby|Shared Spoils:gold:2|Cover Me:ward:5|Pair Rhythm:focus:3|Tandem:power:5|Rescue Kit:flasks:11
pulse|Hit with a pulse|Clear Tone:impact:1|Aftershock:heavy:2|Resonance:focus:2|Sound Wall:ward:3|Thunder Step:haste:3
choir|Defeat a Choir enemy|Silver Choir:gold:1|Tuning Fork:shards:4|Echo Ward:barrier:5|Harmonic Flow:focus:2|Choral Fire:power:4
clear|Finish the Sunken Choir|Encore:gold5:1|Glassblower:shards:1|Silence:ingot:2|Blessed Vessel:flasks:1|Crown Jewel:crests:3
smelt|Smelt iron|Banked Fire:coal:4|Metal Memory:iron:3|Sky Alloy:ore:5|Workshop Wage:gold:2|Twin Casting:ingot:7
perfect|Land a perfect smelt|Pure Ring:gold:1|Cold Quench:salt:2|Bright Anneal:iron:2|True Pitch:cores:4|Master Bell:ingot:4
ore|Mine sky ore|High Vein:ore:3|Meteor Iron:iron:5|Blue Cinder:coal:4|Bright Deposit:gold:3|Sky Beacon:haste:5
iron|Gather iron|Magnetite:iron:3|Red Seam:coal:4|Heavy Lode:ore:6|Prospector Pay:gold:3|Natural Steel:ingot:10
coal|Gather coal|Deep Black:coal:3|Coal Cart:wood:4|Iron Trace:iron:5|Smokeless:focus:4|Fuel Trade:gold5:7
salt|Gather salt|Brine Pool:salt:3|Mineral Bath:heal:4|White Gold:gold:2|Rock Salt:ore:7|Spice Route:meat:6
wood|Gather wood|Coppice:wood:3|Birch Bark:herb:4|Wood Kiln:coal:6|Timber Haul:haste:4|Orchard Basket:berry:5
berry|Pick berries|Sweet Tooth:berry:3|Berry Patch:seed_berry:4|Wild Jam:bread:6|Field Sugar:haste:4|Red Remedy:heal:3
herb|Pick herbs|Green Fingers:herb:3|Cuttings:seed_herb:4|Salve:heal:2|Wild Mint:focus:4|Apothecary:flasks:8
cap|Pick mushrooms|Spore Print:cap:3|Mycelium:seed_cap:5|Umami:salt:4|Fairy Ring:ward:4|Woodland Broth:soup:7
wheat|Gather wheat|Gleaner:wheat:3|Grain Sack:seed_wheat:4|Mill Dust:gold:3|Golden Crust:bread:6|Seed Cake:berry:5
soup|Cook forest soup|Stock Pot:cap:4|Sea Seasoning:salt:3|Medicinal Steam:flasks:6|Infusion:herb:5|Double Ladle:soup:7
hare|Hunt a hare|Cotton Tail:hide:4|Quick Hands:gold:2|Lean Cut:meat:5|Rabbit Run:haste:3|Lucky Foot:gold5:7
stag|Hunt a stag|Fine Pelt:hide:3|Venison:meat:4|Antler Trade:gold5:5|Forest Track:herb:3|Royal Roast:skewer:6
boar|Hunt a boar|Thick Skin:hide:3|Wild Bacon:meat:3|Tusk Guard:barrier:4|Boar Rush:power:3|Hunter Feast:stew:6
hunt|Bring down game|Butcher:gold:2|Tanner:ward:4|Beast Sense:focus:3|Tracking Stride:haste:4|Camp Surgeon:heal:5
night_hunt|Hunt game at night|Owl Watch:gold:1|Night Pelt:hide:4|Truffle Trail:cap:3|Silent Sprint:haste:3|Moon Trap:meat:3
smith|Complete a forge recipe|Scrap Bin:iron:5|Ash Recovery:coal:5|Labor Dividend:gold:3|Flux Cache:salt:6|Journeyman:ingot:11
smelt|Smelt iron|Bellows:wood:4|Tempered Nerves:ward:4|Hot Lunch:bread:7|Burning Heart:power:5|Ingot Contract:gold5:6
charcoal|Produce charcoal|Char Pit:coal:3|Log Split:wood:4|Soot Sale:gold:2|Coke Oven:iron:5|Black Glass:ore:6
perfect|Land a perfect smelt|Spark Catch:coal:3|Silver Edge:ore:3|Rapid Cooling:focus:2|Red Heat:power:3|Artisan Mark:gold5:4
order|Deliver a supply order|Stamp Duty:gold5:2|Metal Return:iron:2|Tool Oil:coal:3|Packing Crate:wood:3|Guild Steel:ingot:5
bread|Bake berry bread|Sourdough:wheat:3|Preserves:berry:3|Fresh Loaf:bread:6|Baker Pay:gold:2|Picnic:heal:3
skewer|Cook a skewer|Carving:meat:4|Spare Stick:wood:3|Smoked Salt:salt:3|Street Food:gold:2|Two Servings:skewer:6
stew|Cook hunter’s stew|Rich Stock:meat:3|Bay Leaf:herb:4|Pot Scraps:salt:4|Sunday Dinner:bread:5|Simmer:stew:6
pie|Bake harvest pie|Shortcrust:wheat:3|Pie Filling:berry:3|Earth Spice:cap:5|Pastry Box:gold5:4|Whole Pie:pie:6
cook|Prepare any meal|Kitchen Garden:herb:6|Meal Ticket:gold:3|Oven Heat:coal:6|Herbal Tea:heal:5|Travel Lunch:bread:8
crop_wheat|Reap wheat|Full Sheaf:wheat:2|Seed Saving:seed_wheat:3|Hay Bale:wood:4|Breadbasket:bread:5|Grain Market:gold5:4
crop_berry|Reap berries|Fruit Bowl:berry:2|Runner Roots:seed_berry:3|Jam Stall:gold:2|Sugar High:haste:3|Fruit Tart:pie:6
crop_herb|Reap herbs|Leaf Bundle:herb:2|Rootstock:seed_herb:3|First Aid:heal:2|Herbalist Fee:gold:2|Green Bottle:flasks:5
crop_cap|Reap mushrooms|Spore Bed:cap:2|Fungal Culture:seed_cap:3|Rotten Log:wood:3|Forager Pay:gold:2|Hot Soup:soup:6
farm|Harvest a ripe bed|Compost:seed_wheat:5|Cross Pollination:seed_berry:5|Crop Share:gold:2|Wild Spores:seed_cap:5|Market Day:gold5:5
core_sale|Sell a core at a broker|Core Appraisal:gold:1|Crystal Chip:ore:6|Trade Wind:haste:4|Broker Meal:bread:7|Margin Call:gold5:5
sigil_sale|Sell a wild sigil|Stamp Collector:gold:1|Fur Trade:hide:5|Supply Line:wood:4|Waystation:flasks:8|Rare Print:gold5:4
shard_sale|Sell a Choir shard|Shard Cut:gold:1|Polishing Salt:salt:3|Glass Exchange:ore:4|Trade Secret:cores:5|Cut Glass:gold5:3
crest_sale|Sell a boss crest|Royal Seal:gold5:1|Patron Gift:ingot:2|Festival Meal:pie:3|Relic Fund:ore:2|Noble Favor:flasks:2
produce_sale|Sell farm produce|Fair Price:gold:2|Spring Packet:seed_herb:4|Fall Packet:seed_cap:5|Feed Sack:wheat:5|Farm Dividend:gold5:8
lantern|Fill a lantern order|Lightkeeper:gold:1|Lamp Oil:coal:3|Glass Pane:salt:4|Joinery:wood:3|Foundry:iron:4
member_job|Guild member finishes a solo contract|Guild Tax:gold:1|Timber Tithe:wood:4|Common Store:ore:5|Guild Kitchen:wheat:4|Shared Tools:iron:6
rent|Collect nonzero rent|Landlord:gold:1|Garden Dues:seed_berry:3|Tenant Gift:bread:5|Tool Shed:wood:4|Good Lease:gold5:6
order|Deliver a supply order|Local Network:gold:1|Apprentice Lunch:bread:3|Courier:haste:2|Provisions:flasks:6|Quiet Returns:ore:4
journey|Complete a contract away from its issuer|Mileage:gold5:1|Road Snack:berry:1|Travel Light:haste:1|Far Post:cores:3|Letter of Credit:ingot:4"""
