import Foundation

// MARK: - Mood Analysis Report Structure

struct MoodAnalysisReport {
    let primaryMood: String
    let emotionalFingerprint: [String]
    let whatThisMoodFeelsLike: String
    let possibleTriggers: [String]
    let pathForward: PathForward
    let affirmationForToday: String
}

struct PathForward {
    let forYourMind: [ActionItem]
    let forYourBody: [ActionItem]
    let forYourSpirit: [ActionItem]
}

struct ActionItem {
    let title: String
    let description: String
    let icon: String
}

// MARK: - Mood Analysis Report Generator

class MoodAnalysisReportGenerator {
    
    static func generateReport(for mood: String) -> MoodAnalysisReport {
        switch mood.lowercased() {
        case "sad":
            return generateSadReport()
        case "angry":
            return generateAngryReport()
        case "stressed":
            return generateStressedReport()
        case "anxious":
            return generateAnxiousReport()
        case "calm":
            return generateCalmReport()
        case "happy":
            return generateHappyReport()
        case "excited":
            return generateExcitedReport()
        case "romantic":
            return generateRomanticReport()
        case "creative":
            return generateCreativeReport()
        case "focused":
            return generateFocusedReport()
        case "energetic":
            return generateEnergeticReport()
        case "relaxed":
            return generateRelaxedReport()
        case "social":
            return generateSocialReport()
        case "serious":
            return generateSeriousReport()
        case "adventurous":
            return generateAdventurousReport()
        default:
            return generateDefaultReport(for: mood)
        }
    }
}

// MARK: - Specific Mood Reports

extension MoodAnalysisReportGenerator {
    
    static func generateSadReport() -> MoodAnalysisReport {
        return MoodAnalysisReport(
            primaryMood: "A Moment of Melancholy",
            emotionalFingerprint: ["Pensive", "Nostalgic", "Quiet", "Reflective", "Tender", "Wistful"],
            whatThisMoodFeelsLike: "It seems like you're in a quiet, reflective space right now. This is a mood that often brings a gentle sadness, but it can also be a time for deep thought and understanding. Your heart might feel a little heavy, and that's completely okay. Sometimes our souls need these quieter moments to process, to feel, and to simply be with whatever is stirring within us.",
            possibleTriggers: [
                "Reflecting on cherished memories from the past",
                "Feeling a sense of longing or missing someone special",
                "Taking a quiet moment away from life's busyness",
                "Processing recent changes or transitions",
                "Feeling emotionally sensitive or tender today"
            ],
            pathForward: PathForward(
                forYourMind: [
                    ActionItem(title: "Gentle Journaling", description: "Write for 5 minutes about one specific memory that brings you comfort", icon: "book.fill"),
                    ActionItem(title: "Mindful Breathing", description: "Take 10 slow, deep breaths while acknowledging your feelings", icon: "wind"),
                    ActionItem(title: "Gratitude Reflection", description: "Think of three small things that brought you joy recently", icon: "heart.fill")
                ],
                forYourBody: [
                    ActionItem(title: "Gentle Walk", description: "Take a slow, 10-minute walk without any destination in mind", icon: "figure.walk"),
                    ActionItem(title: "Comfort Stretches", description: "Do a few gentle stretches or curl up in your favorite position", icon: "figure.flexibility"),
                    ActionItem(title: "Warm Beverage", description: "Make yourself a comforting cup of tea or hot chocolate", icon: "cup.and.saucer.fill")
                ],
                forYourSpirit: [
                    ActionItem(title: "Photo Memories", description: "Look through old photos that bring a gentle smile to your face", icon: "photo.fill"),
                    ActionItem(title: "Comforting Media", description: "Watch a favorite movie or listen to music that soothes your soul", icon: "play.circle.fill"),
                    ActionItem(title: "Creative Expression", description: "Draw, write, or create something that honors how you're feeling", icon: "paintbrush.pointed.fill")
                ]
            ),
            affirmationForToday: "My quiet moments are a source of strength and clarity."
        )
    }
    
