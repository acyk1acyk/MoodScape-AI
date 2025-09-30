import SwiftUI

struct MoodAnalysisDetailView: View {
    let detectedMood: String
    let drawingPaths: [DrawingPath]
    let analysisProfile: EmotionalProfile
    @Environment(\.dismiss) private var dismiss
    
    private var report: MoodAnalysisReport {
        MoodAnalysisReportGenerator.generateReport(for: detectedMood)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header with Primary Mood
                    VStack(spacing: 16) {
                        Image(systemName: getMoodIcon(for: detectedMood))
                            .font(.system(size: 60))
                            .foregroundColor(getMoodColor(for: detectedMood))
                        
                        Text(report.primaryMood)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(getMoodColor(for: detectedMood))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top)
                    
                    // Emotional Fingerprint
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Your Emotional Fingerprint", icon: "hand.point.up.braille.fill")
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 8) {
                            ForEach(report.emotionalFingerprint, id: \.self) { emotion in
                                Text(emotion)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(getMoodColor(for: detectedMood).opacity(0.1))
                                    .foregroundColor(getMoodColor(for: detectedMood))
                                    .cornerRadius(12)
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // What This Mood Feels Like
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "What This Mood Feels Like", icon: "heart.text.square.fill")
                        
                        Text(report.whatThisMoodFeelsLike)
                            .font(.body)
                            .lineSpacing(4)
                            .foregroundColor(.primary)
                    }
                    .padding(.horizontal)
                    
                    // Possible Triggers
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Possible Triggers", icon: "lightbulb.fill")
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("This feeling can sometimes surface when...")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .italic()
                            
                            ForEach(report.possibleTriggers, id: \.self) { trigger in
                                HStack(alignment: .top, spacing: 8) {
                                    Circle()
                                        .fill(getMoodColor(for: detectedMood))
                                        .frame(width: 6, height: 6)
                                        .padding(.top, 6)
                                    
                                    Text(trigger)
                                        .font(.body)
                                        .foregroundColor(.primary)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // A Path Forward
                    VStack(alignment: .leading, spacing: 20) {
                        SectionHeader(title: "A Path Forward: Suggested Actions", icon: "arrow.forward.circle.fill")
                        
                        // For Your Mind
                        ActionCategoryView(
                            title: "For Your Mind",
                            icon: "brain.head.profile",
                            actions: report.pathForward.forYourMind,
                            color: getMoodColor(for: detectedMood)
                        )
                        
                        // For Your Body
                        ActionCategoryView(
                            title: "For Your Body",
                            icon: "figure.mind.and.body",
                            actions: report.pathForward.forYourBody,
                            color: getMoodColor(for: detectedMood)
                        )
                        
                        // For Your Spirit
                        ActionCategoryView(
                            title: "For Your Spirit",
                            icon: "sparkles",
                            actions: report.pathForward.forYourSpirit,
                            color: getMoodColor(for: detectedMood)
                        )
                    }
                    .padding(.horizontal)
                    
                    // Affirmation for Today
                    VStack(spacing: 16) {
                        SectionHeader(title: "An Affirmation for Today", icon: "quote.bubble.fill")
                        
                        Text(report.affirmationForToday)
                            .font(.title2)
                            .fontWeight(.semibold)
                            .multilineTextAlignment(.center)
                            .foregroundColor(getMoodColor(for: detectedMood))
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(getMoodColor(for: detectedMood).opacity(0.1))
                                    .stroke(getMoodColor(for: detectedMood).opacity(0.3), lineWidth: 1)
                            )
                    }
                    .padding(.horizontal)
                    
                    Spacer(minLength: 50)
                }
            }
            .navigationTitle("Your Mood Journey")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    // Helper methods
    private func getMoodIcon(for mood: String) -> String {
        switch mood.lowercased() {
        case "angry": return "bolt.horizontal.fill"
        case "stressed": return "wind"
        case "sad": return "cloud.drizzle.fill"
        case "excited": return "bolt.fill"
        case "romantic": return "heart.fill"
        case "adventurous": return "mountain.2.fill"
        case "creative": return "paintbrush.pointed.fill"
        case "serious": return "exclamationmark.triangle.fill"
        case "social": return "person.2.fill"
        case "relaxed": return "leaf.fill"
        case "focused": return "target"
        case "energetic": return "bolt.circle.fill"
        case "happy": return "sun.max.fill"
        case "calm": return "water.waves"
        default: return "face.dashed.fill"
        }
    }
    
    private func getMoodColor(for mood: String) -> Color {
        switch mood.lowercased() {
        case "angry": return .red
        case "stressed": return .orange
        case "sad": return .blue
        case "excited": return .yellow
        case "romantic": return .pink
        case "adventurous": return .green
        case "creative": return .purple
        case "serious": return .gray
        case "social": return .cyan
        case "relaxed": return .mint
        case "focused": return .indigo
        case "energetic": return .orange
        case "happy": return .yellow
        case "calm": return .teal
        default: return .gray
        }
    }
    
    private func getMoodDescription(for mood: String) -> String {
        switch mood.lowercased() {
        case "angry": return "Your drawing shows intense, sharp strokes suggesting strong emotions and energy."
        case "stressed": return "The patterns indicate tension and rapid, varied movements reflecting stress."
        case "sad": return "Cool colors and gentle strokes suggest a melancholic or contemplative state."
        case "excited": return "Energetic strokes and bright elements show enthusiasm and high energy."
        case "romantic": return "Soft curves and balanced composition indicate tender, loving feelings."
        case "adventurous": return "Dynamic patterns and varied elements suggest a desire for exploration."
        case "creative": return "Complex patterns and diverse elements show artistic expression and imagination."
        case "serious": return "Controlled, deliberate strokes indicate focus and determination."
        case "social": return "Balanced, harmonious elements suggest connection and community feelings."
        case "relaxed": return "Flowing, consistent strokes indicate a peaceful and calm state of mind."
        case "focused": return "Precise, controlled patterns show concentration and mental clarity."
        case "energetic": return "Bold, dynamic strokes reflect high energy and vitality."
        case "happy": return "Bright, flowing elements and rounded shapes indicate joy and positivity."
        case "calm": return "Gentle, balanced strokes suggest inner peace and tranquility."
        default: return "Your drawing reflects a unique emotional state with mixed characteristics."
        }
    }
}

