import Foundation

public struct Passage: Equatable, Sendable, Identifiable {
    public var id: String { title }
    public var title: String
    public var lines: [String]

    public init(title: String, lines: [String]) {
        self.title = title
        self.lines = lines
    }

    public var text: String { lines.joined(separator: " ") }

    public var wordCount: Int { ReadingMath.wordCount(in: text) }

    public static func selection(count: Int, dayKey: String) -> [Passage] {
        let library = Passage.library
        guard !library.isEmpty, count > 0 else { return [] }
        let start = dayKey.unicodeScalars.reduce(0) { $0 + Int($1.value) } % library.count
        return (0..<count).map { library[(start + $0) % library.count] }
    }

    public static let library: [Passage] = [
        Passage(title: "Morning kitchen", lines: morningKitchen),
        Passage(title: "A walk with no errand", lines: walk),
        Passage(title: "Rain on the glass", lines: rain),
        Passage(title: "Mending a cuff", lines: mending),
        Passage(title: "The long table", lines: libraryTable),
        Passage(title: "Bread on the second day", lines: bread),
        Passage(title: "The platform", lines: platform),
        Passage(title: "After the watering", lines: watering),
        Passage(title: "The ferry", lines: ferry),
        Passage(title: "Sharpening the knife", lines: knife),
        Passage(title: "The night bus", lines: nightBus),
        Passage(title: "Folding the laundry", lines: laundry),
        Passage(title: "The allotment in March", lines: allotment),
        Passage(title: "Tuning", lines: tuning),
        Passage(title: "A letter by hand", lines: letter),
        Passage(title: "The reading room", lines: readingRoom)
    ]
}

private let morningKitchen: [String] = [
    "The kettle starts before the room is bright.",
    "You set out a cup, a spoon, and the jar of oats.",
    "Water climbs the side of the pot while the street outside is still deciding what kind of day it will be.",
    "A bus sighs at the corner and moves on.",
    "You stir so the oats do not sit in a clump, and the spoon ticks the pot in a slow rhythm.",
    "This is a small sequence, and it asks for your hands more than your opinions.",
    "Steam fogs the glass for a little while and then thins, leaving a clear stripe down the middle of the pane.",
    "You add a pinch of salt because you remember that you like it, not because anyone is watching the recipe.",
    "The first spoonful is too hot, so you stand with the bowl and look at the table.",
    "A list from yesterday lies there, already a little less urgent than it felt when you wrote it.",
    "You eat, and the spoon sounds against the ceramic.",
    "The oats are plain, and plain is the point of starting this way.",
    "When the bowl is empty you rinse it, and the water runs warm over your wrist.",
    "One thing is finished, and the rest of the morning can arrive without being pulled forward."
]

private let walk: [String] = [
    "You leave without a destination written down.",
    "The first block is familiar enough that you could walk it with your eyes half closed, past the bakery vent and the cracked curb.",
    "At the second corner you choose the street you do not usually take.",
    "A tree has dropped small leaves into the gutter, and they collect where the water slows.",
    "Someone has tied a bicycle to a railing with a lock that looks older than the bike.",
    "You are not going to a meeting.",
    "You are letting the walk be the whole errand.",
    "Your shoulders drop somewhere around the fourth block, not because you decided they should, but because the pace is even.",
    "A dog considers you and then returns to a smell in the grass.",
    "You notice a porch painted a color that does not match the house, and you like the mismatch.",
    "There is no score for this.",
    "If you turn around now, the walk still happened.",
    "You keep going until the light changes and the next street offers a bench.",
    "You sit for a minute with your hands open on your knees.",
    "A cyclist passes, then a quiet gap, then another cyclist.",
    "When you stand, the way home is the same length as the way out, and that feels like enough of a plan."
]

private let rain: [String] = [
    "Rain arrives as a sound before it is a view.",
    "It ticks the metal strip above the window, irregular at first, then steady.",
    "You were about to stand up and do the next useful thing.",
    "Instead you stay where you are and watch the glass collect drops that join and run.",
    "Each drop has a short life as itself.",
    "The street darkens by a shade, and the cars slow without drama.",
    "A person with a newspaper over their head laughs at their own invention and keeps walking.",
    "Inside, the room smells faintly of dust lifted by the damp air.",
    "You put a hand on the sill.",
    "The paint is cool.",
    "There is a letter you meant to answer and a cup you meant to wash, and both can wait through this shower.",
    "The point of staying is not to become someone who stares at weather for a living.",
    "The point is to let one stretch of time be only what it is.",
    "The rain thins.",
    "A bright edge appears at the end of the block, ordinary and welcome.",
    "You wait until the ticking stops, then you wash the cup, which takes less time than the decision to wash it."
]

