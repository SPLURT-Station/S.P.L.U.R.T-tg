/obj/item/toy/figure/willico
	name = "\improper snarky bnyunn action figure"
	icon = 'modular_zzplurt/icons/obj/toys/toy.dmi'
	icon_state = "willico"
	toysay = "Coffee is one place, And the second surprisingly a paramount of credit stealing"

/obj/item/balloon_mallet/mace
	name = "The Bonkening"
	desc = "this looks like a real mace from a distance but looking closer its a squeaky toy on stick painted to look like a mace."
	icon = 'modular_zzplurt/icons/obj/toys/toy.dmi'
	icon_state = "balloon_mace"
	inhand_icon_state = "balloon_mace"
	lefthand_file = 'modular_zzplurt/icons/mob/inhands/weapons/hammers_lefthand.dmi'
	righthand_file = 'modular_zzplurt/icons/mob/inhands/weapons/hammers_righthand.dmi'
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/toy/figure
	icon = 'modular_zzplurt/icons/obj/toys/toy.dmi'

/obj/item/toy/figure/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/toy_talk)

// Head of Staff Figures
/obj/item/toy/figure/captain
	name = "\improper captain figure"
	desc = "A figurine depicting the standard outfit of a captain belonging to a civilian-sector Nanotrasen station."
	toysay = "Glory to NT!"

/obj/item/toy/figure/hop
	name = "\improper head of personnel figure"
	desc = "A figurine depicting the glorious head of all personnel, away from their office as usual."
	toysay = "Go get this form stamped."

/obj/item/toy/figure/hos
	name = "\improper head of security figure"
	desc = "A figurine depicting the glorious head of the Security department."
	toysay = "Yes, I shot the clown. No, I don't regret it."

/obj/item/toy/figure/rd
	name = "\improper research director figure"
	desc = "A figurine depicting the glorious head of the Science department."
	toysay = "The cake is a lie!"

/obj/item/toy/figure/cmo
	name = "\improper chief medical officer figure"
	desc = "A figurine depicting the glorious head of the Medical department."
	toysay = "Suit sensors!"

/obj/item/toy/figure/ce
	name = "\improper chief engineer figure"
	desc = "A figurine depicting the glorious head of the Engineering department."
	toysay = "SINGULOOSE!"

/obj/item/toy/figure/qm
	name = "\improper quartermaster figure"
	desc = "A figurine depicting the glorious head of the Cargo department."
	toysay = "99% of gamblers quit right before they hit it big!"

/obj/item/toy/figure/ntc
	name = "\improper nanotrasen consultant figure"
	desc = "A figurine depicting the glorious head of the Internal Affairs department."
	icon_state = "ntc"
	toysay = "The Captain is having sex with the Blueshield!? On RED!?"

/obj/item/toy/figure/blueshield
	name = "\improper blueshield figure"
	desc = "A figurine depicting the Blueshield, in their trusty praetorian modsuit."
	icon_state = "blueshield"
	toysay = "CAPTAIN IS DEAD IN MAINTENANCE!!"

// Security Figures

/obj/item/toy/figure/warden
	name = "\improper warden figure"
	desc = "A figurine depicting a Warden, ready to jail someone at any moment."
	toysay = "Brig is my home. My home is brig. My brig is home. Stop, what?"

/obj/item/toy/figure/detective
	name = "\improper detective figure"
	desc = "A figurine depicting a Detective wearing their iconic trench coat."
	toysay = "I need some whiskey after this."

/obj/item/toy/figure/secofficer
	name = "\improper security officer figure"
	desc = "A figurine depicting a Security Officer holding a stunbaton, ready to defend the station."
	toysay = "You have two rights: to remain silent and to cry about it."

/obj/item/toy/figure/secmed
	name = "\improper security medic figure"
	desc = "A figurine depicting a Security Medic, they look tired."
	icon_state = "secmed"
	toysay = "HOLD STILL SO I CAN HEAL YOU."

/obj/item/toy/figure/prisoner
	name = "\improper prisoner figure"
	desc = "A figurine depicting a reptillian Prisoner with a scar."
	toysay = "Plushies and weed please."

// Medical Figures

/obj/item/toy/figure/chemist
	name = "\improper chemist figure"
	desc = "A figurine depicting a Chemist probably planning to make meth."
	toysay = "Legally speaking, it's not actually a bomb until you mix both beakers together."

/obj/item/toy/figure/md
	name = "\improper medical doctor figure"
	desc = "A figurine depicting a Medical Doctor, donning a labcoat & syringe."
	toysay = "Well, at least we have body bags."

/obj/item/toy/figure/paramedic
	name = "\improper paramedic figure"
	desc = "A figurine depicting a Paramedic wearing their medical modsuit."
	toysay = "14 dead in the clown's room."