    static func generateAngryReport() -> MoodAnalysisReport {
        return MoodAnalysisReport(
            primaryMood: "A Fire Within",
            emotionalFingerprint: ["Frustrated", "Passionate", "Determined", "Intense", "Protective", "Energized"],
            whatThisMoodFeelsLike: "There's a powerful energy coursing through you right now. Anger often gets a bad reputation, but it can be a sign that something important to you has been challenged or that you're ready to stand up for what matters. This intensity you're feeling is your inner fire - it shows you care deeply and have strong values worth protecting.",
            possibleTriggers: [
                "Witnessing or experiencing unfairness or injustice",
                "Feeling misunderstood or not heard by others",
                "Encountering obstacles that seem unnecessary or frustrating",
                "Having your boundaries crossed or values challenged",
                "Feeling overwhelmed by circumstances beyond your control"
            ],
            pathForward: PathForward(
                forYourMind: [
                    ActionItem(title: "Power Pause", description: "Take 5 deep breaths and ask: 'What is this anger trying to tell me?'", icon: "pause.circle.fill"),
                    ActionItem(title: "Value Clarification", description: "Write down what values or boundaries feel threatened right now", icon: "shield.fill"),
                    ActionItem(title: "Solution Focus", description: "Channel this energy into one concrete action you can take", icon: "target")
                ],
                forYourBody: [
                    ActionItem(title: "Physical Release", description: "Do jumping jacks, push-ups, or any movement that releases tension", icon: "figure.strengthtraining.traditional"),
                    ActionItem(title: "Power Walk", description: "Take a brisk walk while focusing on your breathing", icon: "figure.walk.motion"),
                    ActionItem(title: "Tension Release", description: "Clench and release your fists, shoulders, and jaw muscles", icon: "hand.raised.fill")
                ],
                forYourSpirit: [
                    ActionItem(title: "Advocacy Action", description: "Channel this energy into supporting a cause you believe in", icon: "megaphone.fill"),
                    ActionItem(title: "Boundary Setting", description: "Identify one boundary you need to communicate clearly", icon: "exclamationmark.shield.fill"),
                    ActionItem(title: "Empowerment Playlist", description: "Listen to music that makes you feel strong and capable", icon: "music.note")
                ]
            ),
            affirmationForToday: "My passion and intensity are powerful forces for positive change."
        )
    }
    
    static func generateStressedReport() -> MoodAnalysisReport {
        return MoodAnalysisReport(
            primaryMood: "Feeling the Pressure",
            emotionalFingerprint: ["Overwhelmed", "Tense", "Scattered", "Urgent", "Restless", "Stretched"],
            whatThisMoodFeelsLike: "It feels like there's a lot on your plate right now, and your mind might be spinning with all the things you need to handle. Stress is your body's way of saying 'pay attention' - it means you care about doing well and meeting your responsibilities. While it can feel uncomfortable, this energy can also be channeled into focused action and problem-solving.",
            possibleTriggers: [
                "Having multiple deadlines or commitments approaching",
                "Feeling responsible for too many things at once",
                "Uncertainty about important decisions or outcomes",
                "Lack of time for rest and personal care",
                "Pressure to meet high expectations (your own or others')"
            ],
            pathForward: PathForward(
                forYourMind: [
                    ActionItem(title: "Priority Sorting", description: "List your top 3 most important tasks and focus only on those", icon: "list.number"),
                    ActionItem(title: "Worry Window", description: "Set aside 10 minutes to worry, then consciously shift focus", icon: "clock.fill"),
                    ActionItem(title: "Present Moment", description: "Name 5 things you can see, 4 you can touch, 3 you can hear", icon: "eye.fill")
                ],
                forYourBody: [
                    ActionItem(title: "Shoulder Release", description: "Roll your shoulders and stretch your neck gently", icon: "figure.flexibility"),
                    ActionItem(title: "Stress Shake", description: "Shake out your hands, arms, and whole body for 30 seconds", icon: "waveform"),
                    ActionItem(title: "Calming Breath", description: "Breathe in for 4, hold for 4, breathe out for 6", icon: "lungs.fill")
                ],
                forYourSpirit: [
                    ActionItem(title: "Micro Break", description: "Take a 5-minute break to do something purely for joy", icon: "sparkles"),
                    ActionItem(title: "Support Reach", description: "Text or call someone who makes you feel supported", icon: "phone.fill"),
                    ActionItem(title: "Future Self", description: "Remind yourself: 'This too shall pass, and I am capable'", icon: "person.fill.checkmark")
                ]
            ),
            affirmationForToday: "I can handle what's in front of me, one step at a time."
        )
    }
    