private let mending: [String] = [
    "The cuff has frayed along one side, a pale ladder of threads.",
    "You thread a needle near the window, where the light is honest, and you knot the end twice.",
    "The first stitches are uneven.",
    "You pull them out and start again, smaller, closer to the edge.",
    "Mending is slower than replacing, and that is part of why you are doing it.",
    "The shirt is not rare.",
    "It fits, and the cloth still has years in it if the edge is held.",
    "You think about nothing in particular, then about the way the needle resists and then slips through.",
    "A car alarm starts down the block and gives up.",
    "Your stitches make a low ridge that you can feel with a thumb.",
    "It will show, a little, if someone looks closely.",
    "You decide that a visible repair is better than a hidden hole.",
    "When the length is done you tie off and bite the thread, which is not elegant and works.",
    "You shake the sleeve.",
    "The cuff lies flat.",
    "You hang the shirt where you will see it in the morning, a finished edge waiting for an ordinary day."
]

private let libraryTable: [String] = [
    "The long table in the reading room is scarred in a way that makes it friendly.",
    "You take a seat at the end, not the middle, and you set down a book you chose because the first sentence was calm.",
    "Around you, people turn pages at different speeds.",
    "A pencil rolls and is caught.",
    "Nobody is performing concentration, or if they are, they are quiet about it.",
    "You read a paragraph and then read it again, not as a test, but because the second time the picture is clearer.",
    "The chair is hard.",
    "You shift, and the shift is the only fidget you allow yourself for a while.",
    "Light from a high window falls on the wood in a rectangle that moves, slowly, as the afternoon turns.",
    "You are not trying to finish the book.",
    "You are trying to be a person who sat and read.",
    "When your attention leaves, you notice that it left, and you come back to the line you were on.",
    "That return is the skill.",
    "At the end of the chapter you close the book with a finger in it and look up.",
    "The room is the same.",
    "You are a little more here than you were when you sat down."
]

private let bread: [String] = [
    "The loaf is better on the second day, when the crust has settled into something you can cut without crushing.",
    "You take the knife with the long blade and you saw, letting the weight of the steel do more than your wrist.",
    "The inside is uneven, which means it was baked by a person and not by a tunnel of machines.",
    "You toast one slice and leave the other plain.",
    "Butter melts into the toast and stops at the crust.",
    "You eat standing at the counter, which is allowed when you live alone and also when you do not.",
    "Crumbs fall.",
    "You will wipe them, but not before the slice is gone.",
    "There is a pleasure in food that asks you to chew and does not arrive already designed for one hand.",
    "You taste salt, then the faint sweetness of a well-baked edge.",
    "Outside, the day is proceeding without your commentary.",
    "You pour water and drink it all.",
    "The second slice can wait for later, wrapped, not forgotten.",
    "You wipe the counter in one pass.",
    "The knife is washed and dried so it will not spot.",
    "A small meal, accounted for, sits warmly in the next hour and does not ask to be photographed."
]

private let platform: [String] = [
    "The platform clock is a minute ahead of your phone, and you decide to trust the clock that belongs to the trains.",
    "You are early, which feels like a luxury you did not schedule on purpose.",
    "You are a person with a bag, a ticket, and a few unclaimed minutes.",
    "The tracks shine where they have been worn.",
    "An announcement names a stop you are not taking, and the vowels echo off the roof.",
    "You walk to the painted line and then back to the bench, not from nerves, but because standing still is its own work.",
    "A pigeon inspects a paper cup and finds it empty.",
    "When the train comes it pushes a cushion of air ahead of it, and everyone on the platform leans a little without meaning to.",
    "Doors open.",
    "You board and choose a seat that faces the direction of travel.",
    "The station slides away.",
    "For the length of this ride you have a window and a reason to look at back gardens, graffiti, and a river that appears and vanishes.",
    "You let the phone stay in the bag.",
    "The next stop is announced in plenty of time.",
    "You stand when it is yours, and the day continues on foot."
]