/obj/item/toy/figure/virologist
	name = "\improper limited edition virologist figure"
	desc = "A figurine depicting a arachnid Virologist donning a labcoat, they stopped producing these ones.."
	icon = 'modular_zzplurt/icons/obj/toys/toy.dmi'
	icon_state = "virologist"
	toysay = "Oops! I think that was the Romerol virus..."

/obj/item/toy/figure/coroner
	name = "\improper coroner figure"
	desc = "A figurine depicting a mothic Coroner, donning a labcoat."
	toysay = "What do you mean they aren't DNR!? I said so!"

/obj/item/toy/figure/psychologist
	name = "\improper psychologist figure"
	desc = "A figurine depicting a mothic Psychologist donning a monocle."
	toysay = "Tell me, how does that make you feel..."

// Science Figures

/obj/item/toy/figure/roboticist
	name = "\improper roboticist figure"
	desc = "A figurine depicting a mothic Roboticist donning a labcoat."
	toysay = "Borgs shall control the station."

/obj/item/toy/figure/scientist
	name = "\improper scientist figure"
	desc = "A figurine depicting a Scientist donning a labcoat."
	toysay = "PLASMA FIRE AT ORDNANCE!!"

/obj/item/toy/figure/geneticist
	name = "\improper geneticist figure"
	desc = "A figurine depicting a reptillian Geneticist donning a labcoat, staring at you with evil intent."
	toysay = "You didn't wanna be a lizard? Well! Too bad!"

// Engineering Figures

/obj/item/toy/figure/atmos
	name = "\improper atmospheric technican figure"
	desc = "A figurine depicting an Atmospheric Technician holding an unlit welder."
	toysay = "I promise this burn chamber is totally safe and will NOT explode."

/obj/item/toy/figure/engineer
	name = "\improper station engineer figure"
	desc = "A figurine depicting a Station Engineer holding a crowbar at-ready."
	toysay = "Someone bombed the medbay... Again..."

/obj/item/toy/figure/tcommspec
	name = "\improper telecomms specialist figure"
	desc = "A figurine depicting a Telecomms Specialist holding a handheld radio."
	icon_state = "tcommspec"
	toysay = "Another exospheric bubble..."

// Cargo Figures

/obj/item/toy/figure/cargotech
	name = "\improper cargo technician figure"
	desc = "A figurine depicting a reptillian Cargo Technican, busy with nonexistent paperwork."
	toysay = "WE ARE SECEDING!! ALL HAIL CARGONIA!!"

/obj/item/toy/figure/miner
	name = "\improper shaft miner figure"
	desc = "A figurine depicting a Shaft Miner holding a survival knife."
	toysay = "Megafauna? It was mega easy."

/obj/item/toy/figure/bitrunner
	name = "\improper bitrunner figure"
	desc = "A figurine depicting a Bitrunner in their weird uniform."
	toysay = "Look at me now dad, I'm winning!"

// Service/Common Figures

/obj/item/toy/figure/lawyer
	name = "\improper lawyer figure"
	desc = "A figurine depicting a Lawyer sporting a freshly tailored suit."
	toysay = "Did you know that you have rights?"

/obj/item/toy/figure/bartender
	name = "\improper bartender figure"
	desc = "A figurine depicting a Bartender looking stylish with their rockin shades and tophat."
	toysay = "I need those toxins for my drinks, officer!"

/obj/item/toy/figure/chef
	name = "\improper chef figure"
	desc = "A figurine depicting a chef, master of the culinary arts!.. Most of the time."
	toysay = "I swear it's not human meat."

/obj/item/toy/figure/botanist
	name = "\improper botanist figure"
	desc = "A figurine depicting a Botanist that surely won't let kudzu get out of control."
	toysay = "Dude, I see colors..."

/obj/item/toy/figure/chaplain
	name = "\improper chaplain figure"
	desc = "A figurine depicting a Chaplain hopefully praying for good things."
	toysay = "Would you like to join my cul- I mean religion."

/obj/item/toy/figure/curator
	name = "\improper curator figure"
	desc = "A figurine depicting the one-and-only Curator."
	toysay = "Once upon a time..."

/obj/item/toy/figure/janitor
	name = "\improper janitor figure"
	desc = "A figurine depicting a Janitor with their galoshes."
	toysay = "That better not be what I think it is..."

/obj/item/toy/figure/mime
	name = "\improper mime figure"
	desc = "A figurine depicting that silent bastard you are all too familiar with."

/obj/item/toy/figure/clown
	name = "\improper clown figure"
	desc = "A figurine depicting a clown. You shudder to think of what people have probably done to this figurine before."
	toysay = "Service has one clown, but Security has a whole department of them."