    static func generateAnxiousReport() -> MoodAnalysisReport {
        return MoodAnalysisReport(
            primaryMood: "Navigating Uncertainty",
            emotionalFingerprint: ["Worried", "Anticipatory", "Cautious", "Vigilant", "Sensitive", "Alert"],
            whatThisMoodFeelsLike: "Your mind is working overtime right now, trying to prepare for and protect you from potential challenges ahead. Anxiety often comes from a place of caring deeply about outcomes and wanting to be prepared. While it can feel overwhelming, this heightened awareness also shows your thoughtfulness and desire to handle things well.",
            possibleTriggers: [
                "Facing an important event or decision coming up",
                "Uncertainty about how things will unfold",
                "Feeling unprepared or out of control",
                "Worrying about letting others down",
                "Overthinking past conversations or future scenarios"
            ],
            pathForward: PathForward(
                forYourMind: [
                    ActionItem(title: "Fact vs. Fiction", description: "Write down what you know for sure vs. what you're imagining", icon: "checkmark.circle.fill"),
                    ActionItem(title: "Worst Case Planning", description: "Ask: 'If this happened, how would I handle it?' Then let it go", icon: "shield.checkered"),
                    ActionItem(title: "Grounding Exercise", description: "Focus on your feet on the ground and take 5 slow breaths", icon: "figure.mind.and.body")
                ],
                forYourBody: [
                    ActionItem(title: "Gentle Movement", description: "Do some light stretching or yoga poses", icon: "figure.yoga"),
                    ActionItem(title: "Progressive Relaxation", description: "Tense and release each muscle group from toes to head", icon: "figure.flexibility"),
                    ActionItem(title: "Calming Touch", description: "Place your hand on your heart and feel it beating steadily", icon: "heart.fill")
                ],
                forYourSpirit: [
                    ActionItem(title: "Preparation Ritual", description: "Do one small thing to prepare, then practice letting go", icon: "checkmark.seal.fill"),
                    ActionItem(title: "Comfort Object", description: "Hold or look at something that brings you comfort", icon: "teddybear.fill"),
                    ActionItem(title: "Positive Visualization", description: "Imagine yourself handling the situation with grace and confidence", icon: "sparkles")
                ]
            ),
            affirmationForToday: "I am prepared enough, and I trust myself to handle whatever comes."
        )
    }
    
    static func generateHappyReport() -> MoodAnalysisReport {
        return MoodAnalysisReport(
            primaryMood: "Radiating Joy",
            emotionalFingerprint: ["Bright", "Grateful", "Optimistic", "Warm", "Energized", "Content"],
            whatThisMoodFeelsLike: "There's a beautiful lightness in your spirit right now. Joy is bubbling up from within, and the world feels full of possibilities. This happiness you're experiencing is a gift - both to yourself and to everyone around you. Your positive energy has the power to lift others and create ripples of goodness in the world.",
            possibleTriggers: [
                "Something wonderful happened or is about to happen",
                "Feeling grateful for the good things in your life",
                "Connecting meaningfully with people you care about",
                "Accomplishing something you're proud of",
                "Simply feeling aligned with who you are and where you're going"
            ],
            pathForward: PathForward(
                forYourMind: [
                    ActionItem(title: "Gratitude Amplification", description: "Write down 5 specific things you're grateful for right now", icon: "heart.text.square.fill"),
                    ActionItem(title: "Joy Journaling", description: "Capture this moment in writing to remember later", icon: "book.fill"),
                    ActionItem(title: "Positive Planning", description: "Think about how you can spread this joy to others", icon: "gift.fill")
                ],
                forYourBody: [
                    ActionItem(title: "Victory Dance", description: "Put on your favorite song and dance like nobody's watching", icon: "figure.dance"),
                    ActionItem(title: "Sunshine Seeking", description: "Step outside and soak up some natural light", icon: "sun.max.fill"),
                    ActionItem(title: "Energy Expression", description: "Do some jumping jacks or skip around - let your body celebrate", icon: "figure.jumprope")
                ],
                forYourSpirit: [
                    ActionItem(title: "Joy Sharing", description: "Call or text someone to share your good news or mood", icon: "phone.arrow.up.right.fill"),
                    ActionItem(title: "Random Kindness", description: "Do something nice for someone else to spread the joy", icon: "heart.circle.fill"),
                    ActionItem(title: "Memory Making", description: "Take a photo or do something to commemorate this happy moment", icon: "camera.fill")
                ]
            ),
            affirmationForToday: "My joy is a light that brightens both my world and the world around me."
        )
    }
    