// MARK: - Supporting Views

struct SectionHeader: View {
    let title: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.teal)
                .font(.title2)
            
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
            
            Spacer()
        }
    }
}

struct ActionCategoryView: View {
    let title: String
    let icon: String
    let actions: [ActionItem]
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title3)
                
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(color)
            }
            
            VStack(spacing: 8) {
                ForEach(actions.indices, id: \.self) { index in
                    ActionItemView(action: actions[index], color: color)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.05))
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
    }
}

struct ActionItemView: View {
    let action: ActionItem
    let color: Color
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: action.icon)
                .foregroundColor(color)
                .font(.body)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(action.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                Text(action.description)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(nil)
            }
            
            Spacer()
        }
    }
}



// MARK: - Extensions for String Descriptions

extension ObjectType {
    var description: String {
        switch self {
        case .face: return "Face"
        case .flower: return "Flower"
        case .landscape: return "Landscape"
        case .house: return "House"
        case .animal: return "Animal"
        case .abstract: return "Abstract"
        }
    }
}

extension SceneType {
    var description: String {
        switch self {
        case .portrait: return "Portrait"
        case .nature: return "Nature"
        case .landscape: return "Landscape"
        case .stillLife: return "Still Life"
        case .abstract: return "Abstract"
        case .unknown: return "Unknown"
        }
    }
}

extension EnergyLevel {
    var description: String {
        switch self {
        case .veryLow: return "Very Low"
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        case .veryHigh: return "Very High"
        }
    }
}

extension GeometricShape {
    var description: String {
        switch self {
        case .circle: return "Circle"
        case .square: return "Square"
        case .triangle: return "Triangle"
        case .line: return "Line"
        }
    }
}

extension OrganicShape {
    var description: String {
        switch self {
        case .wave: return "Wave"
        case .blob: return "Blob"
        case .spiral: return "Spiral"
        case .freeform: return "Freeform"
        }
    }
}

#Preview {
    MoodAnalysisDetailView(
        detectedMood: "sad",
        drawingPaths: [],
        analysisProfile: EmotionalProfile(
            colorPsychology: ColorPsychologyAnalysis(
                averageWarmth: 0.3,
                averageSaturation: 0.4,
                averageBrightness: 0.5,
                dominantEmotion: .melancholic,
                colorDiversity: 0.3,
                hasHighContrast: false
            ),
            strokeCharacteristics: StrokeCharacteristicsAnalysis(
                averageAngularity: 0.2,
                averageSmoothness: 0.8,
                averagePressure: 0.4,
                strokeVariability: 0.3,
                hasSharpEdges: false,
                hasFlowingLines: true
            ),
            densityAndSpeed: DensityAndSpeedAnalysis(
                strokeDensity: 5.0,
                estimatedSpeed: 0.8,
                rhythmVariability: 0.2,
                isHighEnergy: false,
                isDeliberate: true,
                isImpulsive: false
            ),
            spatialPatterns: SpatialPatternAnalysis(
                coverage: 0.4,
                isConcentrated: true,
                isScattered: false,
                hasSymmetry: false,
                centerFocus: true
            ),
            energySignature: EnergySignatureAnalysis(
                overallIntensity: 0.8,
                volatility: 0.3,
                persistence: 0.9,
                energyLevel: .low
            ),
            curveCharacteristics: CurveCharacteristicsAnalysis(
                averageCurvature: 0.6,
                smoothnessIndex: 0.8,
                directionalChanges: 0.2,
                jaggednessFactor: 0.1,
                flowConsistency: 0.9,
                hasErraticMovement: false,
                hasFlowingMovement: true
            ),
            shapePatterns: ShapePatternAnalysis(
                geometricShapes: [],
                organicShapes: [.wave, .blob],
                dominantGeometric: nil,
                dominantOrganic: .wave,
                shapeComplexity: 0.3,
                symmetryScore: 0.4,
                hasAngularShapes: false,
                hasRoundedShapes: true,
                hasSymmetricComposition: false
            ),
            drawingPatterns: DrawingPatternAnalysis(
                recognizedObjects: [],
                sceneType: .abstract,
                patternComplexity: 0.3,
                abstractionLevel: 0.6,
                hasRepetitivePatterns: false,
                hasNaturalElements: true,
                hasHumanElements: false,
                hasAbstractElements: true
            )
        )
    )
}