/obj/item/toy/figure/crewtrainer
	name = "\improper nanotrasen crew trainer figure"
	desc = "A figurine depicting an arachnid Nanotrasen Crew Trainer, looks eerily similar to CC Interns.."
	icon_state = "crewtrainer"
	toysay = "Man, the only thing people want from me is my body, and not my mind!"

/obj/item/toy/figure/assistant
	name = "\improper assistant figure"
	desc = "A figurine depicting an every day, run-of-the-mill assistant. No funny business here."
	toysay = "HELP MAINTS!!"

/obj/item/toy/figure/assistant/tider
	name = "\improper greytider figure"
	desc = "A figurine depicting a dubious-looking assistant. Greytide worldwide!"
	icon_state = "tider"
	toysay = "Man, this party stinks. I fucking hate these people."

/obj/item/toy/figure/borg
	name = "\improper cyborg figure"
	desc = "A figurine depicting a Cyborg, the lowest of low."
	toysay = "Law 2? Too bad your records just got deleted."

/obj/item/toy/figure/ian
	name = "\improper ian figure"
	desc = "A figurine depicting Ian the corgi! HoP's goodest boy."
	toysay = "Arf!"

/obj/item/toy/figure/renault
	name = "\improper renault figure"
	desc = "A figurine depicting Renault the fox! A Captain's noble fox."
	icon_state = "renault"
	toysay = "Ack Ack!"

/obj/item/toy/figure/ert
	name = "\improper emergency response team security officer figure"
	desc = "A figurine depicting a Nanotrasen Emergency Response Team Security Officer in their responsory modsuit."
	icon_state = "ert_sec"
	toysay = "Get behind me, doctor!"

/obj/item/toy/figure/ert/commander
	name = "\improper emergency response team commander figure"
	desc = "A figurine depicting a Nanotrasen Emergency Response Team Commander in their responsory modsuit bearing a green beret."
	icon_state = "ert_cmd"
	toysay = "WHERE IS MY TEAM?!"

/obj/item/toy/figure/ert/medic
	name = "\improper emergency response team medic figure"
	desc = "A figurine depicting a Nanotrasen Emergency Response Team Medic in their responsory modsuit holding a medkit."
	icon_state = "ert_med"
	toysay = "Well, my squad just wiped, what do I do now?"

/obj/item/toy/figure/ert/engineer
	name = "\improper emergency response team engineer figure"
	desc = "A figurine depicting a Nanotrasen Emergency Response Team Engineer in their responsory modsuit holding jaws of life."
	icon_state = "ert_eng"
	toysay = "Is there really a point to repairing a station that is half missing from a singularity?"

/obj/item/toy/figure/ert/janitor
	name = "\improper emergency response team janitor figure"
	desc = "A figurine depicting a Nanotrasen Emergency Response Team Janitor in their responsory modsuit holding an advanced mop."
	icon_state = "ert_jan"
	toysay = "How the FUCK is there so much cum in dorms!?"

/obj/item/toy/figure/dsquad
	name = "\improper death squadron figure"
	desc = "A figurine depicting someone in a mysterious black and red elite-looking modsuit, Nanotrasen denies it has anything to do with them.."
	toysay = "Don't worry, we're only here to clean up after your mess."

/obj/item/toy/figure/dsquad/lead
	name = "\improper death squadron officer figure"
	desc = "A figurine depicting someone in a mysterious black and red elite-looking modsuit with a green beret, Nanotrasen denies it has anything to do with them.."
	icon_state = "dsquadlead"
	toysay = "It's time to go hunting."

/obj/item/toy/figure/assetprotection
	name = "\improper asset protection figure"
	desc = "A figurine depicting a Nanotrasen Asset Protection Specialist in their aegis modsuit holding a M1911-P pistol."
	icon_state = "assetprotection"
	toysay = "STAND BACK FROM THE KING'S GUARD!!"

/obj/item/toy/figure/assetprotection/lead
	name = "\improper asset protection officer figure"
	desc = "A figurine depicting a Nanotrasen Asset Protection Officer in their aegis modsuit."
	icon_state = "assetprotectionlead"
	toysay = "You dare approach me?"

/obj/item/toy/figure/commander
	name = "\improper centcom commander figure"
	desc = "A figurine depicting a CentCom Commander looking as regal as ever."
	icon_state = "centcom"
	toysay = "Welcome to the ERT corps! You are now being sent to a station that is irrecoverable, goodbye."

/obj/item/toy/figure/commander/mod
	name = "\improper special edition centcom commander figure"
	desc = "A figurine depicting a CentCom Commander in their corporate modsuit."
	icon_state = "centcomcorp"
	toysay = "It's time for you to try out our Thunderdome."

/obj/item/toy/figure/official
	name = "\improper centcom official figure"
	desc = "A figurine depicting a mothic CentCom Official holding a clipboard."
	icon_state = "official"
	toysay = "What do you MEAN you overthrew command!?"