    static func generateCalmReport() -> MoodAnalysisReport {
        return MoodAnalysisReport(
            primaryMood: "Peaceful Presence",
            emotionalFingerprint: ["Serene", "Centered", "Balanced", "Tranquil", "Grounded", "Clear"],
            whatThisMoodFeelsLike: "You've found a beautiful sense of inner peace right now. There's a stillness within you that feels both restful and powerful. This calm you're experiencing is like a quiet strength - it allows you to see clearly, think wisely, and respond rather than react. You're in harmony with yourself and the present moment.",
            possibleTriggers: [
                "Taking time for self-care and reflection",
                "Feeling aligned with your values and priorities",
                "Having resolved a conflict or completed something important",
                "Spending time in nature or a peaceful environment",
                "Practicing mindfulness or meditation recently"
            ],
            pathForward: PathForward(
                forYourMind: [
                    ActionItem(title: "Mindful Observation", description: "Spend 5 minutes simply observing your thoughts without judgment", icon: "eye.circle.fill"),
                    ActionItem(title: "Intention Setting", description: "Reflect on how you want to carry this peace forward", icon: "target"),
                    ActionItem(title: "Wisdom Capture", description: "Write down any insights or clarity that come to you", icon: "lightbulb.fill")
                ],
                forYourBody: [
                    ActionItem(title: "Gentle Stretching", description: "Do some slow, mindful stretches to honor your body", icon: "figure.flexibility"),
                    ActionItem(title: "Peaceful Walk", description: "Take a leisurely walk, focusing on each step", icon: "figure.walk"),
                    ActionItem(title: "Deep Breathing", description: "Practice slow, deep breathing to maintain this calm", icon: "lungs.fill")
                ],
                forYourSpirit: [
                    ActionItem(title: "Gratitude Practice", description: "Appreciate this moment of peace and how you created it", icon: "hands.sparkles.fill"),
                    ActionItem(title: "Peaceful Activity", description: "Engage in something that maintains this tranquil energy", icon: "leaf.fill"),
                    ActionItem(title: "Calm Sharing", description: "Be a peaceful presence for someone else who might need it", icon: "person.2.fill")
                ]
            ),
            affirmationForToday: "I carry peace within me and can access it whenever I need it."
        )
    }
    
    static func generateDefaultReport(for mood: String) -> MoodAnalysisReport {
        return MoodAnalysisReport(
            primaryMood: "A Unique Emotional Moment",
            emotionalFingerprint: ["Complex", "Nuanced", "Individual", "Authentic", "Personal", "Valid"],
            whatThisMoodFeelsLike: "You're experiencing something uniquely yours right now. Every emotion is valid and meaningful, even when it doesn't fit neatly into a category. Your feelings are a reflection of your rich inner world and your personal journey. Trust that whatever you're experiencing has value and deserves acknowledgment.",
            possibleTriggers: [
                "A combination of different life experiences coming together",
                "Processing complex situations or relationships",
                "Being in a period of growth or transition",
                "Feeling multiple emotions at the same time",
                "Having a particularly introspective or reflective day"
            ],
            pathForward: PathForward(
                forYourMind: [
                    ActionItem(title: "Emotion Exploration", description: "Take a few minutes to sit with and explore what you're feeling", icon: "brain.head.profile"),
                    ActionItem(title: "Self-Compassion", description: "Remind yourself that all emotions are temporary and valid", icon: "heart.fill"),
                    ActionItem(title: "Gentle Curiosity", description: "Ask yourself: 'What do I need right now?'", icon: "questionmark.circle.fill")
                ],
                forYourBody: [
                    ActionItem(title: "Body Check-in", description: "Notice how your emotions feel in your body", icon: "figure.mind.and.body"),
                    ActionItem(title: "Comfort Movement", description: "Move in whatever way feels good right now", icon: "figure.flexibility"),
                    ActionItem(title: "Nurturing Touch", description: "Give yourself a hug or place a gentle hand on your heart", icon: "hand.point.up.left.fill")
                ],
                forYourSpirit: [
                    ActionItem(title: "Creative Expression", description: "Express your feelings through art, music, or writing", icon: "paintbrush.pointed.fill"),
                    ActionItem(title: "Nature Connection", description: "Spend a few moments connecting with the natural world", icon: "leaf.fill"),
                    ActionItem(title: "Self-Acceptance", description: "Practice accepting yourself exactly as you are right now", icon: "checkmark.seal.fill")
                ]
            ),
            affirmationForToday: "My emotions are valid, and I trust myself to navigate them with wisdom."
        )
    }
    
