import Foundation

struct PatternDefinition {
    let regex: NSRegularExpression
    let category: PatternCategory
    let baseConfidence: Double
    let reframeKey: String  // Key to look up reframes

    init?(pattern: String, category: PatternCategory, reframeKey: String, baseConfidence: Double = 0.85) {
        do {
            self.regex = try NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
        } catch {
            #if DEBUG
            assertionFailure("[Axo] Invalid regex pattern '\(pattern)': \(error.localizedDescription)")
            #endif
            return nil
        }
        self.category = category
        self.reframeKey = reframeKey
        self.baseConfidence = baseConfidence
    }
}

// Extended categories for more nuanced detection
enum PatternCategory: String, CaseIterable {
    case selfLabeling = "Self-Labeling"
    case absoluteNegative = "Absolute Negative"
    case selfBlame = "Self-Blame"
    case catastrophizing = "Catastrophizing"
    case worthlessness = "Worthlessness"
    case hopelessness = "Hopelessness"
    case socialComparison = "Social Comparison"
    case mindReading = "Mind Reading"
    case fortuneTelling = "Fortune Telling"
    case emotionalReasoning = "Emotional Reasoning"
    case shouldStatements = "Should Statements"
    case discounting = "Discounting Positives"
    case personalization = "Personalization"
    case magnification = "Magnification"
    case filtering = "Mental Filtering"
    case impostor = "Impostor Syndrome"
    case helplessness = "Helplessness"
    case selfDoubt = "Self-Doubt"
    case regret = "Regret"
    case anxiety = "Anxiety"

    var description: String {
        switch self {
        case .selfLabeling:
            return "Calling yourself negative names"
        case .absoluteNegative:
            return "Using words like 'always' or 'never'"
        case .selfBlame:
            return "Taking all the blame on yourself"
        case .catastrophizing:
            return "Expecting the worst possible outcome"
        case .worthlessness:
            return "Feeling undeserving or valueless"
        case .hopelessness:
            return "Feeling like things will never improve"
        case .socialComparison:
            return "Comparing yourself unfavorably to others"
        case .mindReading:
            return "Assuming you know what others think"
        case .fortuneTelling:
            return "Predicting negative outcomes"
        case .emotionalReasoning:
            return "Treating feelings as facts"
        case .shouldStatements:
            return "Placing unrealistic demands on yourself"
        case .discounting:
            return "Dismissing your achievements"
        case .personalization:
            return "Taking blame for things outside your control"
        case .magnification:
            return "Blowing things out of proportion"
        case .filtering:
            return "Focusing only on the negatives"
        case .impostor:
            return "Feeling like a fraud despite evidence"
        case .helplessness:
            return "Feeling unable to change or act"
        case .selfDoubt:
            return "Questioning your abilities"
        case .regret:
            return "Dwelling on past decisions"
        case .anxiety:
            return "Worrying about future outcomes"
        }
    }

    var reframePrompt: String {
        switch self {
        case .selfLabeling:
            return "What if you described the situation, not yourself?"
        case .absoluteNegative:
            return "What if you thought about specific situations instead?"
        case .selfBlame:
            return "What other factors might have contributed?"
        case .catastrophizing:
            return "What's a more balanced way to look at this?"
        case .worthlessness:
            return "What would you say to a friend who felt this way?"
        case .hopelessness:
            return "What small step could you take today?"
        case .socialComparison:
            return "What strengths do you have that others might not?"
        case .mindReading:
            return "Do you have evidence for what they think?"
        case .fortuneTelling:
            return "What other outcomes are possible?"
        case .emotionalReasoning:
            return "What facts might contradict this feeling?"
        case .shouldStatements:
            return "What if you replaced 'should' with 'I'd like to'?"
        case .discounting:
            return "What would you tell a friend who achieved this?"
        case .personalization:
            return "What factors were outside your control?"
        case .magnification:
            return "How might this look a year from now?"
        case .filtering:
            return "What's one thing that went well?"
        case .impostor:
            return "What evidence shows you belong here?"
        case .helplessness:
            return "What's one small thing you could try?"
        case .selfDoubt:
            return "When have you succeeded at something similar?"
        case .regret:
            return "What did you learn from this experience?"
        case .anxiety:
            return "What can you control right now?"
        }
    }
}

class PatternLibrary {
    static let shared = PatternLibrary()

    let patterns: [PatternDefinition]