private let watering: [String] = [
    "The pots on the step were dry enough that the soil had pulled away from the sides.",
    "You fill a jug at the tap and you water slowly, pausing when the surface shines, waiting for the water to sink before you add more.",
    "A fast pour would run off and convince you that you had done the job.",
    "Slow is how the roots actually drink.",
    "The basil smells brighter as soon as it is wet.",
    "The rosemary does not announce itself, but the leaves are less grey.",
    "You pull one yellow leaf and leave the rest.",
    "A neighbor nods from the sidewalk and does not stop to talk, which is a complete conversation.",
    "You wipe your hands on your trousers and immediately regret it, then laugh once, quietly.",
    "The jug is lighter now.",
    "You set it upside down to drain.",
    "Evening is coming in at the edges of the street, not dark yet, just less insistent.",
    "You sit on the step while the pots tick, a few last drops hitting the saucer.",
    "Nothing about this will be scored.",
    "The plants will look the same tomorrow to anyone walking past.",
    "You will know they were watered, and that is a private fact, the kind worth having at the end of a day."
]

private let ferry: [String] = [
    "The ferry leaves at six, and after that the island belongs to whoever stayed.",
    "You watch it shrink from the end of the pier until the wake has smoothed over.",
    "The shop pulls its shutter halfway down, which here means it is still open if you knock.",
    "You walk the shore road with a pencil in your pocket and nothing you have to write.",
    "Gulls argue over something small on the rocks and then forget it.",
    "It is strange how long an hour becomes when no one is asking for it.",
    "The tide goes about its work, lifting one line of weed and setting down another.",
    "You find you can follow a single thought to its end, which does not happen often on the mainland.",
    "A man is painting the underside of a boat that will not go back in the water until spring.",
    "The light turns the color of weak tea and the first lamp comes on above the harbor office.",
    "By then you have done nothing worth reporting.",
    "You sit on the low wall with your hands in your sleeves and listen to a rope tap against a mast.",
    "Tomorrow the ferry will come back and bring the usual questions with it.",
    "Tonight there is only the wall, the rope, and the patient sound of the water."
]

private let knife: [String] = [
    "The knife has been dull for a month, and you have been pressing harder instead of fixing it.",
    "Tonight you take the stone down from the shelf and set it on a folded towel.",
    "A little water darkens the surface and sits there in a thin sheet.",
    "You lay the blade almost flat, lift the spine by the width of a coin, and draw it toward you.",
    "The sound is quiet and even, like someone sweeping a step two houses away.",
    "Ten strokes on one side, then ten on the other, counting under your breath.",
    "A grey paste gathers on the stone, which means the work is happening.",
    "Your wrist finds the angle after a while and stops asking your head about it.",
    "You wipe the blade on the towel and look along the edge toward the lamp.",
    "Where it was a bright line, it is now nothing at all, and that is what you wanted.",
    "An onion is waiting on the board.",
    "The knife goes through it with no push, and the slices fall over in order.",
    "You rinse the stone, stand it on its end to dry, and put the knife back in the block.",
    "It took twelve minutes, and every meal this week will be a little easier for it."
]

private let nightBus: [String] = [
    "The last bus runs every forty minutes, so you learn to stand still.",
    "The shelter has one working light and a timetable someone has corrected by hand.",
    "Across the road a bakery is already awake, its back door open to let the heat out.",
    "When the bus comes it is nearly empty and brighter than it needs to be.",
    "You take the seat behind the middle doors, where the heater blows on your ankles.",
    "A woman two rows ahead is asleep with her bag held in both arms.",
    "The driver brakes gently for her at every stop, as though the bus were carrying something that could spill.",
    "Shop fronts slide past with their grilles down and one sign left on for no one.",
    "You notice which windows in the flats are still lit and wonder, without needing an answer, who is up.",
    "The route takes the long way around the park because it always has.",
    "Nobody on board is trying to save time.",
    "At the hospital stop a nurse gets on, says good night to the driver by name, and sits down with a long breath.",
    "Your street is the one after the bridge.",
    "You press the bell early and stand, steadying yourself on the cold rail, ready to walk the last part."
]

private let laundry: [String] = [
    "The basket has been sitting at the foot of the bed since morning.",
    "You tip it out and the clothes land in a warm heap that smells of soap and a little of sun.",
    "Towels first, because they are easy and give you a flat stack to build on.",
    "Corner to corner, then in half, then in thirds, the way you were shown once and never changed.",
    "Shirts ask for more attention.",
    "You smooth each one with the side of your hand before turning the sleeves in.",
    "A button is hanging by one thread, and you put that shirt aside rather than pretend you did not see it.",
    "The socks are a small puzzle that mostly solves itself.",
    "One is always left over, and you lay it on the dresser to wait for its pair.",
    "Somewhere in the middle of the pile your breathing has slowed to match the work.",
    "The room is quiet except for cloth against cloth.",
    "You are not improving anything about yourself.",
    "You are making a heap into four stacks, and the stacks will come apart again by next week.",
    "That does not make it pointless.",
    "You carry the towels to the shelf, the shirts to the rail, and slide the drawer shut with your knee."
]