    static func generateExcitedReport() -> MoodAnalysisReport {
        return MoodAnalysisReport(
            primaryMood: "Electric Energy",
            emotionalFingerprint: ["Enthusiastic", "Vibrant", "Anticipatory", "Dynamic", "Inspired", "Alive"],
            whatThisMoodFeelsLike: "There's an electric energy coursing through you right now! You're buzzing with anticipation and enthusiasm, and the world feels full of amazing possibilities. This excitement is your inner spark igniting - it's the fuel for adventure, creativity, and making things happen.",
            possibleTriggers: [
                "Something amazing is about to happen or just happened",
                "Feeling inspired by new opportunities or ideas",
                "Anticipating a fun event or experience",
                "Feeling energized by positive interactions",
                "Being in a creative or productive flow state"
            ],
            pathForward: PathForward(
                forYourMind: [
                    ActionItem(title: "Channel the Energy", description: "Write down all your ideas and plans while the inspiration is flowing", icon: "bolt.fill"),
                    ActionItem(title: "Excitement Planning", description: "Make concrete plans for something you're looking forward to", icon: "calendar.badge.plus"),
                    ActionItem(title: "Share the Buzz", description: "Tell someone about what's got you so excited", icon: "megaphone.fill")
                ],
                forYourBody: [
                    ActionItem(title: "Energy Release", description: "Do some high-energy movement - dance, jump, or run", icon: "figure.run"),
                    ActionItem(title: "Power Poses", description: "Strike confident poses to match your inner energy", icon: "figure.arms.open"),
                    ActionItem(title: "Celebration Movement", description: "Move your body in ways that express your excitement", icon: "figure.dance")
                ],
                forYourSpirit: [
                    ActionItem(title: "Dream Big", description: "Let yourself imagine all the wonderful possibilities ahead", icon: "sparkles"),
                    ActionItem(title: "Inspiration Capture", description: "Create something that captures this amazing energy", icon: "camera.fill"),
                    ActionItem(title: "Excitement Sharing", description: "Spread your positive energy to others around you", icon: "heart.circle.fill")
                ]
            ),
            affirmationForToday: "My excitement and enthusiasm are powerful forces that create amazing experiences."
        )
    }
    
    static func generateRomanticReport() -> MoodAnalysisReport {
        return MoodAnalysisReport(
            primaryMood: "Heart Full of Love",
            emotionalFingerprint: ["Tender", "Affectionate", "Dreamy", "Warm", "Connected", "Loving"],
            whatThisMoodFeelsLike: "Your heart is overflowing with love and tenderness right now. There's a beautiful softness in your spirit, and you're seeing the world through rose-colored glasses. This romantic energy makes everything feel more magical and meaningful - it's your heart's way of celebrating connection and beauty.",
            possibleTriggers: [
                "Feeling deeply connected to someone special",
                "Experiencing or anticipating romantic moments",
                "Being surrounded by beauty and inspiration",
                "Feeling grateful for love in your life",
                "Being in a particularly tender and open-hearted space"
            ],
            pathForward: PathForward(
                forYourMind: [
                    ActionItem(title: "Love Letter", description: "Write a heartfelt note to someone you care about", icon: "heart.text.square.fill"),
                    ActionItem(title: "Gratitude for Love", description: "Reflect on all the forms of love present in your life", icon: "heart.fill"),
                    ActionItem(title: "Beautiful Memories", description: "Recall your most cherished romantic or loving moments", icon: "photo.fill")
                ],
                forYourBody: [
                    ActionItem(title: "Self-Care Ritual", description: "Treat yourself with the same tenderness you'd show a loved one", icon: "sparkles"),
                    ActionItem(title: "Gentle Touch", description: "Give yourself a loving hug or gentle self-massage", icon: "hand.point.up.left.fill"),
                    ActionItem(title: "Beauty Appreciation", description: "Surround yourself with things that feel beautiful and romantic", icon: "flower.fill")
                ],
                forYourSpirit: [
                    ActionItem(title: "Love Expression", description: "Express your love to someone important in your life", icon: "message.heart.fill"),
                    ActionItem(title: "Romantic Gesture", description: "Plan or do something romantic for yourself or someone else", icon: "gift.heart.fill"),
                    ActionItem(title: "Beauty Creation", description: "Create something beautiful as an expression of love", icon: "paintbrush.pointed.fill")
                ]
            ),
            affirmationForToday: "I am worthy of love and I share love generously with the world."
        )
    }
    
    static func generateCreativeReport() -> MoodAnalysisReport {
        return MoodAnalysisReport(
            primaryMood: "Creative Flow",
            emotionalFingerprint: ["Inspired", "Imaginative", "Expressive", "Innovative", "Artistic", "Visionary"],
            whatThisMoodFeelsLike: "Your creative spirit is fully awakened right now! Ideas are flowing, your imagination is vivid, and you're seeing possibilities everywhere. This creative energy is like a river of inspiration running through you - it wants to be expressed and shared with the world.",
            possibleTriggers: [
                "Feeling inspired by art, music, or beautiful experiences",
                "Having space and time for creative expression",
                "Being in an environment that sparks imagination",
                "Feeling free from judgment and criticism",
                "Connecting with your authentic self and vision"
            ],
            pathForward: PathForward(
                forYourMind: [
                    ActionItem(title: "Idea Capture", description: "Write down all your creative ideas before they slip away", icon: "lightbulb.fill"),
                    ActionItem(title: "Inspiration Gathering", description: "Collect images, quotes, or things that inspire you", icon: "photo.stack.fill"),
                    ActionItem(title: "Creative Planning", description: "Choose one creative project to focus on today", icon: "target")
                ],
                forYourBody: [
                    ActionItem(title: "Creative Movement", description: "Let your body move in expressive, creative ways", icon: "figure.dance"),
                    ActionItem(title: "Hands-On Creating", description: "Use your hands to make something - draw, sculpt, build", icon: "hand.draw.fill"),
                    ActionItem(title: "Sensory Engagement", description: "Engage all your senses in the creative process", icon: "eye.fill")
                ],
                forYourSpirit: [
                    ActionItem(title: "Creative Expression", description: "Spend time creating something that feels authentic to you", icon: "paintbrush.pointed.fill"),
                    ActionItem(title: "Artistic Exploration", description: "Try a new creative medium or technique", icon: "sparkles"),
                    ActionItem(title: "Creative Community", description: "Share your creativity or connect with other creative people", icon: "person.2.fill")
                ]
            ),
            affirmationForToday: "My creativity is a gift that brings beauty and meaning to the world."
        )
    }
    