    private init() {
        // Use compactMap to safely filter out any patterns that fail to compile
        patterns = [
            // ============================================
            // SELF-LABELING: "I'm [negative label]"
            // Core identity-attacking statements
            // ============================================

            // Intelligence-related
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:so\s+)?(?:stupid|dumb|dense|thick|slow)"#,
                category: .selfLabeling,
                reframeKey: "stupid",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+am\s+(?:so\s+)?(?:stupid|dumb|dense|thick|slow)"#,
                category: .selfLabeling,
                reframeKey: "stupid",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:such\s+)?an?\s+(?:idiot|moron|dummy|dimwit|fool|imbecile)"#,
                category: .selfLabeling,
                reframeKey: "idiot",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+am\s+(?:such\s+)?an?\s+(?:idiot|moron|dummy|dimwit|fool|imbecile)"#,
                category: .selfLabeling,
                reframeKey: "idiot",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"what\s+an?\s+(?:idiot|moron|fool)\s+i\s+am"#,
                category: .selfLabeling,
                reframeKey: "idiot",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+have\s+(?:no|zero)\s+(?:brain|brains|intelligence|common\s+sense)"#,
                category: .selfLabeling,
                reframeKey: "no_brain",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])my\s+brain\s+(?:doesn'?t|does\s+not)\s+work"#,
                category: .selfLabeling,
                reframeKey: "brain_broken",
                baseConfidence: 0.85
            ),

            // Failure-related
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:such\s+)?a\s+(?:total\s+|complete\s+|utter\s+)?failure"#,
                category: .selfLabeling,
                reframeKey: "failure",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+am\s+(?:such\s+)?a\s+(?:total\s+|complete\s+|utter\s+)?failure"#,
                category: .selfLabeling,
                reframeKey: "failure",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:such\s+)?a\s+(?:total\s+|complete\s+)?loser"#,
                category: .selfLabeling,
                reframeKey: "loser",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+am\s+(?:such\s+)?a\s+(?:total\s+|complete\s+)?loser"#,
                category: .selfLabeling,
                reframeKey: "loser",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+a\s+(?:complete\s+|total\s+)?screw\s*-?\s*up"#,
                category: .selfLabeling,
                reframeKey: "screwup",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+a\s+(?:complete\s+|total\s+)?mess\s*-?\s*up"#,
                category: .selfLabeling,
                reframeKey: "messup",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+a\s+(?:complete\s+|total\s+)?fuck\s*-?\s*up"#,
                category: .selfLabeling,
                reframeKey: "fuckup",
                baseConfidence: 0.95
            ),

            // Worth-related
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:so\s+)?(?:worthless|useless|pointless|meaningless)"#,
                category: .selfLabeling,
                reframeKey: "worthless",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+am\s+(?:so\s+)?(?:worthless|useless|pointless|meaningless)"#,
                category: .selfLabeling,
                reframeKey: "worthless",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:so\s+)?(?:pathetic|pitiful|lame|weak)"#,
                category: .selfLabeling,
                reframeKey: "pathetic",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+am\s+(?:so\s+)?(?:pathetic|pitiful|lame|weak)"#,
                category: .selfLabeling,
                reframeKey: "pathetic",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:just\s+)?(?:garbage|trash|rubbish|shit|crap)"#,
                category: .selfLabeling,
                reframeKey: "garbage",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+am\s+(?:just\s+)?(?:garbage|trash|rubbish|shit|crap)"#,
                category: .selfLabeling,
                reframeKey: "garbage",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+a\s+piece\s+of\s+(?:shit|crap|garbage|trash)"#,
                category: .selfLabeling,
                reframeKey: "garbage",
                baseConfidence: 0.95
            ),

            // "Worst" statements
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+the\s+worst"#,
                category: .selfLabeling,
                reframeKey: "worst",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+am\s+the\s+worst"#,
                category: .selfLabeling,
                reframeKey: "worst",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:literally\s+)?the\s+worst\s+(?:person|human|one)"#,
                category: .selfLabeling,
                reframeKey: "worst_person",
                baseConfidence: 0.95
            ),

            // Skill/ability related
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:so\s+)?(?:terrible|bad|awful|horrible)\s+at"#,
                category: .selfLabeling,
                reframeKey: "terrible_at",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+am\s+(?:so\s+)?(?:terrible|bad|awful|horrible)\s+at"#,
                category: .selfLabeling,
                reframeKey: "terrible_at",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+suck(?:\s+at)?"#,
                category: .selfLabeling,
                reframeKey: "suck",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:so\s+)?hopeless\s+at"#,
                category: .selfLabeling,
                reframeKey: "hopeless_at",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+have\s+no\s+(?:talent|skills?|ability|abilities)"#,
                category: .selfLabeling,
                reframeKey: "no_talent",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:completely\s+)?talentless"#,
                category: .selfLabeling,
                reframeKey: "talentless",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+not\s+(?:smart|intelligent|clever|bright)\s+enough"#,
                category: .selfLabeling,
                reframeKey: "not_smart_enough",
                baseConfidence: 0.90
            ),

            // Character labels
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:such\s+)?a\s+(?:terrible|horrible|awful|bad)\s+(?:person|human)"#,
                category: .selfLabeling,
                reframeKey: "terrible_person",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+am\s+(?:such\s+)?a\s+(?:terrible|horrible|awful|bad)\s+(?:person|human)"#,
                category: .selfLabeling,
                reframeKey: "terrible_person",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:so\s+)?(?:selfish|lazy|ungrateful|annoying|boring|weird)"#,
                category: .selfLabeling,
                reframeKey: "negative_trait",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+am\s+(?:so\s+)?(?:selfish|lazy|ungrateful|annoying|boring|weird)"#,
                category: .selfLabeling,
                reframeKey: "negative_trait",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:such\s+)?a\s+(?:coward|wimp|pushover|doormat)"#,
                category: .selfLabeling,
                reframeKey: "coward",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:so\s+)?(?:ugly|fat|hideous|disgusting|repulsive|gross)"#,
                category: .selfLabeling,
                reframeKey: "ugly",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+am\s+(?:so\s+)?(?:ugly|fat|hideous|disgusting|repulsive|gross)"#,
                category: .selfLabeling,
                reframeKey: "ugly",
                baseConfidence: 0.95
            ),

            // Social/relationship labels
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:so\s+)?(?:unlovable|unloveable|unlikable|unlikeable)"#,
                category: .selfLabeling,
                reframeKey: "unlovable",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+am\s+(?:so\s+)?(?:unlovable|unloveable|unlikable|unlikeable)"#,
                category: .selfLabeling,
                reframeKey: "unlovable",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:a\s+)?(?:bad|terrible|horrible|awful)\s+(?:friend|parent|partner|spouse|husband|wife|mother|father|mom|dad|son|daughter)"#,
                category: .selfLabeling,
                reframeKey: "bad_role",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:such\s+)?a\s+(?:disappointment|letdown)"#,
                category: .selfLabeling,
                reframeKey: "disappointment",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:so\s+)?(?:broken|damaged|defective|flawed)"#,
                category: .selfLabeling,
                reframeKey: "broken",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+am\s+(?:so\s+)?(?:broken|damaged|defective|flawed)"#,
                category: .selfLabeling,
                reframeKey: "broken",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:there'?s\s+)?something(?:'?s)?\s+wrong\s+with\s+me"#,
                category: .selfLabeling,
                reframeKey: "something_wrong",
                baseConfidence: 0.90
            ),

            // Mental state labels
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:going\s+)?(?:crazy|insane|mental|nuts|mad)"#,
                category: .selfLabeling,
                reframeKey: "crazy",
                baseConfidence: 0.80  // Lower confidence - could be colloquial
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+losing\s+(?:my\s+)?(?:mind|it|sanity)"#,
                category: .selfLabeling,
                reframeKey: "losing_mind",
                baseConfidence: 0.85
            ),

            // ============================================
            // ABSOLUTE NEGATIVES: "I always/never..."
            // All-or-nothing thinking patterns
            // ============================================

            // Always + negative action
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+always\s+(?:mess|screw|fuck)\s*(?:up|things\s+up|everything\s+up)?"#,
                category: .absoluteNegative,
                reframeKey: "always_mess_up",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+always\s+(?:fail|lose|choke|bomb|tank|flop)"#,
                category: .absoluteNegative,
                reframeKey: "always_fail",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+always\s+(?:do\s+this|make\s+mistakes|ruin|blow\s+it|drop\s+the\s+ball)"#,
                category: .absoluteNegative,
                reframeKey: "always_mistakes",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+always\s+(?:say|do)\s+(?:the\s+)?wrong\s+thing"#,
                category: .absoluteNegative,
                reframeKey: "always_wrong",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+always\s+(?:disappoint|let\s+(?:people|everyone)\s+down)"#,
                category: .absoluteNegative,
                reframeKey: "always_disappoint",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+always\s+(?:get\s+it\s+wrong|make\s+(?:things|it)\s+worse)"#,
                category: .absoluteNegative,
                reframeKey: "always_wrong",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+always\s+(?:overthink|overreact|worry\s+too\s+much)"#,
                category: .absoluteNegative,
                reframeKey: "always_overthink",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+always\s+end\s+up\s+(?:alone|failing|disappointed|hurt)"#,
                category: .absoluteNegative,
                reframeKey: "always_end_up",
                baseConfidence: 0.90
            ),

            // Never + positive action
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+never\s+(?:get|do)\s+(?:it|anything|things)\s+right"#,
                category: .absoluteNegative,
                reframeKey: "never_right",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+never\s+(?:learn|improve|change|grow|get\s+better)"#,
                category: .absoluteNegative,
                reframeKey: "never_learn",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+never\s+(?:succeed|win|make\s+it|get\s+ahead)"#,
                category: .absoluteNegative,
                reframeKey: "never_succeed",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+never\s+(?:finish|complete|follow\s+through)"#,
                category: .absoluteNegative,
                reframeKey: "never_finish",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+never\s+(?:fit\s+in|belong|feel\s+(?:welcome|accepted|included))"#,
                category: .absoluteNegative,
                reframeKey: "never_belong",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+never\s+have\s+(?:anything\s+)?good\s+(?:things\s+)?happen"#,
                category: .absoluteNegative,
                reframeKey: "never_good",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+never\s+get\s+(?:what\s+i\s+want|a\s+break|lucky)"#,
                category: .absoluteNegative,
                reframeKey: "never_get",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+never\s+(?:should\s+have|should'?ve)"#,
                category: .absoluteNegative,
                reframeKey: "never_should",
                baseConfidence: 0.85
            ),

            // Can't statements
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+can'?t\s+do\s+anything\s+right"#,
                category: .absoluteNegative,
                reframeKey: "cant_do_right",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+can'?t\s+(?:do|handle|manage|deal\s+with|cope\s+with|take)\s+(?:this|it|anymore)"#,
                category: .absoluteNegative,
                reframeKey: "cant_do_this",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+can'?t\s+(?:seem\s+to\s+)?(?:get\s+)?(?:anything|nothing)\s+right"#,
                category: .absoluteNegative,
                reframeKey: "cant_get_right",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+can'?t\s+(?:ever\s+)?(?:win|catch\s+a\s+break|get\s+ahead)"#,
                category: .absoluteNegative,
                reframeKey: "cant_win",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:just\s+)?can'?t(?:\s+do\s+it)?"#,
                category: .absoluteNegative,
                reframeKey: "just_cant",
                baseConfidence: 0.75  // Lower - very general
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+can'?t\s+(?:even|believe\s+i)"#,
                category: .absoluteNegative,
                reframeKey: "cant_even",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+can'?t\s+(?:keep\s+up|compete|measure\s+up)"#,
                category: .absoluteNegative,
                reframeKey: "cant_keep_up",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+can'?t\s+(?:trust\s+myself|make\s+decisions|think\s+straight)"#,
                category: .absoluteNegative,
                reframeKey: "cant_trust_self",
                baseConfidence: 0.90
            ),

            // "Won't ever" patterns
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:just\s+)?won'?t\s+ever\s+(?:be\s+)?(?:good\s+enough|enough)"#,
                category: .absoluteNegative,
                reframeKey: "wont_be_enough",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?ll?\s+never\s+be\s+(?:good\s+enough|enough|happy|successful|loved)"#,
                category: .absoluteNegative,
                reframeKey: "never_be_enough",
                baseConfidence: 0.95
            ),

            // ============================================
            // SELF-BLAME
            // Taking excessive responsibility
            // ============================================

            // Direct fault attribution
            PatternDefinition(
                pattern: #"it'?s\s+(?:all\s+)?my\s+fault"#,
                category: .selfBlame,
                reframeKey: "my_fault",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"this\s+is\s+(?:all\s+)?(?:because\s+of|on)\s+me"#,
                category: .selfBlame,
                reframeKey: "because_of_me",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:the\s+one\s+)?to\s+blame"#,
                category: .selfBlame,
                reframeKey: "to_blame",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:caused|created)\s+(?:this|all\s+of\s+this|this\s+mess)"#,
                category: .selfBlame,
                reframeKey: "caused_this",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:this|it)\s+(?:is|was)\s+(?:all\s+)?my\s+(?:doing|mistake)"#,
                category: .selfBlame,
                reframeKey: "my_doing",
                baseConfidence: 0.85
            ),

            // Should have statements
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+should\s+have\s+(?:known|done)\s+better"#,
                category: .selfBlame,
                reframeKey: "should_have",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+should(?:'?ve|\s+have)\s+(?:seen\s+(?:it|this)\s+coming|known)"#,
                category: .selfBlame,
                reframeKey: "should_have_known",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+should(?:'?ve|\s+have)\s+(?:stopped|prevented|said\s+something)"#,
                category: .selfBlame,
                reframeKey: "should_have_prevented",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+should(?:'?ve|\s+have)\s+(?:tried\s+harder|done\s+more|been\s+there)"#,
                category: .selfBlame,
                reframeKey: "should_have_tried",
                baseConfidence: 0.85
            ),

            // Ruining/destroying
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+ruined\s+(?:everything|it|this|my\s+(?:life|chance|relationship|marriage|friendship))"#,
                category: .selfBlame,
                reframeKey: "ruined",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:destroyed|wrecked|messed\s+up|screwed\s+up)\s+(?:everything|it|this)"#,
                category: .selfBlame,
                reframeKey: "destroyed",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:blew|threw\s+away)\s+(?:it|my\s+chance|my\s+opportunity)"#,
                category: .selfBlame,
                reframeKey: "blew_it",
                baseConfidence: 0.85
            ),

            // Letting down others
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:let|disappointed)\s+(?:everyone|everybody|them|you|her|him|my\s+(?:family|friends|parents|kids))\s+down"#,
                category: .selfBlame,
                reframeKey: "let_down",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:failed|abandoned)\s+(?:them|everyone|my\s+(?:family|kids|friends))"#,
                category: .selfBlame,
                reframeKey: "failed_them",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])they\s+(?:trusted|believed\s+in|depended\s+on)\s+me\s+and\s+i"#,
                category: .selfBlame,
                reframeKey: "broke_trust",
                baseConfidence: 0.85
            ),

            // Burden statements
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:such\s+)?a\s+burden"#,
                category: .selfBlame,
                reframeKey: "burden",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+am\s+(?:such\s+)?a\s+burden"#,
                category: .selfBlame,
                reframeKey: "burden",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:just\s+)?(?:dragging|weighing|holding)\s+(?:everyone|them|you)\s+(?:down|back)"#,
                category: .selfBlame,
                reframeKey: "dragging_down",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:everyone|they)\s+would\s+be\s+better\s+off\s+without\s+me"#,
                category: .selfBlame,
                reframeKey: "better_off_without",
                baseConfidence: 0.98  // High - concerning
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:just\s+)?(?:in\s+the\s+way|a\s+problem|trouble)"#,
                category: .selfBlame,
                reframeKey: "in_the_way",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:only\s+)?(?:make\s+things|cause)\s+(?:worse|problems|trouble)"#,
                category: .selfBlame,
                reframeKey: "make_worse",
                baseConfidence: 0.85
            ),

            // ============================================
            // CATASTROPHIZING
            // Expecting the worst, magnifying negatives
            // ============================================

            // "Nothing" statements
            PatternDefinition(
                pattern: #"nothing\s+(?:i\s+do\s+)?(?:is|will\s+be)\s+(?:ever\s+)?good\s+enough"#,
                category: .catastrophizing,
                reframeKey: "not_good_enough",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"nothing\s+(?:ever\s+)?(?:works|works\s+out|goes\s+right|goes\s+my\s+way)"#,
                category: .catastrophizing,
                reframeKey: "nothing_works",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"nothing\s+(?:i\s+try|will)\s+(?:work|help|matter|change\s+anything)"#,
                category: .catastrophizing,
                reframeKey: "nothing_helps",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"nothing\s+(?:good\s+)?ever\s+happens\s+(?:to\s+me|for\s+me)"#,
                category: .catastrophizing,
                reframeKey: "nothing_good",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"there'?s\s+nothing\s+(?:i\s+can\s+do|left|to\s+do|that\s+will\s+help)"#,
                category: .catastrophizing,
                reframeKey: "nothing_to_do",
                baseConfidence: 0.85
            ),

            // "Everything" negative statements
            PatternDefinition(
                pattern: #"everything\s+(?:i\s+(?:do|touch|try)\s+)?(?:fails|is\s+wrong|turns\s+to\s+shit|falls\s+apart|goes\s+wrong)"#,
                category: .catastrophizing,
                reframeKey: "everything_fails",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"everything\s+is\s+(?:ruined|falling\s+apart|hopeless|terrible|awful|a\s+mess|a\s+disaster)"#,
                category: .catastrophizing,
                reframeKey: "everything_ruined",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"everything\s+(?:is\s+)?(?:going|gone)\s+(?:wrong|to\s+shit|downhill)"#,
                category: .catastrophizing,
                reframeKey: "everything_wrong",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"everything\s+(?:is\s+)?(?:my\s+fault|because\s+of\s+me)"#,
                category: .catastrophizing,
                reframeKey: "everything_my_fault",
                baseConfidence: 0.90
            ),

            // "I'll never" statements
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?ll\s+never\s+(?:be\s+able\s+to|succeed|get\s+(?:it|this)\s+right|make\s+it|figure\s+(?:it|this)\s+out)"#,
                category: .catastrophizing,
                reframeKey: "never_succeed",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?ll\s+never\s+(?:be\s+)?(?:happy|normal|okay|ok|alright|fine)"#,
                category: .catastrophizing,
                reframeKey: "never_happy",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?ll\s+never\s+(?:find|have|get)\s+(?:love|someone|a\s+(?:job|career|life))"#,
                category: .catastrophizing,
                reframeKey: "never_find",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?ll\s+never\s+(?:recover|get\s+over\s+(?:this|it)|heal|move\s+on)"#,
                category: .catastrophizing,
                reframeKey: "never_recover",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?ll\s+never\s+(?:forgive\s+myself|live\s+this\s+down)"#,
                category: .catastrophizing,
                reframeKey: "never_forgive_self",
                baseConfidence: 0.90
            ),

            // Hopelessness
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:it'?s|this\s+is|things\s+are)\s+hopeless"#,
                category: .catastrophizing,
                reframeKey: "hopeless",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+hopeless"#,
                category: .catastrophizing,
                reframeKey: "hopeless_self",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:there'?s|there\s+is)\s+no\s+(?:hope|point|use|reason)"#,
                category: .catastrophizing,
                reframeKey: "no_hope",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"what'?s\s+(?:the\s+)?(?:point|use)"#,
                category: .catastrophizing,
                reframeKey: "whats_the_point",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])why\s+(?:even\s+)?(?:bother|try)"#,
                category: .catastrophizing,
                reframeKey: "why_bother",
                baseConfidence: 0.85
            ),

            // "It's over" statements
            PatternDefinition(
                pattern: #"(?:it'?s|this\s+is)\s+(?:all\s+)?over"#,
                category: .catastrophizing,
                reframeKey: "its_over",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])my\s+(?:life|career|future|relationship)\s+is\s+(?:over|ruined|done)"#,
                category: .catastrophizing,
                reframeKey: "life_over",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?ve\s+(?:lost|ruined)\s+everything"#,
                category: .catastrophizing,
                reframeKey: "lost_everything",
                baseConfidence: 0.90
            ),

            // "This is the end" / doom statements
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])this\s+is\s+(?:a\s+)?(?:disaster|catastrophe|nightmare)"#,
                category: .catastrophizing,
                reframeKey: "disaster",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:completely\s+)?doomed"#,
                category: .catastrophizing,
                reframeKey: "doomed",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:things|it)\s+(?:will|can)\s+only\s+get\s+worse"#,
                category: .catastrophizing,
                reframeKey: "only_worse",
                baseConfidence: 0.90
            ),

            // ============================================
            // WORTHLESSNESS
            // Feeling undeserving, self-hatred
            // ============================================

            // Self-hatred
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+hate\s+myself"#,
                category: .worthlessness,
                reframeKey: "hate_myself",
                baseConfidence: 0.98
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:really\s+)?(?:despise|loathe|detest)\s+myself"#,
                category: .worthlessness,
                reframeKey: "despise_myself",
                baseConfidence: 0.98
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:can'?t\s+)?(?:stand|bear|look\s+at)\s+myself"#,
                category: .worthlessness,
                reframeKey: "cant_stand_myself",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+disgust\s+myself"#,
                category: .worthlessness,
                reframeKey: "disgust_myself",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:make\s+myself\s+)?sick"#,
                category: .worthlessness,
                reframeKey: "make_sick",
                baseConfidence: 0.85
            ),

            // Not liking/loving self
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+don'?t\s+(?:like|love|respect)\s+myself"#,
                category: .worthlessness,
                reframeKey: "dont_like_myself",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+not\s+proud\s+of\s+(?:myself|me|who\s+i\s+am)"#,
                category: .worthlessness,
                reframeKey: "not_proud",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+am\s+not\s+proud\s+of\s+(?:myself|me|who\s+i\s+am)"#,
                category: .worthlessness,
                reframeKey: "not_proud",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:so\s+)?ashamed\s+of\s+(?:myself|me|who\s+i\s+am)"#,
                category: .worthlessness,
                reframeKey: "ashamed",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:feel\s+)?(?:so\s+)?(?:ashamed|embarrassed|humiliated)"#,
                category: .worthlessness,
                reframeKey: "ashamed_feeling",
                baseConfidence: 0.85
            ),

            // Not deserving
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+don'?t\s+deserve\s+(?:love|happiness|to\s+be\s+happy|good\s+things|anything\s+good|this|them|you)"#,
                category: .worthlessness,
                reframeKey: "dont_deserve",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:got\s+)?what\s+i\s+deserve"#,
                category: .worthlessness,
                reframeKey: "got_what_deserved",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+deserve\s+(?:this|to\s+(?:suffer|be\s+alone|be\s+miserable|be\s+unhappy))"#,
                category: .worthlessness,
                reframeKey: "deserve_suffering",
                baseConfidence: 0.95
            ),

            // Not good enough
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+not\s+(?:good\s+)?enough"#,
                category: .worthlessness,
                reframeKey: "not_good_enough_self",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+am\s+not\s+(?:good\s+)?enough"#,
                category: .worthlessness,
                reframeKey: "not_good_enough_self",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?ll\s+never\s+be\s+(?:good\s+)?enough"#,
                category: .worthlessness,
                reframeKey: "never_enough",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+not\s+worth\s+(?:it|anything|the\s+(?:effort|time|trouble))"#,
                category: .worthlessness,
                reframeKey: "not_worth_it",
                baseConfidence: 0.95
            ),

            // "What's wrong with me" variants
            PatternDefinition(
                pattern: #"what'?s\s+wrong\s+with\s+me"#,
                category: .worthlessness,
                reframeKey: "whats_wrong",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"what\s+is\s+wrong\s+with\s+me"#,
                category: .worthlessness,
                reframeKey: "whats_wrong",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"why\s+am\s+i\s+(?:so|like\s+this|this\s+way|such\s+a)"#,
                category: .worthlessness,
                reframeKey: "why_am_i",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"why\s+(?:do\s+i|can'?t\s+i)\s+(?:always|never|keep)"#,
                category: .worthlessness,
                reframeKey: "why_do_i",
                baseConfidence: 0.80
            ),

            // Nobody cares patterns
            PatternDefinition(
                pattern: #"(?:nobody|no\s*one)\s+(?:even\s+)?(?:cares|gives\s+a\s+(?:shit|damn|crap))"#,
                category: .worthlessness,
                reframeKey: "nobody_cares",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:nobody|no\s*one)\s+(?:would\s+)?(?:notice|miss\s+me|care)\s+if"#,
                category: .worthlessness,
                reframeKey: "no_one_notice",
                baseConfidence: 0.98  // High - concerning
            ),
            PatternDefinition(
                pattern: #"(?:nobody|no\s*one)\s+(?:wants|loves|needs|likes)\s+me"#,
                category: .worthlessness,
                reframeKey: "no_one_wants",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:nobody|no\s*one)\s+(?:would\s+)?(?:care|miss\s+me)"#,
                category: .worthlessness,
                reframeKey: "no_one_care",
                baseConfidence: 0.95
            ),

            // Wishing not to exist
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+wish\s+i\s+(?:wasn'?t|weren'?t)\s+(?:here|alive|born|me|like\s+this)"#,
                category: .worthlessness,
                reframeKey: "wish_wasnt",
                baseConfidence: 0.98
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:wish\s+i\s+could\s+)?(?:just\s+)?disappear"#,
                category: .worthlessness,
                reframeKey: "disappear",
                baseConfidence: 0.98
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:don'?t\s+)?(?:want\s+to|wanna)\s+(?:be\s+here|exist|be\s+alive)"#,
                category: .worthlessness,
                reframeKey: "dont_want_exist",
                baseConfidence: 0.98
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:should(?:n'?t)?|shouldn'?t)\s+(?:have\s+)?(?:been\s+born|exist)"#,
                category: .worthlessness,
                reframeKey: "shouldnt_exist",
                baseConfidence: 0.98
            ),

            // ============================================
            // HOPELESSNESS
            // Future-oriented despair
            // ============================================

            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])things\s+(?:will\s+)?never\s+(?:get|be)\s+better"#,
                category: .hopelessness,
                reframeKey: "never_better",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:it|this)\s+(?:will\s+)?never\s+(?:change|improve|get\s+better)"#,
                category: .hopelessness,
                reframeKey: "never_change",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?ve\s+(?:given|lost)\s+(?:up\s+)?hope"#,
                category: .hopelessness,
                reframeKey: "lost_hope",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:have\s+)?(?:no|lost\s+all)\s+hope"#,
                category: .hopelessness,
                reframeKey: "no_hope",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?ll\s+(?:always\s+)?be\s+(?:like\s+this|this\s+way|stuck|alone|miserable)"#,
                category: .hopelessness,
                reframeKey: "always_like_this",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:my\s+)?(?:life|future)\s+is\s+(?:over|ruined|meaningless|pointless)"#,
                category: .hopelessness,
                reframeKey: "life_over",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:see|have)\s+no\s+(?:future|way\s+out|way\s+forward)"#,
                category: .hopelessness,
                reframeKey: "no_future",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+stuck\s+(?:like\s+this|this\s+way|forever)"#,
                category: .hopelessness,
                reframeKey: "stuck_forever",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:there'?s|there\s+is)\s+no\s+(?:way\s+out|escape|solution|answer|light)"#,
                category: .hopelessness,
                reframeKey: "no_way_out",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:can'?t\s+see|don'?t\s+see)\s+(?:a\s+way\s+out|how\s+(?:this|things)\s+(?:will|can)\s+(?:get|be)\s+better)"#,
                category: .hopelessness,
                reframeKey: "cant_see_way",
                baseConfidence: 0.90
            ),

            // ============================================
            // SOCIAL COMPARISON
            // Unfavorable comparisons to others
            // ============================================

            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:everyone|everybody)\s+(?:else\s+)?is\s+(?:better|smarter|more\s+successful|happier)\s+than\s+me"#,
                category: .socialComparison,
                reframeKey: "everyone_better",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:the\s+)?(?:worst|dumbest|stupidest|ugliest)\s+(?:one|person)"#,
                category: .socialComparison,
                reframeKey: "worst_one",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:everyone|everybody)\s+(?:else\s+)?(?:has|gets)\s+(?:it|life)\s+(?:figured\s+out|together|easier)"#,
                category: .socialComparison,
                reframeKey: "everyone_figured_out",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:can'?t\s+)?(?:compare|compete|measure\s+up|keep\s+up)\s+(?:to|with)\s+(?:them|others|everyone)"#,
                category: .socialComparison,
                reframeKey: "cant_compare",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:so\s+)?(?:far\s+)?behind\s+(?:everyone|everybody|my\s+(?:peers|friends|colleagues))"#,
                category: .socialComparison,
                reframeKey: "far_behind",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:everyone|everybody)\s+(?:else\s+)?(?:is\s+)?(?:doing|living)\s+(?:so\s+much\s+)?better"#,
                category: .socialComparison,
                reframeKey: "everyone_doing_better",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])why\s+(?:can'?t\s+i|am\s+i\s+not)\s+(?:be\s+)?(?:like|as\s+good\s+as)\s+(?:them|everyone|others)"#,
                category: .socialComparison,
                reframeKey: "why_cant_i",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:the\s+)?(?:only\s+one|odd\s+one\s+out|outsider|outcast)"#,
                category: .socialComparison,
                reframeKey: "only_one",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:don'?t|will\s+never)\s+(?:fit\s+in|belong)"#,
                category: .socialComparison,
                reframeKey: "dont_fit_in",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:anyone|anybody)\s+(?:else\s+)?(?:could|would)\s+(?:do|be)\s+(?:this\s+)?better"#,
                category: .socialComparison,
                reframeKey: "anyone_better",
                baseConfidence: 0.85
            ),

            // ============================================
            // MIND READING
            // Assuming what others think
            // ============================================

            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:they|everyone|everybody|people)\s+(?:all\s+)?(?:think|know)\s+i'?m\s+(?:stupid|an?\s+idiot|a\s+loser|worthless|pathetic)"#,
                category: .mindReading,
                reframeKey: "they_think_stupid",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:they|everyone|everybody|people)\s+(?:must\s+)?(?:hate|despise|dislike|can'?t\s+stand)\s+me"#,
                category: .mindReading,
                reframeKey: "they_hate_me",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:they|everyone|everybody|people)\s+(?:are\s+)?(?:laughing|talking)\s+(?:about|at)\s+me"#,
                category: .mindReading,
                reframeKey: "laughing_at_me",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:they|everyone|everybody|people)\s+(?:think|believe)\s+i'?m\s+(?:a\s+(?:fraud|fake|joke)|incompetent|useless)"#,
                category: .mindReading,
                reframeKey: "they_think_fraud",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:know|can\s+tell)\s+(?:they|everyone)\s+(?:doesn'?t\s+)?(?:like|want|respect)\s+me"#,
                category: .mindReading,
                reframeKey: "know_they_dont",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:they|everyone)\s+(?:probably|must)\s+(?:think|feel)\s+(?:i'?m|that\s+i)"#,
                category: .mindReading,
                reframeKey: "they_probably_think",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:they|everyone)\s+(?:secretly\s+)?(?:wish|want)\s+(?:i|me\s+to)\s+(?:wasn'?t|would\s+(?:leave|go\s+away))"#,
                category: .mindReading,
                reframeKey: "they_wish",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:they|everyone)\s+(?:is\s+)?(?:only\s+)?(?:pretending|faking|being\s+nice)"#,
                category: .mindReading,
                reframeKey: "they_pretending",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:can\s+)?(?:see|tell)\s+(?:they|everyone)\s+(?:doesn'?t\s+)?(?:really\s+)?(?:care|like\s+me)"#,
                category: .mindReading,
                reframeKey: "can_tell_they_dont",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:they|everyone)\s+(?:is\s+)?(?:judging|looking\s+down\s+on)\s+me"#,
                category: .mindReading,
                reframeKey: "they_judging",
                baseConfidence: 0.85
            ),

            // ============================================
            // FORTUNE TELLING
            // Predicting negative outcomes
            // ============================================

            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:know|just\s+know)\s+(?:i'?ll|i\s+will|i'?m\s+going\s+to)\s+fail"#,
                category: .fortuneTelling,
                reframeKey: "know_ill_fail",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:this|it)\s+(?:is\s+)?(?:going\s+to|gonna)\s+(?:fail|go\s+wrong|be\s+a\s+disaster|end\s+badly)"#,
                category: .fortuneTelling,
                reframeKey: "going_to_fail",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:going\s+to|gonna)\s+(?:mess|screw|fuck)\s+(?:this\s+)?up"#,
                category: .fortuneTelling,
                reframeKey: "going_to_mess_up",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:going\s+to|gonna)\s+(?:embarrass\s+myself|look\s+stupid|make\s+a\s+fool)"#,
                category: .fortuneTelling,
                reframeKey: "going_to_embarrass",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:they|everyone)\s+(?:is\s+)?(?:going\s+to|gonna)\s+(?:hate|reject|leave)\s+me"#,
                category: .fortuneTelling,
                reframeKey: "going_to_reject",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:already\s+)?know\s+(?:how\s+)?this\s+(?:will|is\s+going\s+to)\s+end"#,
                category: .fortuneTelling,
                reframeKey: "know_how_ends",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:this|it)\s+(?:won'?t|will\s+never)\s+(?:work|work\s+out|succeed|happen)"#,
                category: .fortuneTelling,
                reframeKey: "wont_work",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:there'?s|there\s+is)\s+no\s+(?:way|chance)\s+(?:this\s+will|i\s+can|i'?ll)"#,
                category: .fortuneTelling,
                reframeKey: "no_way",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:definitely|surely|certainly)\s+(?:going\s+to|gonna)\s+(?:fail|lose|mess\s+up)"#,
                category: .fortuneTelling,
                reframeKey: "definitely_fail",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:bad|terrible|awful)\s+things\s+(?:always\s+)?happen\s+to\s+me"#,
                category: .fortuneTelling,
                reframeKey: "bad_things_happen",
                baseConfidence: 0.85
            ),

            // ============================================
            // EMOTIONAL REASONING
            // Feelings as facts
            // ============================================

            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+feel\s+(?:like\s+)?(?:a|such\s+a)\s+(?:failure|loser|fraud|idiot|mess)"#,
                category: .emotionalReasoning,
                reframeKey: "feel_like_failure",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+feel\s+(?:so\s+)?(?:stupid|dumb|worthless|useless|pathetic)"#,
                category: .emotionalReasoning,
                reframeKey: "feel_stupid",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+feel\s+(?:like\s+)?(?:i'?m\s+)?(?:not\s+good\s+enough|inadequate|incompetent)"#,
                category: .emotionalReasoning,
                reframeKey: "feel_inadequate",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+feel\s+(?:like\s+)?(?:a\s+burden|unwanted|unloved|invisible)"#,
                category: .emotionalReasoning,
                reframeKey: "feel_unwanted",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+feel\s+(?:so\s+)?(?:empty|hollow|dead\s+inside|numb)"#,
                category: .emotionalReasoning,
                reframeKey: "feel_empty",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+feel\s+(?:like\s+)?(?:i\s+don'?t\s+matter|nothing|nobody)"#,
                category: .emotionalReasoning,
                reframeKey: "feel_dont_matter",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+feel\s+(?:so\s+)?(?:lost|alone|lonely|isolated|abandoned)"#,
                category: .emotionalReasoning,
                reframeKey: "feel_alone",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+feel\s+(?:like\s+)?(?:i'?m\s+)?(?:falling\s+apart|breaking|drowning|suffocating)"#,
                category: .emotionalReasoning,
                reframeKey: "feel_falling_apart",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+feel\s+(?:so\s+)?(?:trapped|stuck|helpless|powerless)"#,
                category: .emotionalReasoning,
                reframeKey: "feel_trapped",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+feel\s+(?:like\s+)?(?:giving\s+up|i\s+can'?t\s+(?:go\s+on|do\s+this|take\s+it))"#,
                category: .emotionalReasoning,
                reframeKey: "feel_giving_up",
                baseConfidence: 0.95
            ),

            // ============================================
            // SHOULD STATEMENTS
            // Unrealistic self-demands
            // ============================================

            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+should\s+(?:be\s+)?(?:better|smarter|stronger|more\s+(?:successful|productive|confident))"#,
                category: .shouldStatements,
                reframeKey: "should_be_better",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+should(?:'?ve|\s+have)\s+(?:figured\s+(?:this|it)\s+out|known\s+(?:this|better))"#,
                category: .shouldStatements,
                reframeKey: "should_have_figured",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+shouldn'?t\s+(?:be\s+)?(?:feeling|struggling|having\s+(?:such\s+a\s+)?(?:hard|difficult)\s+time)"#,
                category: .shouldStatements,
                reframeKey: "shouldnt_struggle",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+shouldn'?t\s+(?:have\s+)?(?:made\s+(?:this|that)\s+mistake|failed|messed\s+up)"#,
                category: .shouldStatements,
                reframeKey: "shouldnt_mistake",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:should|ought\s+to|have\s+to|need\s+to)\s+be\s+(?:perfect|the\s+best|flawless)"#,
                category: .shouldStatements,
                reframeKey: "should_be_perfect",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+should\s+(?:be\s+)?(?:over\s+(?:this|it)|past\s+this|moved\s+on)\s+by\s+now"#,
                category: .shouldStatements,
                reframeKey: "should_be_over",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:shouldn'?t|should\s+not)\s+(?:need|ask\s+for|require)\s+help"#,
                category: .shouldStatements,
                reframeKey: "shouldnt_need_help",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:shouldn'?t|should\s+not)\s+(?:feel|be\s+feeling)\s+this\s+way"#,
                category: .shouldStatements,
                reframeKey: "shouldnt_feel",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:have\s+to|must|need\s+to)\s+(?:be\s+)?(?:strong|tough|fine|okay)"#,
                category: .shouldStatements,
                reframeKey: "have_to_be_strong",
                baseConfidence: 0.80
            ),

            // ============================================
            // DISCOUNTING POSITIVES
            // Dismissing achievements/positives
            // ============================================

            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:it|that)\s+(?:doesn'?t|does\s+not)\s+(?:count|matter|mean\s+anything)"#,
                category: .discounting,
                reframeKey: "doesnt_count",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:anyone|anybody)\s+(?:could|would)\s+(?:have\s+)?(?:done|do)\s+(?:that|it|the\s+same)"#,
                category: .discounting,
                reframeKey: "anyone_could",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:it|that)\s+(?:was\s+)?(?:just|only)\s+(?:luck|a\s+fluke|coincidence)"#,
                category: .discounting,
                reframeKey: "just_luck",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:it|that|i)\s+(?:wasn'?t|was\s+not)\s+(?:that|very)\s+(?:good|great|impressive|hard)"#,
                category: .discounting,
                reframeKey: "wasnt_that_good",
                baseConfidence: 0.75
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:they|everyone)\s+(?:is\s+)?(?:just\s+)?(?:being\s+nice|saying\s+that|trying\s+to\s+(?:make\s+me\s+feel\s+better|be\s+polite))"#,
                category: .discounting,
                reframeKey: "just_being_nice",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:don'?t|didn'?t)\s+(?:really\s+)?deserve\s+(?:that|this|it|the\s+credit)"#,
                category: .discounting,
                reframeKey: "didnt_deserve",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:it|that)\s+(?:was\s+)?(?:no\s+big\s+deal|nothing\s+special)"#,
                category: .discounting,
                reframeKey: "no_big_deal",
                baseConfidence: 0.75
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:only|just)\s+(?:got\s+lucky|succeeded|did\s+well)\s+because"#,
                category: .discounting,
                reframeKey: "only_because",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:it|that|this)\s+(?:still\s+)?(?:doesn'?t|won'?t)\s+(?:make\s+up\s+for|change)\s+(?:anything|the\s+fact)"#,
                category: .discounting,
                reframeKey: "doesnt_make_up",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:but\s+)?i\s+(?:still\s+)?(?:failed|messed\s+up|made\s+mistakes)"#,
                category: .discounting,
                reframeKey: "but_still_failed",
                baseConfidence: 0.75
            ),

            // ============================================
            // IMPOSTOR SYNDROME
            // Feeling like a fraud
            // ============================================

            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:such\s+)?(?:a|an)\s+(?:fraud|fake|phony|impostor|imposter)"#,
                category: .impostor,
                reframeKey: "fraud",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+am\s+(?:such\s+)?(?:a|an)\s+(?:fraud|fake|phony|impostor|imposter)"#,
                category: .impostor,
                reframeKey: "fraud",
                baseConfidence: 0.95
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:feel\s+like\s+)?(?:a|an)\s+(?:fraud|fake|phony|impostor|imposter)"#,
                category: .impostor,
                reframeKey: "feel_fraud",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+don'?t\s+(?:belong|deserve\s+to\s+be)\s+here"#,
                category: .impostor,
                reframeKey: "dont_belong",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:they|everyone)\s+(?:will\s+)?(?:find\s+out|realize|discover)\s+(?:i'?m|that\s+i'?m)\s+(?:a\s+fraud|not\s+(?:qualified|good\s+enough|smart\s+enough))"#,
                category: .impostor,
                reframeKey: "find_out",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:just\s+)?(?:faking|pretending|fooling\s+(?:everyone|them))"#,
                category: .impostor,
                reframeKey: "faking_it",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:don'?t|didn'?t)\s+(?:really\s+)?(?:earn|deserve)\s+(?:this|it|my\s+(?:success|position|job))"#,
                category: .impostor,
                reframeKey: "didnt_earn",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:not\s+)?(?:qualified|smart|good)\s+enough\s+(?:to\s+be\s+here|for\s+this)"#,
                category: .impostor,
                reframeKey: "not_qualified",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:only\s+)?(?:got\s+here|succeeded)\s+(?:by\s+(?:accident|luck|mistake)|because\s+(?:of\s+luck|they\s+(?:felt\s+sorry|made\s+a\s+mistake)))"#,
                category: .impostor,
                reframeKey: "only_luck",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:soon\s+)?(?:they|everyone)\s+will\s+(?:see|know)\s+(?:the\s+real\s+me|what\s+i\s+really\s+am|i\s+don'?t\s+belong)"#,
                category: .impostor,
                reframeKey: "see_real_me",
                baseConfidence: 0.90
            ),

            // ============================================
            // HELPLESSNESS
            // Feeling unable to change or act
            // ============================================

            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+can'?t\s+(?:change|do\s+anything\s+about\s+(?:it|this))"#,
                category: .helplessness,
                reframeKey: "cant_change",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])there'?s\s+nothing\s+i\s+can\s+do"#,
                category: .helplessness,
                reframeKey: "nothing_can_do",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:completely\s+)?(?:helpless|powerless)"#,
                category: .helplessness,
                reframeKey: "helpless",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:have\s+)?no\s+(?:control|power|choice|options)"#,
                category: .helplessness,
                reframeKey: "no_control",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:it'?s|this\s+is)\s+(?:out\s+of|beyond)\s+my\s+(?:control|hands)"#,
                category: .helplessness,
                reframeKey: "out_of_control",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:can'?t\s+)?(?:fix|solve|change)\s+(?:this|it|anything)"#,
                category: .helplessness,
                reframeKey: "cant_fix",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:too\s+)?(?:weak|tired|exhausted)\s+to"#,
                category: .helplessness,
                reframeKey: "too_weak",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:what|who)\s+(?:can\s+i|am\s+i\s+supposed\s+to)\s+do"#,
                category: .helplessness,
                reframeKey: "what_can_i_do",
                baseConfidence: 0.75
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:don'?t\s+know|have\s+no\s+idea)\s+(?:what\s+to\s+do|how\s+to\s+(?:fix|handle|deal\s+with)\s+(?:this|it))"#,
                category: .helplessness,
                reframeKey: "dont_know_what",
                baseConfidence: 0.75
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:just\s+)?(?:giving|going\s+to\s+give)\s+up"#,
                category: .helplessness,
                reframeKey: "giving_up",
                baseConfidence: 0.90
            ),

            // ============================================
            // SELF-DOUBT
            // Questioning abilities and decisions
            // ============================================

            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+don'?t\s+(?:know|think)\s+(?:if\s+)?i\s+can"#,
                category: .selfDoubt,
                reframeKey: "dont_know_if_can",
                baseConfidence: 0.75
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+not\s+(?:sure|confident)\s+(?:i\s+can|about|if)"#,
                category: .selfDoubt,
                reframeKey: "not_sure_can",
                baseConfidence: 0.70
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:probably|might)\s+(?:won'?t|can'?t)\s+(?:be\s+able\s+to|do\s+it|make\s+it)"#,
                category: .selfDoubt,
                reframeKey: "probably_cant",
                baseConfidence: 0.75
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:maybe|perhaps)\s+i'?m\s+not\s+(?:cut\s+out|meant|made)\s+for\s+(?:this|it)"#,
                category: .selfDoubt,
                reframeKey: "not_cut_out",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:keep\s+)?(?:second|doubt)-?\s*guess(?:ing)?\s+(?:myself|everything)"#,
                category: .selfDoubt,
                reframeKey: "second_guessing",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+don'?t\s+(?:trust|believe\s+in)\s+myself"#,
                category: .selfDoubt,
                reframeKey: "dont_trust_self",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:what\s+if\s+)?i'?m\s+(?:wrong|making\s+a\s+mistake)"#,
                category: .selfDoubt,
                reframeKey: "what_if_wrong",
                baseConfidence: 0.70
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:probably\s+)?(?:overthinking|overcomplicating)\s+(?:this|it|everything)"#,
                category: .selfDoubt,
                reframeKey: "overthinking",
                baseConfidence: 0.70
            ),

            // ============================================
            // REGRET
            // Ruminating on past decisions
            // ============================================

            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:wish|wished)\s+i\s+(?:had|hadn'?t|could\s+have)"#,
                category: .regret,
                reframeKey: "wish_i_had",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])if\s+only\s+i\s+(?:had|hadn'?t|could\s+have|would\s+have)"#,
                category: .regret,
                reframeKey: "if_only",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:should(?:'?ve|\s+have)\s+)?(?:never|not)\s+(?:done|said|started|agreed)"#,
                category: .regret,
                reframeKey: "should_never",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:why\s+)?(?:did\s+i|didn'?t\s+i)\s+(?:just|even)"#,
                category: .regret,
                reframeKey: "why_did_i",
                baseConfidence: 0.75
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:can'?t\s+)?(?:believe|stop\s+thinking\s+about)\s+(?:what\s+i\s+(?:did|said)|how\s+i)"#,
                category: .regret,
                reframeKey: "cant_believe_what",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:really\s+)?(?:regret|made\s+a\s+(?:huge|big|terrible)\s+mistake)"#,
                category: .regret,
                reframeKey: "regret",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:wasted|threw\s+away)\s+(?:my\s+(?:life|time|chance|opportunity)|so\s+much\s+time)"#,
                category: .regret,
                reframeKey: "wasted",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?ll\s+(?:never\s+)?(?:forgive\s+myself|get\s+(?:over|past)\s+(?:this|what\s+i))"#,
                category: .regret,
                reframeKey: "never_forgive",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:that|this)\s+was\s+(?:the\s+)?(?:biggest|worst)\s+mistake\s+(?:of\s+my\s+life|i'?ve\s+(?:ever\s+)?made)"#,
                category: .regret,
                reframeKey: "biggest_mistake",
                baseConfidence: 0.85
            ),

            // ============================================
            // ANXIETY
            // Worry and fear about future
            // ============================================

            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:so\s+)?(?:worried|anxious|scared|terrified|afraid)"#,
                category: .anxiety,
                reframeKey: "worried",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:can'?t\s+)?stop\s+(?:worrying|thinking)\s+about"#,
                category: .anxiety,
                reframeKey: "cant_stop_worrying",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])what\s+if\s+(?:i\s+(?:fail|mess\s+up|can'?t)|something\s+(?:bad|terrible|awful)\s+happens)"#,
                category: .anxiety,
                reframeKey: "what_if",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:keep\s+)?(?:thinking|imagining)\s+(?:the\s+)?(?:worst|bad\s+things)"#,
                category: .anxiety,
                reframeKey: "thinking_worst",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:going\s+to|gonna)\s+(?:panic|freak\s+out|lose\s+it)"#,
                category: .anxiety,
                reframeKey: "going_to_panic",
                baseConfidence: 0.85
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:can'?t\s+)?(?:handle|deal\s+with|face)\s+(?:this|it)"#,
                category: .anxiety,
                reframeKey: "cant_handle",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])(?:this|it)\s+is\s+(?:too\s+much|overwhelming)"#,
                category: .anxiety,
                reframeKey: "too_much",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i'?m\s+(?:so\s+)?(?:stressed|overwhelmed|freaking\s+out)"#,
                category: .anxiety,
                reframeKey: "stressed",
                baseConfidence: 0.80
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:feel\s+like\s+)?i'?m\s+(?:going\s+to\s+)?(?:have\s+a\s+)?(?:panic\s+attack|breakdown|meltdown)"#,
                category: .anxiety,
                reframeKey: "panic_attack",
                baseConfidence: 0.90
            ),
            PatternDefinition(
                pattern: #"(?:^|[\s\.\!\?])i\s+(?:can'?t\s+)?(?:breathe|calm\s+down|relax|think\s+straight)"#,
                category: .anxiety,
                reframeKey: "cant_breathe",
                baseConfidence: 0.85
            ),
        ].compactMap { $0 }
    }

    // MARK: - Pattern Matching

    struct PatternMatch {
        let matchedText: String
        let category: PatternCategory
        let confidence: Double
        let pattern: String
        let reframeKey: String
        let range: Range<String.Index>
    }

    func findMatches(in text: String) -> [PatternMatch] {
        let normalizedText = normalizeText(text)
        var matches: [PatternMatch] = []

        for pattern in patterns {
            let nsRange = NSRange(normalizedText.startIndex..<normalizedText.endIndex, in: normalizedText)
            if let match = pattern.regex.firstMatch(in: normalizedText, options: [], range: nsRange) {
                if let range = Range(match.range, in: normalizedText) {
                    let matchedText = String(normalizedText[range])
                    matches.append(PatternMatch(
                        matchedText: matchedText.trimmingCharacters(in: .whitespaces),
                        category: pattern.category,
                        confidence: pattern.baseConfidence,
                        pattern: pattern.regex.pattern,
                        reframeKey: pattern.reframeKey,
                        range: range
                    ))
                }
            }
        }

        // Sort by confidence (highest first)
        return matches.sorted { $0.confidence > $1.confidence }
    }

    private func normalizeText(_ text: String) -> String {
        // Normalize contractions and whitespace
        var normalized = text.lowercased()
        // Normalize curly apostrophes to straight
        normalized = normalized.replacingOccurrences(of: "\u{2019}", with: "'")  // right single quote
        normalized = normalized.replacingOccurrences(of: "\u{2018}", with: "'")  // left single quote
        // Normalize curly quotes to straight
        normalized = normalized.replacingOccurrences(of: "\u{201C}", with: "\"") // left double quote
        normalized = normalized.replacingOccurrences(of: "\u{201D}", with: "\"") // right double quote
        // Normalize ellipsis
        normalized = normalized.replacingOccurrences(of: "\u{2026}", with: "...")
        // Normalize multiple spaces to single space
        while normalized.contains("  ") {
            normalized = normalized.replacingOccurrences(of: "  ", with: " ")
        }
        return normalized
    }
}