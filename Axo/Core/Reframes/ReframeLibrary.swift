import Foundation

/// Hand-crafted reframe suggestions for detected self-critical patterns.
/// Each reframe is designed to be:
/// - Short and easy to read
/// - Gentle and non-preachy
/// - Validating of the underlying emotion
/// - Reusable across similar phrases
class ReframeLibrary {
    static let shared = ReframeLibrary()

    private let reframes: [String: [String]]
    private let categoryFallbacks: [PatternCategory: [String]]

    private init() {
        // Specific reframes keyed by pattern's reframeKey
        reframes = [
            // ============================================
            // SELF-LABELING
            // ============================================

            "stupid": [
                "I made a mistake. That doesn't define my intelligence.",
                "I'm still learning, and that's okay.",
                "One moment doesn't measure my worth.",
            ],

            "idiot": [
                "I did something I regret, but I'm not defined by it.",
                "I can be frustrated without being cruel to myself.",
                "Making mistakes is part of being human.",
            ],

            "failure": [
                "This didn't work out, but I'm not a failure as a person.",
                "Setbacks are part of any journey.",
                "I can learn from this and try again.",
            ],

            "loser": [
                "I'm struggling right now, but that's not who I am.",
                "Difficult times don't define my worth.",
                "I'm doing my best with what I have.",
            ],

            "worthless": [
                "I matter, even when I don't feel like it.",
                "My value isn't based on what I achieve.",
                "I'm going through a hard time, but I have worth.",
            ],

            "worst": [
                "I'm being really hard on myself right now.",
                "This moment doesn't represent who I am.",
                "I can acknowledge mistakes without extremes.",
            ],

            "terrible_at": [
                "I'm still developing this skill.",
                "Struggling with something doesn't mean I'm bad at it forever.",
                "Growth takes time and patience.",
            ],

            "suck": [
                "I'm frustrated, but that's not the full picture.",
                "I can acknowledge difficulty without putting myself down.",
                "This is hard, and that's okay to admit.",
            ],

            // ============================================
            // ABSOLUTE NEGATIVES
            // ============================================

            "always_mess_up": [
                "Sometimes things don't go as planned. That's not 'always.'",
                "I can think of times I've succeeded too.",
                "This happened now, but it won't always happen.",
            ],

            "always_fail": [
                "I've faced setbacks, but I've also had wins.",
                "Failure isn't permanent—it's feedback.",
                "This time was hard. Next time might be different.",
            ],

            "always_mistakes": [
                "Everyone makes mistakes. I'm not the exception.",
                "Mistakes help me learn what works and what doesn't.",
                "I can focus on what I'll do differently next time.",
            ],

            "never_right": [
                "I've gotten things right before. This time was different.",
                "I'm learning, and that's a process.",
                "One situation doesn't define my abilities.",
            ],

            "never_learn": [
                "Learning isn't always visible, but it's happening.",
                "Change takes time. I'm making progress.",
                "I've grown in ways I might not notice.",
            ],

            "cant_do_right": [
                "I'm being hard on myself. I've done things well before.",
                "This is frustrating, but it's not the whole story.",
                "I can take a breath and try again.",
            ],

            "cant_do_this": [
                "This feels overwhelming right now.",
                "I can take it one step at a time.",
                "Asking for help is also an option.",
            ],

            // ============================================
            // SELF-BLAME
            // ============================================

            "my_fault": [
                "I may have played a part, but rarely is anything all one person's fault.",
                "I can take responsibility without taking all the blame.",
                "Many factors contributed to this situation.",
            ],

            "should_have": [
                "I did what made sense with what I knew then.",
                "Hindsight is clearer than the present moment ever is.",
                "I can't change the past, but I can learn from it.",
            ],

            "because_of_me": [
                "I'm being hard on myself. There were other factors too.",
                "I can take responsibility without carrying everything.",
                "Blaming myself completely isn't accurate or fair.",
            ],

            "ruined": [
                "Things went wrong, but 'ruined' might be too harsh.",
                "Setbacks can often be repaired or improved.",
                "I can focus on what's still possible.",
            ],

            "let_down": [
                "I feel bad about this, but I'm only human.",
                "People understand that things don't always work out.",
                "I can make amends without tearing myself down.",
            ],

            "burden": [
                "Needing support doesn't make me a burden.",
                "The people who care about me want to help.",
                "I would help others—I deserve that same grace.",
            ],

            // ============================================
            // CATASTROPHIZING
            // ============================================

            "not_good_enough": [
                "'Good enough' is a moving target. I'm doing what I can.",
                "Perfection isn't the standard—effort is.",
                "I can only do my best in this moment.",
            ],

            "everything_fails": [
                "Some things haven't worked, but not everything.",
                "I'm feeling overwhelmed, but this isn't the full picture.",
                "I can focus on one thing at a time.",
            ],

            "never_succeed": [
                "The future isn't written yet.",
                "Past struggles don't guarantee future outcomes.",
                "I can take small steps forward.",
            ],

            "hopeless": [
                "It feels hopeless right now, but feelings aren't facts.",
                "Hard times don't last forever.",
                "I can reach out for support.",
            ],

            "nothing_works": [
                "Some things haven't worked yet. That's different from nothing.",
                "I'm frustrated, and that's understandable.",
                "I can try a different approach.",
            ],

            // ============================================
            // WORTHLESSNESS
            // ============================================

            "hate_myself": [
                "I'm really struggling right now. That's hard.",
                "These feelings are intense, but they will pass.",
                "I deserve compassion, especially from myself.",
            ],

            "dont_like_myself": [
                "I'm having a hard time with myself right now.",
                "Self-criticism can be loud, but it's not the truth.",
                "I can work on accepting myself, one day at a time.",
            ],

            "not_proud": [
                "I can acknowledge this without shame.",
                "Not every moment is my best—that's human.",
                "I can work toward feeling better about my choices.",
            ],

            "dont_deserve": [
                "I deserve good things, even when I don't feel like it.",
                "My worth isn't based on earning everything.",
                "I can accept good things without conditions.",
            ],

            "whats_wrong": [
                "Nothing is 'wrong' with me—I'm just struggling.",
                "Having a hard time doesn't mean something is broken.",
                "I'm dealing with difficult feelings, not a flaw.",
            ],

            "why_am_i": [
                "I'm being curious, but maybe too harsh.",
                "I'm human, with all the messiness that includes.",
                "I can explore my feelings without judging myself.",
            ],

            "not_good_enough_self": [
                "I am enough, even when I don't feel like it.",
                "'Enough' isn't something I have to earn.",
                "I can be imperfect and still be worthy.",
            ],

            "nobody_cares": [
                "It might feel that way, but it's not true.",
                "Sometimes people care in ways I don't see.",
                "I matter to people, even in quiet ways.",
            ],

            "wish_wasnt": [
                "These feelings are really heavy right now.",
                "I'm struggling, and that's okay to acknowledge.",
                "I can reach out to someone who cares.",
            ],

            "no_one_care": [
                "People would care. I matter more than I realize.",
                "When things feel dark, it's hard to see clearly.",
                "I can reach out—someone wants to hear from me.",
            ],

            // Additional self-labeling
            "no_brain": [
                "I'm frustrated with myself, but that's not a fact.",
                "Intelligence isn't one thing—I have many strengths.",
                "Being hard on myself won't help me learn.",
            ],

            "brain_broken": [
                "My brain is doing its best with a lot going on.",
                "Struggling doesn't mean something is broken.",
                "I can be patient with myself.",
            ],

            "screwup": [
                "I made a mistake, but I'm not defined by it.",
                "Everyone has moments they're not proud of.",
                "I can do better next time.",
            ],

            "messup": [
                "Things got messy, but that's part of life.",
                "I can clean this up and move forward.",
                "One mess doesn't make me a mess.",
            ],

            "fuckup": [
                "I'm really frustrated with myself right now.",
                "I can acknowledge the mistake without the harsh label.",
                "I deserve my own compassion.",
            ],

            "pathetic": [
                "I'm struggling, but that doesn't make me pathetic.",
                "Being vulnerable is human, not weak.",
                "I can be gentle with myself.",
            ],

            "garbage": [
                "I'm hurting, but this label isn't true.",
                "I have value, even in my hardest moments.",
                "I wouldn't say this to someone I care about.",
            ],

            "worst_person": [
                "I'm being extremely hard on myself right now.",
                "One moment doesn't define my entire character.",
                "I can take responsibility without this label.",
            ],

            "hopeless_at": [
                "I'm struggling with this, but that can change.",
                "Skills develop with practice and time.",
                "I can ask for help or try a different approach.",
            ],

            "no_talent": [
                "Talents come in many forms—maybe I'm overlooking mine.",
                "Skills are built, not just born.",
                "I can develop abilities with practice.",
            ],

            "talentless": [
                "Everyone has unique strengths, including me.",
                "I'm being harsh—I do have abilities.",
                "Comparing myself unfairly doesn't help.",
            ],

            "not_smart_enough": [
                "Smart enough for what? I don't need to meet impossible standards.",
                "I can learn and grow.",
                "Intelligence comes in many forms.",
            ],

            "terrible_person": [
                "I did something I regret, but it doesn't define me.",
                "Good people make mistakes too.",
                "I can work to do better.",
            ],

            "negative_trait": [
                "I'm noticing something I want to change.",
                "Traits aren't fixed—I can grow.",
                "Being aware is the first step.",
            ],

            "coward": [
                "Fear is human. It doesn't make me a coward.",
                "I can be scared and still take action.",
                "Courage isn't the absence of fear.",
            ],

            "ugly": [
                "I'm being unkind to myself right now.",
                "My worth isn't based on appearance.",
                "I can treat myself with more gentleness.",
            ],

            "unlovable": [
                "I'm worthy of love, even when I can't feel it.",
                "This feeling is temporary, not truth.",
                "People have loved me, and people will again.",
            ],

            "bad_role": [
                "I'm trying, even if it doesn't feel like enough.",
                "No one is perfect in their roles.",
                "I can acknowledge struggles without harsh labels.",
            ],

            "disappointment": [
                "I feel like I let someone down, but I'm still learning.",
                "One moment doesn't erase everything else.",
                "I can work to repair what I'm worried about.",
            ],

            "broken": [
                "I'm struggling, but I'm not broken.",
                "Healing is possible. Change is possible.",
                "I'm whole, even with my challenges.",
            ],

            "something_wrong": [
                "There's nothing fundamentally wrong with me.",
                "I'm human, with all that entails.",
                "I can work on things without believing I'm defective.",
            ],

            "crazy": [
                "I'm feeling overwhelmed, not 'crazy.'",
                "Strong emotions don't mean something is wrong with me.",
                "I can acknowledge my feelings without judgment.",
            ],

            "losing_mind": [
                "I'm under a lot of stress right now.",
                "This feeling will pass.",
                "I can take one small step to ground myself.",
            ],

            // Additional absolute negatives
            "always_disappoint": [
                "I've had successes too, even if they're hard to see now.",
                "People understand that we all have ups and downs.",
                "This pattern isn't permanent.",
            ],

            "always_wrong": [
                "I've been right before. This time was different.",
                "Getting it wrong sometimes is part of learning.",
                "I can focus on what I'll try next.",
            ],

            "always_overthink": [
                "Thinking things through can be a strength.",
                "I can learn to find balance.",
                "Being thoughtful isn't always a flaw.",
            ],

            "always_end_up": [
                "The past doesn't guarantee the future.",
                "I can make different choices.",
                "This pattern can change with time and effort.",
            ],

            "never_belong": [
                "Belonging takes time. I might just need to find my people.",
                "Feeling different doesn't mean I don't belong anywhere.",
                "I can belong and still feel like an outsider sometimes.",
            ],

            "never_good": [
                "Good things have happened. It's hard to see them now.",
                "I can look for small positives.",
                "The future holds possibilities.",
            ],

            "never_get": [
                "Things haven't gone my way lately, but that can change.",
                "I can keep working toward what I want.",
                "Timing isn't everything—persistence matters too.",
            ],

            "never_should": [
                "Hindsight is always clearer.",
                "I did what made sense at the time.",
                "I can learn without beating myself up.",
            ],

            "cant_get_right": [
                "I'm struggling, but that won't last forever.",
                "I can ask for help or try differently.",
                "Progress isn't always linear.",
            ],

            "cant_win": [
                "It feels that way now, but wins are possible.",
                "I can redefine what 'winning' means.",
                "Small victories count too.",
            ],

            "just_cant": [
                "I'm feeling defeated right now.",
                "I can take a break and come back to this.",
                "It's okay to struggle.",
            ],

            "cant_even": [
                "I'm really frustrated or overwhelmed.",
                "This feeling is valid, but temporary.",
                "I can take one small step.",
            ],

            "cant_keep_up": [
                "Life isn't a race.",
                "I can go at my own pace.",
                "Comparing my timeline to others isn't fair to me.",
            ],

            "cant_trust_self": [
                "Self-trust can be rebuilt.",
                "I can start with small decisions.",
                "Mistakes don't mean I can't trust myself.",
            ],

            "wont_be_enough": [
                "I am enough, right now, as I am.",
                "'Enough' isn't something to earn.",
                "I can let go of impossible standards.",
            ],

            "never_be_enough": [
                "I don't have to be 'enough' for everyone.",
                "I'm worthy as I am.",
                "The right people will see my value.",
            ],

            // Additional self-blame
            "to_blame": [
                "I may have contributed, but rarely is one person fully to blame.",
                "I can take responsibility without carrying everything.",
                "Blame doesn't help—learning does.",
            ],

            "caused_this": [
                "I played a part, but so did other factors.",
                "I can acknowledge my role without owning everything.",
                "What matters now is what I do next.",
            ],

            "my_doing": [
                "I'm involved, but context matters too.",
                "I can take accountability without self-punishment.",
                "I'm doing my best to understand this.",
            ],

            "should_have_known": [
                "I couldn't have known what I know now.",
                "Hindsight isn't fair to my past self.",
                "I made the best choice I could then.",
            ],

            "should_have_prevented": [
                "I can't control everything.",
                "Preventing things isn't always possible.",
                "I'm being too hard on myself.",
            ],

            "should_have_tried": [
                "I did what I could with my energy and resources.",
                "I can't be everywhere and do everything.",
                "I can try differently going forward.",
            ],

            "destroyed": [
                "Things are hard, but 'destroyed' might be too strong.",
                "Damage can often be repaired.",
                "I can focus on rebuilding.",
            ],

            "blew_it": [
                "This didn't go well, but it's not the end.",
                "Opportunities can come again.",
                "I can learn from this.",
            ],

            "failed_them": [
                "I feel like I let them down, but I'm human.",
                "Relationships can handle imperfection.",
                "I can work to make things better.",
            ],

            "broke_trust": [
                "Trust can be rebuilt with time and effort.",
                "I can take responsibility and work on repair.",
                "One mistake doesn't define the relationship.",
            ],

            "dragging_down": [
                "People choose to be around me.",
                "Struggling doesn't mean I'm a burden.",
                "I can ask what support looks like for both of us.",
            ],

            "better_off_without": [
                "This thought isn't true, even though it feels real.",
                "People's lives are better with me in them.",
                "I matter to people more than I realize.",
            ],

            "in_the_way": [
                "I have a right to take up space.",
                "I'm part of this, not an obstacle.",
                "I belong here too.",
            ],

            "make_worse": [
                "I'm trying to help, even if it's imperfect.",
                "Intentions matter.",
                "I can ask how to be helpful.",
            ],

            // Additional catastrophizing
            "nothing_helps": [
                "Some things haven't worked yet—that's different.",
                "I might need a different approach.",
                "Help can come in unexpected forms.",
            ],

            "nothing_good": [
                "Good things are harder to notice when I'm struggling.",
                "I can look for small positives.",
                "This feeling will shift.",
            ],

            "nothing_to_do": [
                "There might be small steps I can take.",
                "Even waiting is doing something.",
                "I can focus on what's in my control.",
            ],

            "everything_ruined": [
                "Things are really hard right now.",
                "Not everything is ruined—some things remain.",
                "I can start rebuilding, one piece at a time.",
            ],

            "everything_wrong": [
                "Many things feel wrong, but not literally everything.",
                "I can focus on one thing at a time.",
                "This moment isn't forever.",
            ],

            "everything_my_fault": [
                "I'm taking on too much responsibility.",
                "Many factors contribute to any situation.",
                "I can only control my own actions.",
            ],

            "never_happy": [
                "Happiness comes and goes. It will come again.",
                "I've felt happy before—I can again.",
                "I can work toward moments of peace.",
            ],

            "never_find": [
                "The future is unwritten.",
                "These things take time.",
                "I can stay open to possibilities.",
            ],

            "never_recover": [
                "Healing takes time, but it's possible.",
                "Recovery isn't linear.",
                "I can take it one day at a time.",
            ],

            "never_forgive_self": [
                "Self-forgiveness is a process.",
                "I can work toward it, slowly.",
                "I deserve my own compassion.",
            ],

            "hopeless_self": [
                "I'm feeling hopeless, but I'm not hopeless.",
                "This feeling is temporary.",
                "I can reach out for support.",
            ],

            "no_hope": [
                "Hope is hard to feel right now, but it can return.",
                "Feelings aren't facts.",
                "I can take things one moment at a time.",
            ],

            "whats_the_point": [
                "It's hard to see purpose when struggling.",
                "The point can become clearer with time.",
                "I can focus on just getting through today.",
            ],

            "why_bother": [
                "Trying feels pointless right now, and that's hard.",
                "Small efforts can lead to change.",
                "I can take the tiniest step forward.",
            ],

            "its_over": [
                "This chapter might be ending, but not the whole story.",
                "Endings can lead to new beginnings.",
                "I can take time to process this.",
            ],

            "life_over": [
                "This feels devastating, but life continues.",
                "I've survived hard things before.",
                "I can rebuild, one step at a time.",
            ],

            "lost_everything": [
                "I've lost a lot, but not literally everything.",
                "What remains can be a foundation.",
                "I can start rebuilding.",
            ],

            "disaster": [
                "This is really hard.",
                "Even disasters are survivable.",
                "I can focus on what I can control.",
            ],

            "doomed": [
                "It feels hopeless, but feelings aren't predictions.",
                "The future isn't set.",
                "I can take small actions.",
            ],

            "only_worse": [
                "It feels that way now.",
                "Things have gotten better before.",
                "I can look for small improvements.",
            ],

            // Additional worthlessness
            "despise_myself": [
                "I'm really struggling with self-acceptance right now.",
                "These intense feelings will pass.",
                "I can work toward treating myself better.",
            ],

            "cant_stand_myself": [
                "I'm having a very hard time right now.",
                "I can practice small acts of self-care.",
                "This intensity won't last forever.",
            ],

            "disgust_myself": [
                "These feelings are overwhelming but temporary.",
                "I'm human, with human imperfections.",
                "I can work on self-compassion.",
            ],

            "make_sick": [
                "I'm really struggling with myself right now.",
                "I can be gentle, even when it's hard.",
                "These feelings will ease.",
            ],

            "ashamed": [
                "Shame is heavy, but it doesn't define me.",
                "I can separate what I did from who I am.",
                "I can work toward self-acceptance.",
            ],

            "ashamed_feeling": [
                "Shame is a painful but temporary feeling.",
                "I can acknowledge it without letting it consume me.",
                "I can be gentle with myself.",
            ],

            "got_what_deserved": [
                "No one deserves to suffer.",
                "Mistakes don't mean I deserve punishment.",
                "I can learn without believing I deserved pain.",
            ],

            "deserve_suffering": [
                "I don't deserve to suffer, no matter what.",
                "Everyone deserves compassion, including me.",
                "Pain isn't a fair punishment.",
            ],

            "never_enough": [
                "I am enough, exactly as I am.",
                "I don't have to prove my worth.",
                "I can let go of impossible standards.",
            ],

            "not_worth_it": [
                "I am worth the effort.",
                "My life has value and meaning.",
                "I deserve care and support.",
            ],

            "why_do_i": [
                "I'm being curious about myself, which is good.",
                "Patterns can be understood and changed.",
                "I don't have to judge myself while exploring.",
            ],

            "no_one_notice": [
                "People would notice. I matter more than I think.",
                "When I'm struggling, it's hard to see my impact.",
                "I can reach out to someone.",
            ],

            "no_one_wants": [
                "I am wanted, even when it doesn't feel that way.",
                "Loneliness distorts my perception.",
                "I can reach out to someone who cares.",
            ],

            "disappear": [
                "This feeling is really painful right now.",
                "I matter, even when I can't see it.",
                "I can reach out for support.",
            ],

            "dont_want_exist": [
                "I'm in a lot of pain right now.",
                "These feelings are temporary.",
                "Reaching out to someone can help.",
            ],

            "shouldnt_exist": [
                "I deserve to be here.",
                "The world is better with me in it.",
                "I can reach out for support.",
            ],

            // ============================================
            // HOPELESSNESS
            // ============================================

            "never_better": [
                "It feels that way now, but things can change.",
                "Hard times have ended before.",
                "I can take small steps forward.",
            ],

            "never_change": [
                "Change is slow but possible.",
                "I've changed before, even in small ways.",
                "I can work toward what I want.",
            ],

            "lost_hope": [
                "Hope can return.",
                "It's okay to feel this way right now.",
                "I can take things one day at a time.",
            ],

            "always_like_this": [
                "I've felt different before.",
                "Feelings and circumstances change.",
                "I can work toward something different.",
            ],

            "no_future": [
                "The future is hard to see when struggling.",
                "Possibilities exist even when I can't see them.",
                "I can focus on just today.",
            ],

            "stuck_forever": [
                "Feeling stuck doesn't mean I am stuck.",
                "Small changes can lead to big shifts.",
                "I can look for one tiny step.",
            ],

            "no_way_out": [
                "It feels that way, but there are options.",
                "I might need help seeing them.",
                "I can reach out for support.",
            ],

            "cant_see_way": [
                "My view is limited right now.",
                "Others might see possibilities I can't.",
                "I can ask for a different perspective.",
            ],

            // ============================================
            // SOCIAL COMPARISON
            // ============================================

            "everyone_better": [
                "I'm comparing my inside to their outside.",
                "Everyone struggles in ways I can't see.",
                "My path is my own.",
            ],

            "worst_one": [
                "I'm being really hard on myself.",
                "Comparisons aren't fair or accurate.",
                "I have my own strengths.",
            ],

            "everyone_figured_out": [
                "Most people are figuring it out as they go.",
                "Social media shows highlights, not reality.",
                "I'm doing okay on my own timeline.",
            ],

            "cant_compare": [
                "Comparison isn't fair to me.",
                "I have different circumstances and strengths.",
                "I can focus on my own growth.",
            ],

            "far_behind": [
                "There's no universal timeline.",
                "I'm where I need to be right now.",
                "I can focus on my own progress.",
            ],

            "everyone_doing_better": [
                "I see their success, not their struggles.",
                "My journey is valid too.",
                "I can celebrate small wins.",
            ],

            "why_cant_i": [
                "I'm on my own path.",
                "Different doesn't mean worse.",
                "I can work toward what matters to me.",
            ],

            "only_one": [
                "Feeling different is more common than I think.",
                "I can find people who understand.",
                "Being unique has value.",
            ],

            "dont_fit_in": [
                "The right place for me is out there.",
                "I can be myself and find where I belong.",
                "Not fitting in everywhere is okay.",
            ],

            "anyone_better": [
                "I'm being hard on myself.",
                "I have unique contributions to make.",
                "Comparison doesn't serve me.",
            ],

            // ============================================
            // MIND READING
            // ============================================

            "they_think_stupid": [
                "I don't actually know what they think.",
                "My assumptions aren't facts.",
                "I could check in if I'm worried.",
            ],

            "they_hate_me": [
                "I'm assuming the worst without evidence.",
                "People's feelings are more complex than that.",
                "I could reach out and see.",
            ],

            "laughing_at_me": [
                "I don't know what they're thinking.",
                "Most people are focused on themselves.",
                "This assumption might not be true.",
            ],

            "they_think_fraud": [
                "I can't read their minds.",
                "Most people are supportive, not judgmental.",
                "I could focus on my own work.",
            ],

            "know_they_dont": [
                "I'm assuming I know their feelings.",
                "People are often more accepting than we think.",
                "I could ask or observe more.",
            ],

            "they_probably_think": [
                "I'm guessing, not knowing.",
                "My assumptions tend to be negative.",
                "I can challenge this thought.",
            ],

            "they_wish": [
                "I'm projecting my fears onto them.",
                "I don't actually know their wishes.",
                "I can ask for clarity if needed.",
            ],

            "they_pretending": [
                "I'm assuming bad faith without evidence.",
                "People can genuinely care about me.",
                "I can take their kindness at face value.",
            ],

            "can_tell_they_dont": [
                "I'm interpreting, not knowing.",
                "My anxiety might be distorting things.",
                "I could check my assumptions.",
            ],

            "they_judging": [
                "Most people are too focused on themselves to judge me.",
                "I'm assuming the worst.",
                "I can focus on what I think of myself.",
            ],

            // ============================================
            // FORTUNE TELLING
            // ============================================

            "know_ill_fail": [
                "I can't predict the future.",
                "I've surprised myself before.",
                "I can try my best and see what happens.",
            ],

            "going_to_fail": [
                "I don't know that for certain.",
                "I can prepare and do my best.",
                "Failure isn't guaranteed.",
            ],

            "going_to_mess_up": [
                "I might, or I might not.",
                "I can prepare and be kind to myself either way.",
                "Imperfection is okay.",
            ],

            "going_to_embarrass": [
                "I don't know that will happen.",
                "Even if it does, I'll survive it.",
                "I can focus on doing my best.",
            ],

            "going_to_reject": [
                "I can't know that for sure.",
                "People often surprise us.",
                "I can be myself and see what happens.",
            ],

            "know_how_ends": [
                "I'm predicting, not knowing.",
                "Outcomes aren't predetermined.",
                "I can stay open to possibilities.",
            ],

            "wont_work": [
                "I can't know until I try.",
                "Even failed attempts teach me something.",
                "I can give it my best effort.",
            ],

            "no_way": [
                "It feels impossible, but I don't know that.",
                "Unexpected things happen.",
                "I can try anyway.",
            ],

            "definitely_fail": [
                "Certainty about failure isn't realistic.",
                "I've succeeded when I expected to fail before.",
                "I can try and see what happens.",
            ],

            "bad_things_happen": [
                "Bad and good things happen to everyone.",
                "I'm not uniquely cursed.",
                "I can focus on what's in my control.",
            ],

            // ============================================
            // EMOTIONAL REASONING
            // ============================================

            "feel_like_failure": [
                "Feeling like a failure doesn't make me one.",
                "Feelings aren't facts about who I am.",
                "I can acknowledge the feeling and let it pass.",
            ],

            "feel_stupid": [
                "Feeling stupid doesn't mean I am.",
                "I can be frustrated without defining myself by it.",
                "This feeling will pass.",
            ],

            "feel_inadequate": [
                "Feelings of inadequacy are common but not truth.",
                "I can acknowledge this without believing it.",
                "I'm doing better than I feel.",
            ],

            "feel_unwanted": [
                "This feeling is painful but not fact.",
                "People want me around more than I realize.",
                "I can reach out to someone.",
            ],

            "feel_empty": [
                "Emptiness is a feeling, not a permanent state.",
                "This can change with time and support.",
                "I can do one small thing for myself.",
            ],

            "feel_dont_matter": [
                "I do matter, even when I can't feel it.",
                "This feeling is temporary.",
                "I make a difference in ways I can't see.",
            ],

            "feel_alone": [
                "Loneliness is a feeling, not reality.",
                "I can reach out to someone.",
                "Connection is possible.",
            ],

            "feel_falling_apart": [
                "I'm struggling, but I'm still here.",
                "I can take one small step to stabilize.",
                "This intensity will pass.",
            ],

            "feel_trapped": [
                "Feeling trapped doesn't mean there's no way out.",
                "Options may become clearer with time.",
                "I can ask for help seeing possibilities.",
            ],

            "feel_giving_up": [
                "I'm exhausted, and that's valid.",
                "I can rest without giving up completely.",
                "Support is available.",
            ],

            // ============================================
            // SHOULD STATEMENTS
            // ============================================

            "should_be_better": [
                "I'm doing my best with what I have.",
                "Growth takes time.",
                "'Should' isn't kind or realistic.",
            ],

            "should_have_figured": [
                "Learning is a process.",
                "I couldn't have known then what I know now.",
                "I can be patient with myself.",
            ],

            "shouldnt_struggle": [
                "Everyone struggles. It's part of being human.",
                "I'm allowed to have hard times.",
                "Struggling doesn't mean I'm failing.",
            ],

            "shouldnt_mistake": [
                "Mistakes are how we learn.",
                "I'm human—imperfection is expected.",
                "I can learn without punishing myself.",
            ],

            "should_be_perfect": [
                "Perfection isn't possible or necessary.",
                "Good enough is truly good enough.",
                "I can aim for progress, not perfection.",
            ],

            "should_be_over": [
                "Healing has its own timeline.",
                "There's no 'should' for processing feelings.",
                "I can be patient with myself.",
            ],

            "shouldnt_need_help": [
                "Everyone needs help sometimes.",
                "Asking for help is a strength.",
                "I deserve support.",
            ],

            "shouldnt_feel": [
                "All feelings are valid.",
                "I don't control what I feel, only what I do.",
                "I can accept my feelings without judgment.",
            ],

            "have_to_be_strong": [
                "I can be vulnerable and still be strong.",
                "Letting myself feel isn't weakness.",
                "I don't have to be strong all the time.",
            ],

            // ============================================
            // DISCOUNTING POSITIVES
            // ============================================

            "doesnt_count": [
                "It does count. I can let myself acknowledge it.",
                "Success doesn't need to be huge to matter.",
                "I can celebrate small wins.",
            ],

            "anyone_could": [
                "Maybe, but I'm the one who did it.",
                "I can take credit for my efforts.",
                "My accomplishments are valid.",
            ],

            "just_luck": [
                "Luck might play a role, but so did my effort.",
                "I can accept that I contributed to this.",
                "I don't need to dismiss my success.",
            ],

            "wasnt_that_good": [
                "I tend to downplay my achievements.",
                "It might be better than I think.",
                "I can practice accepting compliments.",
            ],

            "just_being_nice": [
                "People can be sincere.",
                "I can take the compliment at face value.",
                "I don't need to dismiss positive feedback.",
            ],

            "didnt_deserve": [
                "I can accept good things without earning them perfectly.",
                "I'm worthy of recognition.",
                "Deserving isn't binary.",
            ],

            "no_big_deal": [
                "It might be a bigger deal than I think.",
                "I can acknowledge my effort.",
                "Small things matter too.",
            ],

            "only_because": [
                "Multiple factors contributed, including my effort.",
                "I can own my part in this success.",
                "I don't need to explain away good outcomes.",
            ],

            "doesnt_make_up": [
                "I don't need to 'make up' for everything.",
                "Progress is still progress.",
                "I can acknowledge both the good and the hard.",
            ],

            "but_still_failed": [
                "I can hold both—the success and the struggle.",
                "One doesn't cancel the other.",
                "I can acknowledge what went well.",
            ],

            // ============================================
            // IMPOSTOR SYNDROME
            // ============================================

            "fraud": [
                "I'm here because I earned it.",
                "Feeling like a fraud is common, but it's not truth.",
                "I can belong and still feel uncertain.",
            ],

            "feel_fraud": [
                "Many successful people feel this way.",
                "The feeling doesn't match the facts.",
                "I can acknowledge my accomplishments.",
            ],

            "dont_belong": [
                "I belong here as much as anyone.",
                "I was chosen for a reason.",
                "Belonging takes time to feel.",
            ],

            "find_out": [
                "What would they 'find out'? I'm competent.",
                "This fear isn't based on reality.",
                "I can focus on doing my work.",
            ],

            "faking_it": [
                "Learning as I go isn't faking.",
                "Everyone feels uncertain sometimes.",
                "I'm doing real work.",
            ],

            "didnt_earn": [
                "I did earn this, through my effort.",
                "I don't need to justify my presence.",
                "I can accept what I've achieved.",
            ],

            "not_qualified": [
                "I was chosen because I'm capable.",
                "I can grow into this role.",
                "Qualifications aren't the only measure.",
            ],

            "only_luck": [
                "Luck might play a role, but so did my work.",
                "I can accept that I'm capable.",
                "I don't need to dismiss my success.",
            ],

            "see_real_me": [
                "The 'real me' is someone who works hard.",
                "I don't need to hide anything.",
                "I can be myself here.",
            ],

            // ============================================
            // HELPLESSNESS
            // ============================================

            "cant_change": [
                "Change is hard but possible.",
                "Small steps can lead to big shifts.",
                "I have more power than I think.",
            ],

            "nothing_can_do": [
                "There might be small things within my control.",
                "I can focus on what's possible.",
                "Asking for help is doing something.",
            ],

            "helpless": [
                "I feel helpless, but I'm not truly powerless.",
                "I can take one small action.",
                "Support is available.",
            ],

            "no_control": [
                "Some things are outside my control, but not everything.",
                "I can focus on my own choices.",
                "I have agency, even in small ways.",
            ],

            "out_of_control": [
                "I can focus on what I can influence.",
                "Not having full control is normal.",
                "I can manage my response.",
            ],

            "cant_fix": [
                "Maybe I can't fix it alone.",
                "Some things improve with time.",
                "I can focus on what's manageable.",
            ],

            "too_weak": [
                "I'm depleted, not weak.",
                "Rest is part of strength.",
                "I can start small.",
            ],

            "what_can_i_do": [
                "I can take one small step.",
                "I can ask for help or perspective.",
                "I can focus on what's possible.",
            ],

            "dont_know_what": [
                "Not knowing is okay.",
                "I can ask for help.",
                "Clarity can come with time.",
            ],

            "giving_up": [
                "I'm exhausted, and that's understandable.",
                "I can take a break without giving up forever.",
                "Support is available.",
            ],

            // ============================================
            // SELF-DOUBT
            // ============================================

            "dont_know_if_can": [
                "Uncertainty is normal.",
                "I can try and find out.",
                "I've done hard things before.",
            ],

            "not_sure_can": [
                "It's okay not to be certain.",
                "I can take it step by step.",
                "Confidence grows with action.",
            ],

            "probably_cant": [
                "I don't know that for sure.",
                "I can try my best.",
                "Doubt isn't prediction.",
            ],

            "not_cut_out": [
                "I might just need more practice.",
                "Being suited for something isn't fixed.",
                "I can grow into this.",
            ],

            "second_guessing": [
                "Some doubt is normal.",
                "I can make a decision and adjust if needed.",
                "I can trust myself more.",
            ],

            "dont_trust_self": [
                "Self-trust can be rebuilt.",
                "I can start with small decisions.",
                "I'm learning to trust myself.",
            ],

            "what_if_wrong": [
                "Being wrong isn't the end of the world.",
                "I can learn and adjust.",
                "I can make the best decision I can now.",
            ],

            "overthinking": [
                "Thinking things through can be a strength.",
                "I can set a limit and decide.",
                "I'm doing my best to figure this out.",
            ],

            // ============================================
            // REGRET
            // ============================================

            "wish_i_had": [
                "I made the best decision I could then.",
                "Regret shows I care and can learn.",
                "I can focus on what's possible now.",
            ],

            "if_only": [
                "I can't change the past.",
                "I did what made sense at the time.",
                "I can make different choices going forward.",
            ],

            "should_never": [
                "I can learn without endless regret.",
                "Everyone makes choices they'd do differently.",
                "I can focus on the present.",
            ],

            "why_did_i": [
                "I'm processing a past decision.",
                "I made the best choice I could then.",
                "I can learn and move forward.",
            ],

            "cant_believe_what": [
                "I'm having trouble accepting something I did.",
                "Acceptance takes time.",
                "I can work toward forgiving myself.",
            ],

            "regret": [
                "Regret is natural but doesn't have to consume me.",
                "I can learn from this.",
                "I can take steps to do better.",
            ],

            "wasted": [
                "Time spent isn't always wasted—I learned something.",
                "I can make the most of now.",
                "It's not too late to start fresh.",
            ],

            "never_forgive": [
                "Self-forgiveness is a process.",
                "I can work toward it slowly.",
                "I deserve my own compassion.",
            ],

            "biggest_mistake": [
                "Mistakes, even big ones, can be learned from.",
                "I'm more than my mistakes.",
                "I can work to make things better.",
            ],

            // ============================================
            // ANXIETY
            // ============================================

            "worried": [
                "It's okay to feel worried.",
                "I can acknowledge the worry without being consumed by it.",
                "I can focus on what I can control.",
            ],

            "cant_stop_worrying": [
                "Worry is hard to control, but I can try to shift focus.",
                "I can take one small action.",
                "I can be gentle with my worried mind.",
            ],

            "what_if": [
                "I'm imagining worst cases, not facts.",
                "I can prepare without catastrophizing.",
                "I can take things as they come.",
            ],

            "thinking_worst": [
                "I tend to imagine worst cases.",
                "Reality is usually less extreme.",
                "I can challenge these thoughts.",
            ],

            "going_to_panic": [
                "I feel overwhelmed, but I can cope.",
                "I've gotten through panic before.",
                "I can use grounding techniques.",
            ],

            "cant_handle": [
                "I'm capable of more than I think.",
                "I can take it one step at a time.",
                "I can ask for help if needed.",
            ],

            "too_much": [
                "This does feel like a lot.",
                "I can take breaks.",
                "I don't have to do everything at once.",
            ],

            "stressed": [
                "Stress is a signal, not a sentence.",
                "I can take a moment to breathe.",
                "This feeling will pass.",
            ],

            "panic_attack": [
                "Panic is intense but temporary.",
                "I can use breathing techniques.",
                "This will pass.",
            ],

            "cant_breathe": [
                "I can slow down and focus on my breath.",
                "This feeling will pass.",
                "I'm safe in this moment.",
            ],
        ]

        // Fallback reframes by category (used when no specific match)
        categoryFallbacks = [
            .selfLabeling: [
                "I'm being hard on myself. Labels don't define me.",
                "I can acknowledge mistakes without attacking my character.",
                "One moment doesn't represent who I am.",
            ],

            .absoluteNegative: [
                "'Always' and 'never' are rarely true.",
                "I can think of exceptions to this pattern.",
                "This moment is just one data point, not a trend.",
            ],

            .selfBlame: [
                "I can take responsibility without taking all the blame.",
                "Many factors contribute to any situation.",
                "I'm being too hard on myself.",
            ],

            .catastrophizing: [
                "This feels overwhelming, but it's not the whole picture.",
                "I can focus on what's in my control right now.",
                "Hard times pass. This will too.",
            ],

            .worthlessness: [
                "I have worth, even when I don't feel it.",
                "These feelings are temporary, not facts about me.",
                "I deserve the same kindness I'd give a friend.",
            ],

            .hopelessness: [
                "Things feel hopeless now, but feelings change.",
                "I've gotten through hard times before.",
                "I can take things one day at a time.",
            ],

            .socialComparison: [
                "Comparing myself to others isn't fair to me.",
                "Everyone has their own timeline and struggles.",
                "I can focus on my own journey.",
            ],

            .mindReading: [
                "I can't actually know what others think.",
                "My assumptions tend to be more negative than reality.",
                "I can check my assumptions or let them go.",
            ],

            .fortuneTelling: [
                "I can't predict the future.",
                "Negative predictions aren't facts.",
                "I can try and see what happens.",
            ],

            .emotionalReasoning: [
                "Feelings aren't facts.",
                "How I feel right now isn't who I am.",
                "This feeling will pass.",
            ],

            .shouldStatements: [
                "'Should' isn't kind or realistic.",
                "I can replace 'should' with 'I'd like to.'",
                "I can be patient with myself.",
            ],

            .discounting: [
                "I can acknowledge my achievements.",
                "Success counts, even small ones.",
                "I don't need to dismiss positive things.",
            ],

            .personalization: [
                "Not everything is about me or my fault.",
                "Many factors contribute to any situation.",
                "I can let go of responsibility that isn't mine.",
            ],

            .magnification: [
                "I might be making this bigger than it is.",
                "I can step back and get perspective.",
                "This may not be as significant as it feels.",
            ],

            .filtering: [
                "I'm focusing on the negative, but there's more.",
                "I can also notice what's going well.",
                "The full picture includes positives too.",
            ],

            .impostor: [
                "Many people feel this way—it's not uncommon.",
                "I'm here because I earned it.",
                "I can belong and still feel uncertain.",
            ],

            .helplessness: [
                "I have more options than I can see right now.",
                "I can take small steps.",
                "Help is available if I ask.",
            ],

            .selfDoubt: [
                "Doubt is normal, but it's not truth.",
                "I can try and learn from the outcome.",
                "Confidence grows with action.",
            ],

            .regret: [
                "I did what I could with what I knew then.",
                "Regret can be a teacher, not a prison.",
                "I can focus on what's possible now.",
            ],

            .anxiety: [
                "Anxiety is uncomfortable but not dangerous.",
                "This feeling will pass.",
                "I can focus on what I can control.",
            ],
        ]
    }

    /// Get reframe suggestions for a specific reframe key
    func getReframes(for key: String) -> [ReframeSuggestion] {
        if let specific = reframes[key] {
            return specific.map { ReframeSuggestion(text: $0) }
        }
        return []
    }

    /// Get reframe suggestions for a category (fallback)
    func getReframes(for category: PatternCategory) -> [ReframeSuggestion] {
        if let fallback = categoryFallbacks[category] {
            return fallback.map { ReframeSuggestion(text: $0) }
        }
        return []
    }

    /// Get reframes for a detection result (tries specific first, then category fallback)
    func getReframes(for result: DetectionResult) -> [ReframeSuggestion] {
        let specific = getReframes(for: result.reframeKey)
        if !specific.isEmpty {
            return specific
        }
        return getReframes(for: result.category)
    }
}