    static func generateFocusedReport() -> MoodAnalysisReport {
        return MoodAnalysisReport(
            primaryMood: "Laser Focus",
            emotionalFingerprint: ["Concentrated", "Determined", "Clear", "Purposeful", "Driven", "Sharp"],
            whatThisMoodFeelsLike: "Your mind is like a laser beam right now - sharp, clear, and powerfully focused. There's a beautiful intensity in your concentration, and you feel capable of tackling anything that requires your attention. This focused energy is your superpower for getting things done and making progress on what matters most.",
            possibleTriggers: [
                "Having important goals or deadlines to work toward",
                "Feeling clear about your priorities and purpose",
                "Being in an environment that supports concentration",
                "Having eliminated distractions from your space",
                "Feeling motivated and energized about your work"
            ],
            pathForward: PathForward(
                forYourMind: [
                    ActionItem(title: "Priority Setting", description: "Identify your top 3 most important tasks for today", icon: "list.number"),
                    ActionItem(title: "Deep Work Block", description: "Set aside uninterrupted time for your most important work", icon: "clock.fill"),
                    ActionItem(title: "Goal Visualization", description: "Visualize yourself completing your tasks successfully", icon: "target")
                ],
                forYourBody: [
                    ActionItem(title: "Posture Check", description: "Sit or stand in a way that supports alertness and focus", icon: "figure.stand"),
                    ActionItem(title: "Energy Maintenance", description: "Stay hydrated and nourished to maintain your focus", icon: "drop.fill"),
                    ActionItem(title: "Movement Breaks", description: "Take brief movement breaks to keep your energy flowing", icon: "figure.walk")
                ],
                forYourSpirit: [
                    ActionItem(title: "Purpose Connection", description: "Remember why your focused work matters to you", icon: "heart.fill"),
                    ActionItem(title: "Progress Celebration", description: "Acknowledge and celebrate your focused efforts", icon: "checkmark.seal.fill"),
                    ActionItem(title: "Flow Protection", description: "Protect this focused state by minimizing distractions", icon: "shield.fill")
                ]
            ),
            affirmationForToday: "My focused attention is a powerful tool for creating the results I want."
        )
    }
    
    static func generateEnergeticReport() -> MoodAnalysisReport {
        return MoodAnalysisReport(
            primaryMood: "High Energy",
            emotionalFingerprint: ["Vibrant", "Dynamic", "Powerful", "Active", "Enthusiastic", "Alive"],
            whatThisMoodFeelsLike: "You're absolutely buzzing with energy right now! There's a powerful vitality flowing through you, and you feel like you could take on the world. This energetic state is your body and spirit working in perfect harmony - you're fully alive and ready for action.",
            possibleTriggers: [
                "Getting good sleep and taking care of your body",
                "Feeling excited about projects or activities",
                "Being physically active or spending time outdoors",
                "Feeling healthy and strong in your body",
                "Having positive interactions that energize you"
            ],
            pathForward: PathForward(
                forYourMind: [
                    ActionItem(title: "Energy Direction", description: "Choose how you want to channel this amazing energy", icon: "arrow.up.circle.fill"),
                    ActionItem(title: "Action Planning", description: "Make plans for activities that match your energy level", icon: "calendar.badge.plus"),
                    ActionItem(title: "Momentum Building", description: "Use this energy to start something you've been putting off", icon: "bolt.fill")
                ],
                forYourBody: [
                    ActionItem(title: "Physical Activity", description: "Engage in exercise or movement that feels energizing", icon: "figure.run"),
                    ActionItem(title: "Energy Expression", description: "Let your body express this vitality through movement", icon: "figure.dance"),
                    ActionItem(title: "Strength Building", description: "Use this energy for activities that build your strength", icon: "figure.strengthtraining.traditional")
                ],
                forYourSpirit: [
                    ActionItem(title: "Adventure Planning", description: "Plan something adventurous or exciting", icon: "map.fill"),
                    ActionItem(title: "Energy Sharing", description: "Share your positive energy with others around you", icon: "person.2.fill"),
                    ActionItem(title: "Goal Pursuit", description: "Make progress on goals that excite and energize you", icon: "target")
                ]
            ),
            affirmationForToday: "My energy is a gift that allows me to create, connect, and contribute."
        )
    }
    
