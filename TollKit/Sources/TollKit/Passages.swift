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
        Passage(title: "After the watering", lines: watering)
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