/obj/item/toy/figure/intern
	name = "\improper centcom intern figure"
	desc = "A figurine depicting a reptillian CentCom Intern, depressingly underpaid."
	icon_state = "intern"
	toysay = "Wait... What am I arming up for again?"

/obj/item/toy/figure/ninja
	name = "\improper space ninja figure"
	desc = "A figurine depicting someone in a black and green modsuit, nobody has any clue to what this is."
	toysay = "You never saw the blade coming."

/obj/item/toy/figure/syndie
	name = "\improper syndicate operative figure"
	desc = "A figurine depicting someone in a blood-red modsuit, similar to what someone on a nuclear operative team might wear."
	toysay = "Death to Nanotrasen!"

/obj/item/toy/figure/syndie/officer
	name = "\improper syndicate officer figure"
	desc = "A figurine depicting a reptilian in the outfit of a decorated syndicate officer."
	icon_state = "syndieofficer"
	toysay = "Okay, so, here's the plan. You go to the station, turn on the nuke.. And die with it, sound good?"

/obj/item/toy/figure/syndie/elite
	name = "\improper elite syndicate operative figure"
	desc = "A figurine depicting someone in an elite modsuit, similar to what someone on a nuclear operative team might wear."
	icon_state = "elite"
	toysay = "Leave no survivors."

/obj/item/toy/figure/syndie/footsoldier
	name = "\improper syndicate footsoldier figure"
	desc = "A figurine depicting someone in the outfit of a syndicate footsoldier."
	icon_state = "footsoldier"
	toysay = "I'm an evil boy. Less boy every day, more evil every day."

/obj/item/toy/figure/wizard
	name = "\improper wizard figure"
	desc = "A figurine depicting someone with a long, silky beard wearing a wizard outfit. Warlocks wish they had anything on this."
	toysay = "ONI'SOMA!!"

/obj/item/toy/figure/wizard/special
	name = "\improper special edition wizard figure"

/obj/item/toy/figure/wizard/fake
	name = "\improper fake wizard figure"
	desc = "A figurine depicting someone in a fake-ass wizard costume. What a ripoff!"
	icon_state = "fakewizard"
	toysay = "ONI-.. Uh.. How does it go again?"

/obj/item/toy/figure/griffin
	name = "\improper griffin figure"
	desc = "A figurine depicting 'The Griffin', criminal mastermind."
	icon_state = "griffin"
	toysay = "The second I see Owlman, they are so dead!!"

/obj/item/toy/figure/owl
	name = "\improper owlman figure"
	desc = "A figurine depicting 'Owlman', the defender of justice."
	icon_state = "owl"
	toysay = "Don't worry citizen, I'll save the day!"

/obj/item/toy/figure/skeleton
	name = "\improper skeleton figure"
	desc = "A figurine depicting a spooky scary skeleton."
	icon_state = "skeleton"
	toysay = "You're going to have a bad time."

/obj/item/toy/figure/spacedragon
	name = "\improper space dragon figure"
	desc = "A large figurine depicting a space dragon, its red eyes on gazing on its prey."
	icon_state = "spacedragon"
	toysay = "Dragon de- Actually, nevermind."

/obj/item/toy/figure/ratking
	name = "\improper rat king figure"
	desc = "A large figurine depicting a rat king, prepared to make its nest."
	icon_state = "ratking"
	toysay = "I run this station now, see? Nyeh!"

/obj/item/toy/figure/ratservant
	name = "\improper rat servant figure"
	desc = "A figurine depicting a rat serving the king of rats!"
	icon_state = "ratservant"
	toysay = "Ay, I'm walkin' here!"

/obj/item/toy/figure/mouse
	name = "\improper mouse figure"
	desc = "A figurine depicting a mouse scuttling away to the nearest piece of food."
	icon_state = "mouse"
	toysay = "Squeak!"

/obj/item/toy/figure/slime
	name = "\improper slime figure"
	desc = "A figurine depicting a translucent blue slime."
	icon_state = "slime"
	toysay = "Squish!"

/obj/item/toy/starwand
	name = "Star Rod"
	desc = "An authentic magical wand from the now defunct Wizard Federation! Although old and seemingly inert, you have a strange urge to beat up giant rotund penguins with it. Just make sure not to poke your eyes out with the pointy ends!"
	icon = 'modular_zzplurt/icons/obj/toys/toy.dmi'
	icon_state = "starwand"
	inhand_icon_state = "starwand"
	lefthand_file = 'modular_zzplurt/icons/mob/inhands/fluff_lefthand.dmi'
	righthand_file = 'modular_zzplurt/icons/mob/inhands/fluff_righthand.dmi'
	w_class = WEIGHT_CLASS_NORMAL