    static func generateRelaxedReport() -> MoodAnalysisReport {
        return MoodAnalysisReport(
            primaryMood: "Peaceful Ease",
            emotionalFingerprint: ["Comfortable", "At Peace", "Unhurried", "Content", "Flowing", "Gentle"],
            whatThisMoodFeelsLike: "You're in a beautiful state of relaxation right now. There's no rush, no pressure - just a gentle, comfortable flow to your day. This relaxed energy allows you to be present, to breathe deeply, and to appreciate the simple pleasures of life. You're giving yourself the gift of ease.",
            possibleTriggers: [
                "Taking time for rest and self-care",
                "Being in a comfortable, peaceful environment",
                "Having completed important tasks or responsibilities",
                "Spending time in nature or quiet spaces",
                "Practicing mindfulness or meditation"
            ],
            pathForward: PathForward(
                forYourMind: [
                    ActionItem(title: "Present Moment", description: "Simply enjoy being present without needing to do anything", icon: "leaf.fill"),
                    ActionItem(title: "Gentle Reflection", description: "Reflect on what's going well in your life right now", icon: "heart.fill"),
                    ActionItem(title: "Peaceful Planning", description: "Think about how to maintain this sense of ease", icon: "cloud.fill")
                ],
                forYourBody: [
                    ActionItem(title: "Comfort Seeking", description: "Arrange your physical space for maximum comfort", icon: "house.fill"),
                    ActionItem(title: "Gentle Stretching", description: "Do some slow, gentle stretches that feel good", icon: "figure.flexibility"),
                    ActionItem(title: "Relaxation Ritual", description: "Engage in activities that deepen your relaxation", icon: "sparkles")
                ],
                forYourSpirit: [
                    ActionItem(title: "Simple Pleasures", description: "Enjoy simple activities that bring you joy", icon: "cup.and.saucer.fill"),
                    ActionItem(title: "Gratitude Practice", description: "Appreciate this moment of peace and relaxation", icon: "hands.sparkles.fill"),
                    ActionItem(title: "Peaceful Connection", description: "Connect gently with people who bring you peace", icon: "person.2.fill")
                ]
            ),
            affirmationForToday: "I deserve this peace and relaxation, and I embrace it fully."
        )
    }
    
    static func generateSocialReport() -> MoodAnalysisReport {
        return MoodAnalysisReport(
            primaryMood: "Connection Seeking",
            emotionalFingerprint: ["Outgoing", "Warm", "Engaging", "Friendly", "Open", "Collaborative"],
            whatThisMoodFeelsLike: "You're feeling drawn to connect with others right now. There's a warmth and openness in your spirit that wants to reach out, share experiences, and build meaningful connections. This social energy is your heart's way of seeking community, understanding, and the joy that comes from human connection.",
            possibleTriggers: [
                "Feeling grateful for the people in your life",
                "Having positive social interactions recently",
                "Wanting to share experiences or good news",
                "Feeling energized by being around others",
                "Seeking support, understanding, or collaboration"
            ],
            pathForward: PathForward(
                forYourMind: [
                    ActionItem(title: "Connection Planning", description: "Think about who you'd like to connect with and how", icon: "person.2.fill"),
                    ActionItem(title: "Conversation Starters", description: "Prepare some thoughtful questions or topics to share", icon: "message.fill"),
                    ActionItem(title: "Social Gratitude", description: "Reflect on the people who bring joy to your life", icon: "heart.fill")
                ],
                forYourBody: [
                    ActionItem(title: "Open Posture", description: "Practice open, welcoming body language", icon: "figure.arms.open"),
                    ActionItem(title: "Energy Preparation", description: "Do something that makes you feel confident and energized", icon: "sparkles"),
                    ActionItem(title: "Comfort Check", description: "Make sure you're physically comfortable for social interaction", icon: "checkmark.circle.fill")
                ],
                forYourSpirit: [
                    ActionItem(title: "Reach Out", description: "Contact someone you've been thinking about", icon: "phone.fill"),
                    ActionItem(title: "Social Activity", description: "Plan or join a social activity that sounds fun", icon: "calendar.badge.plus"),
                    ActionItem(title: "Community Building", description: "Look for ways to contribute to your community", icon: "building.2.fill")
                ]
            ),
            affirmationForToday: "My desire for connection enriches both my life and the lives of others."
        )
    }
    