private let allotment: [String] = [
    "The ground is still cold enough that the spade rings when it finds a stone.",
    "You turn one row at a time and leave the clods rough, the way the old man on the next plot told you to.",
    "Frost will break them down better than you can.",
    "A robin follows two steps behind, taking what the spade turns up.",
    "It has no fear of you at all, only of missing a worm.",
    "Your back begins to complain around the fourth row, so you stop and lean on the handle.",
    "From here you can see the whole site, a patchwork of sheds, water butts, and canes left standing from last year.",
    "Smoke rises straight up from someone's small fire.",
    "Nothing is growing yet except the rhubarb, which has pushed up a few red knuckles under its pot.",
    "You lift the pot to look and put it back.",
    "There is a kind of work that shows nothing for weeks, and this is it.",
    "The seeds are still in their packets in the kitchen drawer.",
    "What you are doing today is making a place for them, which is slower than planting and matters more.",
    "You finish the last row as the light goes flat.",
    "The spade gets wiped, the gate gets latched, and your boots leave the only marks on the path."
]

private let tuning: [String] = [
    "The guitar has been in its case since autumn, and the strings have drifted wherever they liked.",
    "You sit on the edge of the bed and rest it on your knee.",
    "The lowest string first, turned up slowly until the note stops wobbling against the one in your head.",
    "You do not use the app for this.",
    "You hold the fifth fret and let two strings ring together, and listen for the beat between them.",
    "When they are far apart the beat is fast, like a moth at a window.",
    "As you turn the peg it slows, and slows, and then there is one sound where there were two.",
    "That moment cannot be rushed, and it cannot be faked.",
    "Each string is checked against the one before it, so a mistake early on travels all the way up.",
    "You find one at the third string and go back without annoyance.",
    "The wood has warmed against your arm by now.",
    "A chord, played open, rings longer than you expected and fills the corner of the room.",
    "You play it again, only that, and let it fade completely before moving.",
    "There is no song planned for tonight.",
    "Getting six strings to agree was the whole of it, and you put the guitar back on its stand instead of in the case."
]

private let letter: [String] = [
    "You have owed this letter for most of a year.",
    "The paper is the plain kind, and the pen is the one that skips unless you hold it upright.",
    "You write the date in the corner and then the name, and stop there for a while.",
    "On a screen you would have typed three openings by now and deleted them all.",
    "Here a crossed out line stays on the page, so you think before the pen moves.",
    "You begin with the weather, because that is how letters have always cleared their throat.",
    "Then the news, in the order it comes to you instead of the order of importance.",
    "Your handwriting leans more as you go, and the lines climb a little toward the right.",
    "It looks like you, which a typed message never quite does.",
    "Halfway down the second page you say the thing you sat down to say.",
    "It takes two sentences and is less difficult than the year of not writing it.",
    "The envelope needs an address you have to look up in an old notebook.",
    "You press the flap down with the heel of your hand and prop it against the lamp.",
    "It will go in the box on the corner tomorrow, and after that it is out of your hands, which is a relief."
]

private let readingRoom: [String] = [
    "The reading room opens at nine, and the same five people are waiting when the doors unlock.",
    "Nobody speaks, but there is a nod for each face.",
    "You take the desk by the tall window because the morning light reaches it first.",
    "The chair creaks once when you sit and then keeps quiet.",
    "The book you asked for yesterday is on the trolley with a paper slip in it bearing your name.",
    "It is heavier than it looked in the catalogue and smells faintly of a cupboard.",
    "You open it flat and begin where the last reader left a pencil dot in the margin.",
    "For the first few pages your attention keeps reaching for your pocket.",
    "There is nothing in your pocket.",
    "The phone is in a locker downstairs, behind a small brass key on a loop of string.",
    "After a while the reaching stops, the way a tap stops dripping once the washer settles.",
    "Sentences begin to join up.",
    "Across the room someone turns a page and someone else uncaps a pen, and these are the loudest sounds for an hour.",
    "When you next look up the light has moved off your desk onto the floor.",
    "You mark your place with the slip and sit a moment longer, unwilling to stand and break it."
]