    static func generateSeriousReport() -> MoodAnalysisReport {
        return MoodAnalysisReport(
            primaryMood: "Thoughtful Gravity",
            emotionalFingerprint: ["Contemplative", "Focused", "Responsible", "Mature", "Purposeful", "Grounded"],
            whatThisMoodFeelsLike: "You're in a thoughtful, serious space right now. There's a weight to your thoughts and a gravity to your perspective that shows you're taking life seriously and considering things deeply. This serious energy reflects your maturity, responsibility, and commitment to what matters most.",
            possibleTriggers: [
                "Dealing with important decisions or responsibilities",
                "Reflecting on significant life matters",
                "Feeling the weight of commitments or obligations",
                "Processing complex or challenging situations",
                "Being in a phase of personal growth or development"
            ],
            pathForward: PathForward(
                forYourMind: [
                    ActionItem(title: "Deep Thinking", description: "Give yourself time and space for serious contemplation", icon: "brain.head.profile"),
                    ActionItem(title: "Priority Clarification", description: "Identify what's most important and deserves your serious attention", icon: "list.number"),
                    ActionItem(title: "Wisdom Seeking", description: "Seek advice or perspectives from people you respect", icon: "person.fill.questionmark")
                ],
                forYourBody: [
                    ActionItem(title: "Grounding Activities", description: "Engage in activities that help you feel centered and stable", icon: "figure.mind.and.body"),
                    ActionItem(title: "Stress Management", description: "Take care of your body while handling serious matters", icon: "heart.fill"),
                    ActionItem(title: "Strength Building", description: "Do things that make you feel strong and capable", icon: "figure.strengthtraining.traditional")
                ],
                forYourSpirit: [
                    ActionItem(title: "Purpose Connection", description: "Connect with your deeper values and sense of purpose", icon: "target"),
                    ActionItem(title: "Responsibility Balance", description: "Balance your serious commitments with self-care", icon: "scale.3d"),
                    ActionItem(title: "Growth Mindset", description: "See challenges as opportunities for growth and learning", icon: "arrow.up.circle.fill")
                ]
            ),
            affirmationForToday: "I handle life's serious moments with wisdom, strength, and grace."
        )
    }
    
    static func generateAdventurousReport() -> MoodAnalysisReport {
        return MoodAnalysisReport(
            primaryMood: "Spirit of Adventure",
            emotionalFingerprint: ["Bold", "Curious", "Brave", "Exploratory", "Free", "Spontaneous"],
            whatThisMoodFeelsLike: "There's a wild, free spirit stirring within you right now! You're feeling brave and curious, ready to explore new territories and try new things. This adventurous energy is your soul's call to growth, discovery, and the excitement that comes from stepping outside your comfort zone.",
            possibleTriggers: [
                "Feeling ready for new experiences and challenges",
                "Being inspired by stories of adventure or exploration",
                "Feeling confident and capable of handling the unknown",
                "Having opportunities for travel or new experiences",
                "Feeling restless with routine and craving novelty"
            ],
            pathForward: PathForward(
                forYourMind: [
                    ActionItem(title: "Adventure Planning", description: "Research and plan an adventure, big or small", icon: "map.fill"),
                    ActionItem(title: "Comfort Zone Expansion", description: "Identify one way you can safely stretch your boundaries", icon: "arrow.up.right.circle.fill"),
                    ActionItem(title: "Curiosity Following", description: "Follow your curiosity about something new and interesting", icon: "magnifyingglass.circle.fill")
                ],
                forYourBody: [
                    ActionItem(title: "Physical Adventure", description: "Try a new physical activity or outdoor adventure", icon: "figure.hiking"),
                    ActionItem(title: "Movement Exploration", description: "Move your body in new and adventurous ways", icon: "figure.dance"),
                    ActionItem(title: "Sensory Adventure", description: "Engage your senses in new experiences", icon: "eye.fill")
                ],
                forYourSpirit: [
                    ActionItem(title: "New Experience", description: "Try something you've never done before", icon: "sparkles"),
                    ActionItem(title: "Exploration Journey", description: "Explore a new place, even if it's just in your neighborhood", icon: "location.fill"),
                    ActionItem(title: "Adventure Sharing", description: "Share your adventurous spirit with others", icon: "person.2.fill")
                ]
            ),
            affirmationForToday: "I embrace adventure and trust myself to navigate new experiences with courage."
        )
    }
}