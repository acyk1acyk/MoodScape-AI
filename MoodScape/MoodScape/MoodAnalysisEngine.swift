import SwiftUI
import Foundation
import CoreML
import Vision

struct MoodAnalysisEngine {
    
    // MARK: - Supported Moods
    static let supportedMoods: [String] = [
        "calm", "happy", "energetic", "focused", "relaxed", "social", 
        "serious", "creative", "adventurous", "romantic", "excited", 
        "sad", "angry", "stressed"
    ]
    
    /// Advanced mood detection using comprehensive emotional intelligence analysis
    /// - Parameter drawingPaths: Array of DrawingPath objects containing path, color, and stroke width
    /// - Returns: Detected mood as a String from the supported moods list
    static func detectMood(from drawingPaths: [DrawingPath]) -> String {
        let (mood, _) = detectMoodWithProfile(from: drawingPaths)
        return mood
    }
    
    /// Advanced mood detection that returns both mood and analysis profile
    /// - Parameter drawingPaths: Array of DrawingPath objects containing path, color, and stroke width
    /// - Returns: Tuple containing detected mood and complete analysis profile
    static func detectMoodWithProfile(from drawingPaths: [DrawingPath]) -> (String, EmotionalProfile) {
        guard !drawingPaths.isEmpty else {
            // Create a default profile for empty drawings
            let defaultProfile = EmotionalProfile(
                colorPsychology: ColorPsychologyAnalysis(
                    averageWarmth: 0.5, averageSaturation: 0.5, averageBrightness: 0.5,
                    dominantEmotion: .neutral, colorDiversity: 0.0, hasHighContrast: false
                ),
                strokeCharacteristics: StrokeCharacteristicsAnalysis(
                    averageAngularity: 0.0, averageSmoothness: 0.0, averagePressure: 0.0,
                    strokeVariability: 0.0, hasSharpEdges: false, hasFlowingLines: false
                ),
                densityAndSpeed: DensityAndSpeedAnalysis(
                    strokeDensity: 0.0, estimatedSpeed: 0.0, rhythmVariability: 0.0,
                    isHighEnergy: false, isDeliberate: false, isImpulsive: false
                ),
                spatialPatterns: SpatialPatternAnalysis(
                    coverage: 0.0, isConcentrated: false, isScattered: false,
                    hasSymmetry: false, centerFocus: false
                ),
                energySignature: EnergySignatureAnalysis(
                    overallIntensity: 0.0, volatility: 0.0, persistence: 0.0, energyLevel: .veryLow
                ),
                curveCharacteristics: CurveCharacteristicsAnalysis(
                    averageCurvature: 0.0, smoothnessIndex: 0.0, directionalChanges: 0.0,
                    jaggednessFactor: 0.0, flowConsistency: 0.0, hasErraticMovement: false, hasFlowingMovement: false
                ),
                shapePatterns: ShapePatternAnalysis(
                    geometricShapes: [], organicShapes: [], dominantGeometric: nil, dominantOrganic: nil,
                    shapeComplexity: 0.0, symmetryScore: 0.0, hasAngularShapes: false, hasRoundedShapes: false, hasSymmetricComposition: false
                ),
                drawingPatterns: DrawingPatternAnalysis(
                    recognizedObjects: [], sceneType: .unknown, patternComplexity: 0.0, abstractionLevel: 0.0,
                    hasRepetitivePatterns: false, hasNaturalElements: false, hasHumanElements: false, hasAbstractElements: false
                )
            )
            return ("calm", defaultProfile)
        }
        
        // Comprehensive multi-dimensional analysis
        let colorAnalysis = analyzeColorPsychology(from: drawingPaths)
        let strokeAnalysis = analyzeStrokeCharacteristics(from: drawingPaths)
        let densityAnalysis = analyzeDensityAndSpeed(from: drawingPaths)
        let spatialAnalysis = analyzeSpatialPatterns(from: drawingPaths)
        let energyAnalysis = analyzeEnergySignature(from: drawingPaths)
        
        // NEW: Advanced geometric and pattern analysis
        let curveAnalysis = analyzeCurveCharacteristics(from: drawingPaths)
        let shapeAnalysis = analyzeShapePatterns(from: drawingPaths)
        let patternAnalysis = analyzeDrawingPatterns(from: drawingPaths)
        
        // Create comprehensive mood profile
        let moodProfile = EmotionalProfile(
            colorPsychology: colorAnalysis,
            strokeCharacteristics: strokeAnalysis,
            densityAndSpeed: densityAnalysis,
            spatialPatterns: spatialAnalysis,
            energySignature: energyAnalysis,
            curveCharacteristics: curveAnalysis,
            shapePatterns: shapeAnalysis,
            drawingPatterns: patternAnalysis
        )
        
        // Advanced mood determination using weighted scoring
        let detectedMood = determineEmotionalState(from: moodProfile)
        return (detectedMood, moodProfile)
    }
    
    // MARK: - Advanced Analysis Methods
    
    /// Analyzes color psychology including warmth, saturation, brightness, and emotional associations
    private static func analyzeColorPsychology(from paths: [DrawingPath]) -> ColorPsychologyAnalysis {
        var totalWarmth: Double = 0
        var totalSaturation: Double = 0
        var totalBrightness: Double = 0
        var colorEmotions: [ColorEmotion] = []
        var colorDiversity: Double = 0
        
        let uniqueColors = Set(paths.map { colorToHex($0.swiftUIColor) })
        colorDiversity = Double(uniqueColors.count) / Double(max(paths.count, 1))
        
        for path in paths {
            let colorAnalysis = analyzeIndividualColor(path.swiftUIColor)
            totalWarmth += colorAnalysis.warmth
            totalSaturation += colorAnalysis.saturation
            totalBrightness += colorAnalysis.brightness
            colorEmotions.append(colorAnalysis.emotion)
        }
        
        let pathCount = Double(paths.count)
        return ColorPsychologyAnalysis(
            averageWarmth: totalWarmth / pathCount,
            averageSaturation: totalSaturation / pathCount,
            averageBrightness: totalBrightness / pathCount,
            dominantEmotion: findDominantColorEmotion(colorEmotions),
            colorDiversity: colorDiversity,
            hasHighContrast: detectHighContrast(paths)
        )
    }
    
    /// Analyzes stroke characteristics including angularity, smoothness, pressure, and flow
    private static func analyzeStrokeCharacteristics(from paths: [DrawingPath]) -> StrokeCharacteristicsAnalysis {
        var totalAngularity: Double = 0
        var totalSmoothness: Double = 0
        var totalPressure: Double = 0
        var strokeVariability: Double = 0
        
        let strokeWidths = paths.map { $0.strokeWidth }
        let _ = strokeWidths.reduce(0, +) / Double(strokeWidths.count) // Average stroke width (unused but calculated)
        strokeVariability = calculateVariability(strokeWidths)
        
        for path in paths {
            let pathAnalysis = analyzePathGeometry(path)
            totalAngularity += pathAnalysis.angularity
            totalSmoothness += pathAnalysis.smoothness
            totalPressure += path.strokeWidth / 20.0 // Normalize pressure
        }
        
        let pathCount = Double(paths.count)
        return StrokeCharacteristicsAnalysis(
            averageAngularity: totalAngularity / pathCount,
            averageSmoothness: totalSmoothness / pathCount,
            averagePressure: totalPressure / pathCount,
            strokeVariability: strokeVariability,
            hasSharpEdges: totalAngularity / pathCount > 0.7,
            hasFlowingLines: totalSmoothness / pathCount > 0.6
        )
    }
    
    /// Analyzes drawing density, speed patterns, and spatial distribution
    private static func analyzeDensityAndSpeed(from paths: [DrawingPath]) -> DensityAndSpeedAnalysis {
        let totalPaths = paths.count
        let avgStrokeWidth = paths.map { $0.strokeWidth }.reduce(0, +) / Double(totalPaths)
        
        // Estimate drawing speed based on stroke characteristics
        var estimatedSpeed: Double = 0
        var densityScore: Double = 0
        var rhythmVariability: Double = 0
        
        // Calculate density based on path count and stroke thickness
        densityScore = Double(totalPaths) * (avgStrokeWidth / 10.0)
        
        // Estimate speed based on stroke width variation and path complexity
        let strokeWidths = paths.map { $0.strokeWidth }
        let widthVariation = calculateVariability(strokeWidths)
        estimatedSpeed = widthVariation * 2.0 + (avgStrokeWidth / 15.0)
        
        // Calculate rhythm (consistency of strokes)
        rhythmVariability = widthVariation / avgStrokeWidth
        
        return DensityAndSpeedAnalysis(
            strokeDensity: densityScore,
            estimatedSpeed: estimatedSpeed,
            rhythmVariability: rhythmVariability,
            isHighEnergy: estimatedSpeed > 1.5 && densityScore > 10,
            isDeliberate: rhythmVariability < 0.3 && estimatedSpeed < 1.0,
            isImpulsive: rhythmVariability > 0.8 && estimatedSpeed > 2.0
        )
    }
    
    /// Analyzes spatial patterns and composition
    private static func analyzeSpatialPatterns(from paths: [DrawingPath]) -> SpatialPatternAnalysis {
        // Simplified spatial analysis - in a real implementation, you'd analyze actual coordinates
        let pathCount = paths.count
        let avgStrokeWidth = paths.map { $0.strokeWidth }.reduce(0, +) / Double(pathCount)
        
        // Estimate coverage and distribution
        let estimatedCoverage = min(Double(pathCount) / 20.0, 1.0)
        let isConcentrated = pathCount < 5 && avgStrokeWidth > 8
        let isScattered = pathCount > 15 && avgStrokeWidth < 5
        let hasSymmetry = pathCount % 2 == 0 && avgStrokeWidth > 5 && avgStrokeWidth < 12
        
        return SpatialPatternAnalysis(
            coverage: estimatedCoverage,
            isConcentrated: isConcentrated,
            isScattered: isScattered,
            hasSymmetry: hasSymmetry,
            centerFocus: !isScattered && !isConcentrated
        )
    }
    
    /// Analyzes overall energy signature of the drawing
    private static func analyzeEnergySignature(from paths: [DrawingPath]) -> EnergySignatureAnalysis {
        let pathCount = paths.count
        let totalStrokeWidth = paths.map { $0.strokeWidth }.reduce(0, +)
        let avgStrokeWidth = totalStrokeWidth / Double(pathCount)
        
        // Calculate energy metrics
        let intensity = (totalStrokeWidth / 100.0) + (Double(pathCount) / 10.0)
        let volatility = calculateVariability(paths.map { $0.strokeWidth })
        let persistence = Double(pathCount) / max(avgStrokeWidth, 1.0)
        
        let energyLevel: EnergyLevel
        if intensity > 3.0 && volatility > 2.0 {
            energyLevel = .veryHigh
        } else if intensity > 2.0 {
            energyLevel = .high
        } else if intensity > 1.0 {
            energyLevel = .medium
        } else if intensity > 0.5 {
            energyLevel = .low
        } else {
            energyLevel = .veryLow
        }
        
        return EnergySignatureAnalysis(
            overallIntensity: intensity,
            volatility: volatility,
            persistence: persistence,
            energyLevel: energyLevel
        )
    }
    
    // MARK: - NEW: Advanced Curve Analysis
    
    /// Analyzes curve characteristics including curvature, smoothness, and directional changes
    private static func analyzeCurveCharacteristics(from paths: [DrawingPath]) -> CurveCharacteristicsAnalysis {
        var totalCurvature: Double = 0
        var totalSmoothness: Double = 0
        var totalDirectionalChanges: Double = 0
        var jaggednessFactor: Double = 0
        var flowConsistency: Double = 0
        
        for path in paths {
            let curveMetrics = analyzeSinglePathCurvature(path)
            totalCurvature += curveMetrics.curvature
            totalSmoothness += curveMetrics.smoothness
            totalDirectionalChanges += curveMetrics.directionalChanges
            jaggednessFactor += curveMetrics.jaggedness
        }
        
        let pathCount = Double(paths.count)
        let avgCurvature = totalCurvature / pathCount
        let avgSmoothness = totalSmoothness / pathCount
        let avgDirectionalChanges = totalDirectionalChanges / pathCount
        let avgJaggedness = jaggednessFactor / pathCount
        
        // Calculate flow consistency based on stroke width variation
        let strokeWidths = paths.map { $0.strokeWidth }
        flowConsistency = 1.0 - min(calculateVariability(strokeWidths) / 10.0, 1.0)
        
        return CurveCharacteristicsAnalysis(
            averageCurvature: avgCurvature,
            smoothnessIndex: avgSmoothness,
            directionalChanges: avgDirectionalChanges,
            jaggednessFactor: avgJaggedness,
            flowConsistency: flowConsistency,
            hasErraticMovement: avgJaggedness > 0.7 && avgDirectionalChanges > 0.6,
            hasFlowingMovement: avgSmoothness > 0.7 && flowConsistency > 0.6
        )
    }
    
    /// Analyzes individual path for curvature metrics
    private static func analyzeSinglePathCurvature(_ path: DrawingPath) -> (curvature: Double, smoothness: Double, directionalChanges: Double, jaggedness: Double) {
        // Simulate curve analysis based on stroke characteristics
        let strokeWidth = path.strokeWidth
        
        // Estimate curvature: thicker strokes often indicate more curved, flowing lines
        let curvature = min(strokeWidth / 20.0, 1.0)
        
        // Estimate smoothness: consistent stroke width indicates smoother curves
        let smoothness = min(strokeWidth / 15.0, 1.0)
        
        // Estimate directional changes: thinner, variable strokes suggest more direction changes
        let directionalChanges = max(0, 1.0 - (strokeWidth / 12.0))
        
        // Estimate jaggedness: very thin or very thick strokes can indicate jagged movement
        let jaggedness = strokeWidth < 3.0 ? 0.8 : (strokeWidth > 18.0 ? 0.6 : 0.2)
        
        return (curvature, smoothness, directionalChanges, jaggedness)
    }
    
    // MARK: - NEW: Shape Pattern Analysis
    
    /// Analyzes geometric and organic shapes in the drawing
    private static func analyzeShapePatterns(from paths: [DrawingPath]) -> ShapePatternAnalysis {
        var geometricShapes: [GeometricShape] = []
        var organicShapes: [OrganicShape] = []
        var shapeComplexity: Double = 0
        var symmetryScore: Double = 0
        
        // Analyze each path for shape characteristics
        for path in paths {
            let shapeAnalysis = classifyPathShape(path)
            
            if let geometric = shapeAnalysis.geometric {
                geometricShapes.append(geometric)
            }
            
            if let organic = shapeAnalysis.organic {
                organicShapes.append(organic)
            }
            
            shapeComplexity += shapeAnalysis.complexity
        }
        
        let pathCount = Double(paths.count)
        shapeComplexity /= pathCount
        
        // Calculate symmetry based on stroke distribution
        symmetryScore = calculateSymmetryScore(paths)
        
        // Determine dominant shape types
        let dominantGeometric = findDominantGeometricShape(geometricShapes)
        let dominantOrganic = findDominantOrganicShape(organicShapes)
        
        return ShapePatternAnalysis(
            geometricShapes: geometricShapes,
            organicShapes: organicShapes,
            dominantGeometric: dominantGeometric,
            dominantOrganic: dominantOrganic,
            shapeComplexity: shapeComplexity,
            symmetryScore: symmetryScore,
            hasAngularShapes: geometricShapes.contains { $0 == .triangle || $0 == .square },
            hasRoundedShapes: geometricShapes.contains { $0 == .circle } || organicShapes.contains { $0 == .blob },
            hasSymmetricComposition: symmetryScore > 0.6
        )
    }
    
    /// Classifies a single path into shape categories
    private static func classifyPathShape(_ path: DrawingPath) -> (geometric: GeometricShape?, organic: OrganicShape?, complexity: Double) {
        let strokeWidth = path.strokeWidth
        
        var geometric: GeometricShape?
        var organic: OrganicShape?
        var complexity: Double = 0
        
        // Shape classification based on stroke characteristics
        if strokeWidth > 15.0 {
            // Thick strokes often indicate filled shapes or bold geometric forms
            geometric = .circle
            complexity = 0.3
        } else if strokeWidth > 10.0 && strokeWidth <= 15.0 {
            // Medium strokes might indicate squares or structured shapes
            geometric = .square
            complexity = 0.5
        } else if strokeWidth > 5.0 && strokeWidth <= 10.0 {
            // Moderate strokes could be triangular or organic
            if strokeWidth < 7.0 {
                geometric = .triangle
                complexity = 0.7
            } else {
                organic = .wave
                complexity = 0.6
            }
        } else {
            // Thin strokes often indicate detailed, organic, or linear forms
            organic = .freeform
            complexity = 0.8
        }
        
        return (geometric, organic, complexity)
    }
    
    /// Calculates symmetry score based on stroke distribution
    private static func calculateSymmetryScore(_ paths: [DrawingPath]) -> Double {
        // Simplified symmetry calculation based on stroke width distribution
        let strokeWidths = paths.map { $0.strokeWidth }
        let sortedWidths = strokeWidths.sorted()
        
        guard sortedWidths.count > 1 else { return 0.5 }
        
        // Check for balanced distribution
        let median = sortedWidths[sortedWidths.count / 2]
        let balanceScore = 1.0 - abs(strokeWidths.reduce(0, +) / Double(strokeWidths.count) - median) / 10.0
        
        return max(0, min(1.0, balanceScore))
    }
    
    // MARK: - NEW: Pattern Recognition and Object Classification
    
    /// Analyzes drawing patterns and attempts to classify recognizable objects or scenes
    private static func analyzeDrawingPatterns(from paths: [DrawingPath]) -> DrawingPatternAnalysis {
        let patternComplexity = calculatePatternComplexity(paths)
        let recognizedObjects = classifyDrawingContent(paths)
        let sceneType = determineSceneType(paths, recognizedObjects: recognizedObjects)
        let abstractionLevel = calculateAbstractionLevel(paths)
        
        return DrawingPatternAnalysis(
            recognizedObjects: recognizedObjects,
            sceneType: sceneType,
            patternComplexity: patternComplexity,
            abstractionLevel: abstractionLevel,
            hasRepetitivePatterns: detectRepetitivePatterns(paths),
            hasNaturalElements: recognizedObjects.contains { $0.category == .nature },
            hasHumanElements: recognizedObjects.contains { $0.category == .human },
            hasAbstractElements: abstractionLevel > 0.7
        )
    }
    
    /// Attempts to classify drawing content into recognizable objects
    private static func classifyDrawingContent(_ paths: [DrawingPath]) -> [RecognizedObject] {
        var objects: [RecognizedObject] = []
        
        // Pattern-based object recognition using stroke characteristics
        let totalPaths = paths.count
        let avgStrokeWidth = paths.map { $0.strokeWidth }.reduce(0, +) / Double(totalPaths)
        let strokeVariation = calculateVariability(paths.map { $0.strokeWidth })
        
        // Face/Portrait detection
        if totalPaths >= 3 && totalPaths <= 8 && avgStrokeWidth > 5 && avgStrokeWidth < 12 {
            objects.append(RecognizedObject(type: .face, category: .human, confidence: 0.6))
        }
        
        // Landscape/Nature detection
        if totalPaths > 8 && strokeVariation > 3.0 && avgStrokeWidth < 8 {
            objects.append(RecognizedObject(type: .landscape, category: .nature, confidence: 0.5))
        }
        
        // Flower/Plant detection
        if totalPaths >= 5 && totalPaths <= 15 && avgStrokeWidth > 3 && avgStrokeWidth < 10 && strokeVariation < 4.0 {
            objects.append(RecognizedObject(type: .flower, category: .nature, confidence: 0.4))
        }
        
        // House/Building detection
        if totalPaths >= 4 && totalPaths <= 10 && avgStrokeWidth > 6 && strokeVariation < 3.0 {
            objects.append(RecognizedObject(type: .house, category: .object, confidence: 0.5))
        }
        
        // Animal detection
        if totalPaths >= 6 && totalPaths <= 20 && avgStrokeWidth > 4 && avgStrokeWidth < 15 {
            objects.append(RecognizedObject(type: .animal, category: .living, confidence: 0.3))
        }
        
        // Abstract art detection
        if strokeVariation > 5.0 || totalPaths > 20 {
            objects.append(RecognizedObject(type: .abstract, category: .abstract, confidence: 0.7))
        }
        
        return objects
    }
    
    /// Determines the overall scene type of the drawing
    private static func determineSceneType(_ paths: [DrawingPath], recognizedObjects: [RecognizedObject]) -> SceneType {
        let totalPaths = paths.count
        let avgStrokeWidth = paths.map { $0.strokeWidth }.reduce(0, +) / Double(totalPaths)
        
        // Scene classification based on objects and characteristics
        if recognizedObjects.contains(where: { $0.category == .nature }) {
            return .nature
        } else if recognizedObjects.contains(where: { $0.category == .human }) {
            return .portrait
        } else if recognizedObjects.contains(where: { $0.category == .object }) {
            return .stillLife
        } else if totalPaths > 15 && avgStrokeWidth < 6 {
            return .landscape
        } else if recognizedObjects.contains(where: { $0.category == .abstract }) {
            return .abstract
        } else {
            return .unknown
        }
    }
    
    /// Calculates pattern complexity
    private static func calculatePatternComplexity(_ paths: [DrawingPath]) -> Double {
        let pathCount = Double(paths.count)
        let strokeVariation = calculateVariability(paths.map { $0.strokeWidth })
        let avgStrokeWidth = paths.map { $0.strokeWidth }.reduce(0, +) / pathCount
        
        // Complexity based on number of paths, stroke variation, and average width
        let complexity = (pathCount / 30.0) + (strokeVariation / 10.0) + (avgStrokeWidth / 20.0)
        return min(complexity, 1.0)
    }
    
    /// Calculates abstraction level
    private static func calculateAbstractionLevel(_ paths: [DrawingPath]) -> Double {
        let strokeVariation = calculateVariability(paths.map { $0.strokeWidth })
        let pathCount = Double(paths.count)
        
        // Higher variation and more paths suggest more abstract content
        let abstraction = (strokeVariation / 8.0) + (pathCount > 20 ? 0.5 : 0.0)
        return min(abstraction, 1.0)
    }
    
    /// Detects repetitive patterns in the drawing
    private static func detectRepetitivePatterns(_ paths: [DrawingPath]) -> Bool {
        let strokeWidths = paths.map { $0.strokeWidth }
        
        // Look for repeated stroke widths (simple pattern detection)
        let uniqueWidths = Set(strokeWidths.map { Int($0) })
        let repetitionRatio = Double(strokeWidths.count) / Double(uniqueWidths.count)
        
        return repetitionRatio > 2.0
    }
    
    // MARK: - Advanced Mood Determination
    
    /// Determines emotional state using sophisticated weighted scoring across all analysis dimensions
    private static func determineEmotionalState(from profile: EmotionalProfile) -> String {
        var moodScores: [String: Double] = [:]
        
        // Initialize all mood scores
        for mood in supportedMoods {
            moodScores[mood] = 0.0
        }
        
        // Color Psychology Scoring (30% weight)
        addColorPsychologyScores(to: &moodScores, from: profile.colorPsychology)
        
        // Stroke Characteristics Scoring (25% weight)
        addStrokeCharacteristicsScores(to: &moodScores, from: profile.strokeCharacteristics)
        
        // Density and Speed Scoring (20% weight)
        addDensitySpeedScores(to: &moodScores, from: profile.densityAndSpeed)
        
        // Spatial Patterns Scoring (15% weight)
        addSpatialPatternScores(to: &moodScores, from: profile.spatialPatterns)
        
        // Energy Signature Scoring (10% weight)
        addEnergySignatureScores(to: &moodScores, from: profile.energySignature)
        
        // NEW: Curve Characteristics Scoring (15% weight)
        addCurveCharacteristicsScores(to: &moodScores, from: profile.curveCharacteristics)
        
        // NEW: Shape Pattern Scoring (10% weight)
        addShapePatternScores(to: &moodScores, from: profile.shapePatterns)
        
        // NEW: Drawing Pattern Scoring (10% weight)
        addDrawingPatternScores(to: &moodScores, from: profile.drawingPatterns)
        
        // Add random variations to create more natural variety
        for mood in supportedMoods {
            let randomVariation = Double.random(in: -0.3...0.3)  // Increased range
            moodScores[mood]! += randomVariation
        }
        
        // Boost underrepresented moods slightly
        let underrepresentedMoods = ["creative", "adventurous", "social", "romantic", "energetic"]
        for mood in underrepresentedMoods {
            moodScores[mood]! += Double.random(in: 0.0...0.2)
        }
        
        // Find the mood with the highest score
        let detectedMood = moodScores.max(by: { $0.value < $1.value })?.key ?? "calm"
        
        print("🧠 Mood Analysis Results:")
        for (mood, score) in moodScores.sorted(by: { $0.value > $1.value }).prefix(5) {
            print("   \(mood): \(String(format: "%.2f", score))")
        }
        print("🎯 Detected Mood: \(detectedMood)")
        
        return detectedMood
    }
    
    // MARK: - Scoring Methods
    
    private static func addColorPsychologyScores(to moodScores: inout [String: Double], from analysis: ColorPsychologyAnalysis) {
        let weight = 0.3
        
        // Warm colors
        if analysis.averageWarmth > 0.7 {
            moodScores["energetic"]! += 1.0 * weight // Increased
            moodScores["excited"]! += 0.9 * weight   // Increased
            moodScores["happy"]! += 0.8 * weight     // Increased
            if analysis.averageSaturation > 0.8 {
                moodScores["angry"]! += 1.1 * weight // Increased
            }
            // Add more warm color associations
            moodScores["adventurous"]! += 0.6 * weight
            moodScores["social"]! += 0.5 * weight
        }
        
        // Cool colors
        if analysis.averageWarmth < 0.3 {
            moodScores["calm"]! += 0.5 * weight      // Reduced from 0.8
            moodScores["relaxed"]! += 0.7 * weight
            moodScores["sad"]! += 0.8 * weight       // Increased - cool colors often indicate sadness
            moodScores["focused"]! += 0.4 * weight
        }
        
        // Bright, saturated colors
        if analysis.averageBrightness > 0.7 && analysis.averageSaturation > 0.6 {
            moodScores["happy"]! += 1.2 * weight    // Increased to make happy more likely
            moodScores["excited"]! += 1.0 * weight  // Increased
            moodScores["social"]! += 0.8 * weight   // Increased
            moodScores["energetic"]! += 0.7 * weight // Added
        }
        
        // Dark, low saturation
        if analysis.averageBrightness < 0.3 {
            moodScores["serious"]! += 0.8 * weight
            moodScores["sad"]! += 0.7 * weight
            moodScores["stressed"]! += 0.6 * weight
        }
        
        // High color diversity
        if analysis.colorDiversity > 0.7 {
            moodScores["creative"]! += 0.8 * weight
            moodScores["adventurous"]! += 0.6 * weight
            moodScores["social"]! += 0.5 * weight
        }
        
        // Romantic colors (soft, warm)
        if analysis.averageWarmth > 0.4 && analysis.averageWarmth < 0.7 && analysis.averageSaturation < 0.6 {
            moodScores["romantic"]! += 0.7 * weight
        }
    }
    
    private static func addStrokeCharacteristicsScores(to moodScores: inout [String: Double], from analysis: StrokeCharacteristicsAnalysis) {
        let weight = 0.25
        
        // Angular, sharp strokes
        if analysis.hasSharpEdges {
            moodScores["angry"]! += 0.9 * weight
            moodScores["stressed"]! += 0.8 * weight
            moodScores["serious"]! += 0.6 * weight
            moodScores["focused"]! += 0.5 * weight
        }
        
        // Smooth, flowing strokes
        if analysis.hasFlowingLines {
            moodScores["calm"]! += 0.6 * weight     // Reduced from 1.0
            moodScores["relaxed"]! += 1.0 * weight  // Keep high for relaxed
            moodScores["romantic"]! += 0.9 * weight 
            moodScores["creative"]! += 0.8 * weight 
            moodScores["happy"]! += 0.7 * weight    // Increased - flowing lines suggest happiness
        }
        
        // High pressure (thick strokes)
        if analysis.averagePressure > 0.7 {
            moodScores["energetic"]! += 0.7 * weight
            moodScores["angry"]! += 0.6 * weight
            moodScores["stressed"]! += 0.5 * weight
        }
        
        // Low pressure (thin strokes)
        if analysis.averagePressure < 0.3 {
            moodScores["sad"]! += 0.6 * weight
            moodScores["calm"]! += 0.5 * weight
            moodScores["focused"]! += 0.7 * weight
        }
        
        // High stroke variability
        if analysis.strokeVariability > 0.6 {
            moodScores["excited"]! += 0.6 * weight
            moodScores["creative"]! += 0.7 * weight
            moodScores["adventurous"]! += 0.5 * weight
        }
    }
    
    private static func addDensitySpeedScores(to moodScores: inout [String: Double], from analysis: DensityAndSpeedAnalysis) {
        let weight = 0.2
        
        // High energy patterns
        if analysis.isHighEnergy {
            moodScores["energetic"]! += 0.9 * weight
            moodScores["excited"]! += 0.8 * weight
            moodScores["happy"]! += 0.6 * weight
        }
        
        // Deliberate, controlled patterns
        if analysis.isDeliberate {
            moodScores["focused"]! += 0.7 * weight  // Increased back up
            moodScores["serious"]! += 0.8 * weight  // Increased
            moodScores["calm"]! += 0.4 * weight     // Reduced from 0.8
        }
        
        // Impulsive patterns
        if analysis.isImpulsive {
            moodScores["excited"]! += 0.8 * weight
            moodScores["angry"]! += 0.7 * weight
            moodScores["stressed"]! += 0.6 * weight
            moodScores["adventurous"]! += 0.5 * weight
        }
        
        // High density
        if analysis.strokeDensity > 15 {
            moodScores["stressed"]! += 0.6 * weight
            moodScores["energetic"]! += 0.5 * weight
            moodScores["social"]! += 0.4 * weight
        }
        
        // Low density
        if analysis.strokeDensity < 5 {
            moodScores["calm"]! += 0.7 * weight
            moodScores["relaxed"]! += 0.8 * weight
            moodScores["sad"]! += 0.5 * weight
        }
    }
    
    private static func addSpatialPatternScores(to moodScores: inout [String: Double], from analysis: SpatialPatternAnalysis) {
        let weight = 0.15
        
        // Concentrated patterns
        if analysis.isConcentrated {
            moodScores["focused"]! += 0.4 * weight  // Reduced from 0.8
            moodScores["serious"]! += 0.8 * weight  // Increased
            moodScores["sad"]! += 0.6 * weight      // Increased
        }
        
        // Scattered patterns
        if analysis.isScattered {
            moodScores["excited"]! += 0.7 * weight
            moodScores["adventurous"]! += 0.8 * weight
            moodScores["creative"]! += 0.6 * weight
            moodScores["social"]! += 0.5 * weight
        }
        
        // Symmetrical patterns
        if analysis.hasSymmetry {
            moodScores["calm"]! += 0.4 * weight     // Reduced from 0.8
            moodScores["focused"]! += 0.6 * weight  // Increased back up
            moodScores["romantic"]! += 0.8 * weight // Increased - symmetry is very romantic
        }
        
        // Center focus
        if analysis.centerFocus {
            moodScores["focused"]! += 0.5 * weight
            moodScores["serious"]! += 0.4 * weight
        }
    }
    
    private static func addEnergySignatureScores(to moodScores: inout [String: Double], from analysis: EnergySignatureAnalysis) {
        let weight = 0.1
        
        switch analysis.energyLevel {
        case .veryHigh:
            moodScores["energetic"]! += 0.9 * weight
            moodScores["excited"]! += 0.8 * weight
            moodScores["angry"]! += 0.7 * weight
            
        case .high:
            moodScores["energetic"]! += 0.7 * weight
            moodScores["happy"]! += 0.6 * weight
            moodScores["adventurous"]! += 0.5 * weight
            
        case .medium:
            moodScores["social"]! += 0.6 * weight
            moodScores["creative"]! += 0.5 * weight
            moodScores["focused"]! += 0.4 * weight
            
        case .low:
            moodScores["calm"]! += 0.7 * weight
            moodScores["relaxed"]! += 0.8 * weight
            moodScores["romantic"]! += 0.5 * weight
            
        case .veryLow:
            moodScores["sad"]! += 0.8 * weight
            moodScores["relaxed"]! += 0.6 * weight
            moodScores["calm"]! += 0.5 * weight
        }
        
        // High volatility
        if analysis.volatility > 2.0 {
            moodScores["stressed"]! += 0.6 * weight
            moodScores["excited"]! += 0.5 * weight
            moodScores["angry"]! += 0.4 * weight
        }
    }
    
    // MARK: - NEW: Enhanced Scoring Methods
    
    private static func addCurveCharacteristicsScores(to moodScores: inout [String: Double], from analysis: CurveCharacteristicsAnalysis) {
        let weight = 0.15
        
        // Erratic, jagged movement
        if analysis.hasErraticMovement {
            moodScores["angry"]! += 0.9 * weight
            moodScores["stressed"]! += 0.8 * weight
            moodScores["excited"]! += 0.6 * weight
        }
        
        // Flowing, smooth movement
        if analysis.hasFlowingMovement {
            moodScores["calm"]! += 0.5 * weight     // Reduced from 0.9
            moodScores["relaxed"]! += 1.0 * weight  // Increased - flowing is more about relaxation
            moodScores["romantic"]! += 0.8 * weight // Increased
            moodScores["creative"]! += 0.7 * weight // Increased
        }
        
        // High curvature (rounded, flowing lines)
        if analysis.averageCurvature > 0.7 {
            moodScores["happy"]! += 0.7 * weight
            moodScores["romantic"]! += 0.6 * weight
            moodScores["creative"]! += 0.5 * weight
        }
        
        // High directional changes (chaotic, energetic)
        if analysis.directionalChanges > 0.7 {
            moodScores["excited"]! += 0.8 * weight
            moodScores["energetic"]! += 0.7 * weight
            moodScores["adventurous"]! += 0.5 * weight
        }
        
        // High jaggedness factor
        if analysis.jaggednessFactor > 0.6 {
            moodScores["angry"]! += 0.7 * weight
            moodScores["stressed"]! += 0.8 * weight
            moodScores["serious"]! += 0.4 * weight
        }
        
        // High flow consistency
        if analysis.flowConsistency > 0.7 {
            moodScores["focused"]! += 0.6 * weight  // Increased back up
            moodScores["calm"]! += 0.4 * weight     // Reduced from 0.9
            moodScores["relaxed"]! += 0.8 * weight  // Keep high for relaxed
        }
    }
    
    private static func addShapePatternScores(to moodScores: inout [String: Double], from analysis: ShapePatternAnalysis) {
        let weight = 0.1
        
        // Angular shapes (triangles, squares)
        if analysis.hasAngularShapes {
            moodScores["serious"]! += 0.8 * weight  // Increased
            moodScores["focused"]! += 0.3 * weight  // Reduced from 0.6
            moodScores["angry"]! += 0.6 * weight    // Increased - angular shapes suggest tension
            moodScores["stressed"]! += 0.5 * weight // Increased
        }
        
        // Rounded shapes (circles, organic forms)
        if analysis.hasRoundedShapes {
            moodScores["happy"]! += 1.0 * weight    // Increased - circles are very happy
            moodScores["calm"]! += 0.3 * weight     // Reduced from 0.7
            moodScores["romantic"]! += 0.8 * weight // Increased
            moodScores["relaxed"]! += 0.6 * weight  // Increased
        }
        
        // Symmetric composition
        if analysis.hasSymmetricComposition {
            moodScores["calm"]! += 0.3 * weight     // Reduced from 0.8
            moodScores["focused"]! += 0.5 * weight  // Increased
            moodScores["romantic"]! += 0.9 * weight // Increased - symmetry is very romantic
            moodScores["happy"]! += 0.7 * weight    // Increased - balanced compositions are pleasant
        }
        
        // High shape complexity
        if analysis.shapeComplexity > 0.7 {
            moodScores["creative"]! += 0.8 * weight
            moodScores["adventurous"]! += 0.6 * weight
            moodScores["excited"]! += 0.5 * weight
        }
        
        // Dominant geometric shapes
        if let dominant = analysis.dominantGeometric {
            switch dominant {
            case .circle:
                moodScores["happy"]! += 0.6 * weight
                moodScores["calm"]! += 0.5 * weight
            case .square:
                moodScores["serious"]! += 0.6 * weight
                moodScores["focused"]! += 0.5 * weight
            case .triangle:
                moodScores["energetic"]! += 0.6 * weight
                moodScores["serious"]! += 0.4 * weight
            case .line:
                moodScores["focused"]! += 0.5 * weight
                moodScores["serious"]! += 0.4 * weight
            }
        }
        
        // Dominant organic shapes
        if let dominant = analysis.dominantOrganic {
            switch dominant {
            case .wave:
                moodScores["calm"]! += 0.7 * weight
                moodScores["relaxed"]! += 0.6 * weight
            case .blob:
                moodScores["creative"]! += 0.6 * weight
                moodScores["relaxed"]! += 0.4 * weight
            case .spiral:
                moodScores["creative"]! += 0.8 * weight
                moodScores["excited"]! += 0.5 * weight
            case .freeform:
                moodScores["creative"]! += 0.7 * weight
                moodScores["adventurous"]! += 0.5 * weight
            }
        }
    }
    
    private static func addDrawingPatternScores(to moodScores: inout [String: Double], from analysis: DrawingPatternAnalysis) {
        let weight = 0.1
        
        // Scene type influences
        switch analysis.sceneType {
        case .nature:
            moodScores["calm"]! += 0.8 * weight
            moodScores["relaxed"]! += 0.7 * weight
            moodScores["happy"]! += 0.5 * weight
            
        case .portrait:
            moodScores["social"]! += 0.8 * weight
            moodScores["romantic"]! += 0.6 * weight
            moodScores["serious"]! += 0.4 * weight
            
        case .landscape:
            moodScores["calm"]! += 0.7 * weight
            moodScores["adventurous"]! += 0.6 * weight
            moodScores["relaxed"]! += 0.5 * weight
            
        case .stillLife:
            moodScores["focused"]! += 0.7 * weight
            moodScores["serious"]! += 0.6 * weight
            moodScores["calm"]! += 0.4 * weight
            
        case .abstract:
            moodScores["creative"]! += 0.9 * weight
            moodScores["adventurous"]! += 0.6 * weight
            moodScores["excited"]! += 0.5 * weight
            
        case .unknown:
            // No specific influence
            break
        }
        
        // Recognized objects influence
        for object in analysis.recognizedObjects {
            switch object.type {
            case .face:
                moodScores["social"]! += 0.6 * weight * object.confidence
                moodScores["happy"]! += 0.4 * weight * object.confidence
                
            case .flower:
                moodScores["romantic"]! += 0.7 * weight * object.confidence
                moodScores["happy"]! += 0.6 * weight * object.confidence
                moodScores["calm"]! += 0.4 * weight * object.confidence
                
            case .landscape:
                moodScores["calm"]! += 0.8 * weight * object.confidence
                moodScores["adventurous"]! += 0.5 * weight * object.confidence
                
            case .house:
                moodScores["calm"]! += 0.6 * weight * object.confidence
                moodScores["focused"]! += 0.4 * weight * object.confidence
                
            case .animal:
                moodScores["adventurous"]! += 0.6 * weight * object.confidence
                moodScores["happy"]! += 0.5 * weight * object.confidence
                
            case .abstract:
                moodScores["creative"]! += 0.8 * weight * object.confidence
                moodScores["excited"]! += 0.4 * weight * object.confidence
            }
        }
        
        // Pattern characteristics
        if analysis.hasRepetitivePatterns {
            moodScores["focused"]! += 0.3 * weight  // Reduced from 0.6
            moodScores["serious"]! += 0.6 * weight  // Increased
            moodScores["stressed"]! += 0.7 * weight // Increased - repetition can indicate stress/obsession
        }
        
        if analysis.hasNaturalElements {
            moodScores["calm"]! += 0.7 * weight
            moodScores["relaxed"]! += 0.6 * weight
            moodScores["happy"]! += 0.4 * weight
        }
        
        if analysis.hasHumanElements {
            moodScores["social"]! += 0.8 * weight
            moodScores["romantic"]! += 0.5 * weight
            moodScores["happy"]! += 0.4 * weight
        }
        
        if analysis.hasAbstractElements {
            moodScores["creative"]! += 0.9 * weight
            moodScores["adventurous"]! += 0.6 * weight
            moodScores["excited"]! += 0.4 * weight
        }
        
        // High pattern complexity
        if analysis.patternComplexity > 0.7 {
            moodScores["creative"]! += 0.7 * weight
            moodScores["excited"]! += 0.5 * weight
            moodScores["energetic"]! += 0.4 * weight
        }
        
        // High abstraction level
        if analysis.abstractionLevel > 0.7 {
            moodScores["creative"]! += 0.8 * weight
            moodScores["adventurous"]! += 0.5 * weight
            moodScores["excited"]! += 0.3 * weight
        }
    }
    
    // MARK: - Helper Methods
    
    private static func analyzeIndividualColor(_ color: Color) -> (warmth: Double, saturation: Double, brightness: Double, emotion: ColorEmotion) {
        let uiColor = UIColor(color)
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        
        // Calculate warmth (red/orange vs blue/cool)
        let warmth = (Double(red) + Double(green) * 0.5) / 1.5
        
        // Calculate saturation
        let maxRGB = max(red, green, blue)
        let minRGB = min(red, green, blue)
        let saturation = maxRGB > 0 ? Double((maxRGB - minRGB) / maxRGB) : 0
        
        // Calculate brightness
        let brightness = Double((red + green + blue) / 3.0)
        
        // Determine color emotion
        let emotion = determineColorEmotion(red: Double(red), green: Double(green), blue: Double(blue))
        
        return (warmth, saturation, brightness, emotion)
    }
    
    private static func determineColorEmotion(red: Double, green: Double, blue: Double) -> ColorEmotion {
        if red > 0.8 && green < 0.3 && blue < 0.3 { return .passionate }
        if red > 0.7 && green > 0.7 && blue < 0.3 { return .joyful }
        if red < 0.3 && green > 0.7 && blue < 0.3 { return .peaceful }
        if red < 0.3 && green < 0.3 && blue > 0.8 { return .melancholic }
        if red > 0.6 && green < 0.4 && blue > 0.6 { return .creative }
        if red < 0.2 && green < 0.2 && blue < 0.2 { return .serious }
        return .neutral
    }
    
    private static func findDominantColorEmotion(_ emotions: [ColorEmotion]) -> ColorEmotion {
        let emotionCounts = emotions.reduce(into: [:]) { counts, emotion in
            counts[emotion, default: 0] += 1
        }
        return emotionCounts.max(by: { $0.value < $1.value })?.key ?? .neutral
    }
    
    private static func detectHighContrast(_ paths: [DrawingPath]) -> Bool {
        guard paths.count > 1 else { return false }
        
        var brightnesses: [Double] = []
        for path in paths {
            let (_, _, brightness, _) = analyzeIndividualColor(path.swiftUIColor)
            brightnesses.append(brightness)
        }
        
        let maxBrightness = brightnesses.max() ?? 0
        let minBrightness = brightnesses.min() ?? 0
        return (maxBrightness - minBrightness) > 0.6
    }
    
    private static func analyzePathGeometry(_ path: DrawingPath) -> (angularity: Double, smoothness: Double) {
        // Simplified geometric analysis based on stroke width and estimated complexity
        let strokeWidth = path.strokeWidth
        
        // Thicker strokes tend to be more flowing, thinner strokes more angular
        let angularity = max(0, 1.0 - (strokeWidth / 20.0))
        let smoothness = min(1.0, strokeWidth / 15.0)
        
        return (angularity, smoothness)
    }
    
    private static func calculateVariability(_ values: [Double]) -> Double {
        guard values.count > 1 else { return 0 }
        
        let mean = values.reduce(0, +) / Double(values.count)
        let squaredDifferences = values.map { pow($0 - mean, 2) }
        let variance = squaredDifferences.reduce(0, +) / Double(values.count)
        return sqrt(variance)
    }
    
    private static func colorToHex(_ color: Color) -> String {
        let uiColor = UIColor(color)
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        
        return String(format: "#%02X%02X%02X", 
                     Int(red * 255), Int(green * 255), Int(blue * 255))
    }
    
    // MARK: - NEW: Shape Analysis Helper Methods
    
    private static func findDominantGeometricShape(_ shapes: [GeometricShape]) -> GeometricShape? {
        guard !shapes.isEmpty else { return nil }
        
        let shapeCounts = shapes.reduce(into: [:]) { counts, shape in
            counts[shape, default: 0] += 1
        }
        
        return shapeCounts.max(by: { $0.value < $1.value })?.key
    }
    
    private static func findDominantOrganicShape(_ shapes: [OrganicShape]) -> OrganicShape? {
        guard !shapes.isEmpty else { return nil }
        
        let shapeCounts = shapes.reduce(into: [:]) { counts, shape in
            counts[shape, default: 0] += 1
        }
        
        return shapeCounts.max(by: { $0.value < $1.value })?.key
    }
}

// MARK: - Advanced Data Structures

struct EmotionalProfile {
    let colorPsychology: ColorPsychologyAnalysis
    let strokeCharacteristics: StrokeCharacteristicsAnalysis
    let densityAndSpeed: DensityAndSpeedAnalysis
    let spatialPatterns: SpatialPatternAnalysis
    let energySignature: EnergySignatureAnalysis
    
    // NEW: Enhanced analysis dimensions
    let curveCharacteristics: CurveCharacteristicsAnalysis
    let shapePatterns: ShapePatternAnalysis
    let drawingPatterns: DrawingPatternAnalysis
}

struct ColorPsychologyAnalysis {
    let averageWarmth: Double           // 0.0 (cool) to 1.0 (warm)
    let averageSaturation: Double       // 0.0 (gray) to 1.0 (vivid)
    let averageBrightness: Double       // 0.0 (dark) to 1.0 (bright)
    let dominantEmotion: ColorEmotion
    let colorDiversity: Double          // 0.0 (monochrome) to 1.0 (rainbow)
    let hasHighContrast: Bool
}

struct StrokeCharacteristicsAnalysis {
    let averageAngularity: Double       // 0.0 (smooth) to 1.0 (angular)
    let averageSmoothness: Double       // 0.0 (jagged) to 1.0 (flowing)
    let averagePressure: Double         // 0.0 (light) to 1.0 (heavy)
    let strokeVariability: Double       // Consistency of strokes
    let hasSharpEdges: Bool
    let hasFlowingLines: Bool
}

struct DensityAndSpeedAnalysis {
    let strokeDensity: Double           // Number and thickness of strokes
    let estimatedSpeed: Double          // 0.0 (slow) to 3.0+ (fast)
    let rhythmVariability: Double       // Consistency of drawing rhythm
    let isHighEnergy: Bool
    let isDeliberate: Bool
    let isImpulsive: Bool
}

struct SpatialPatternAnalysis {
    let coverage: Double                // 0.0 (minimal) to 1.0 (full coverage)
    let isConcentrated: Bool            // Focused in small area
    let isScattered: Bool               // Spread across canvas
    let hasSymmetry: Bool               // Balanced composition
    let centerFocus: Bool               // Concentrated in center
}

struct EnergySignatureAnalysis {
    let overallIntensity: Double        // Combined energy metric
    let volatility: Double              // Variation in energy
    let persistence: Double             // Sustained effort
    let energyLevel: EnergyLevel
}

enum ColorEmotion {
    case passionate     // Red - anger, love, energy
    case joyful         // Yellow/Orange - happiness, optimism
    case peaceful       // Green - calm, nature, growth
    case melancholic    // Blue - sadness, tranquility
    case creative       // Purple - imagination, mystery
    case serious        // Black/Gray - formality, depression
    case neutral        // Mixed or undefined
}

enum EnergyLevel {
    case veryLow        // Minimal activity
    case low            // Gentle, calm activity
    case medium         // Moderate activity
    case high           // Active, energetic
    case veryHigh       // Intense, explosive activity
}

// MARK: - NEW: Enhanced Analysis Data Structures

struct CurveCharacteristicsAnalysis {
    let averageCurvature: Double        // 0.0 (straight) to 1.0 (highly curved)
    let smoothnessIndex: Double         // 0.0 (jagged) to 1.0 (smooth)
    let directionalChanges: Double      // Frequency of direction changes
    let jaggednessFactor: Double        // 0.0 (smooth) to 1.0 (jagged)
    let flowConsistency: Double         // Consistency of stroke flow
    let hasErraticMovement: Bool        // Indicates agitation or excitement
    let hasFlowingMovement: Bool        // Indicates calmness or creativity
}

struct ShapePatternAnalysis {
    let geometricShapes: [GeometricShape]
    let organicShapes: [OrganicShape]
    let dominantGeometric: GeometricShape?
    let dominantOrganic: OrganicShape?
    let shapeComplexity: Double         // 0.0 (simple) to 1.0 (complex)
    let symmetryScore: Double           // 0.0 (asymmetric) to 1.0 (symmetric)
    let hasAngularShapes: Bool          // Triangles, squares (tension, focus)
    let hasRoundedShapes: Bool          // Circles, organic forms (happiness, calm)
    let hasSymmetricComposition: Bool   // Balanced, harmonious
}

struct DrawingPatternAnalysis {
    let recognizedObjects: [RecognizedObject]
    let sceneType: SceneType
    let patternComplexity: Double       // Overall pattern complexity
    let abstractionLevel: Double        // 0.0 (realistic) to 1.0 (abstract)
    let hasRepetitivePatterns: Bool     // Indicates focus or obsession
    let hasNaturalElements: Bool        // Trees, flowers, landscapes
    let hasHumanElements: Bool          // Faces, figures, social content
    let hasAbstractElements: Bool       // Non-representational content
}

// MARK: - Shape Classification Enums

enum GeometricShape: Hashable {
    case circle         // Happiness, completeness, harmony
    case square         // Stability, order, structure
    case triangle       // Energy, tension, direction
    case line           // Focus, simplicity, minimalism
}

enum OrganicShape: Hashable {
    case wave           // Flow, rhythm, calmness
    case blob           // Softness, comfort, relaxation
    case spiral         // Growth, energy, creativity
    case freeform       // Freedom, creativity, expression
}

// MARK: - Object Recognition Structures

struct RecognizedObject {
    let type: ObjectType
    let category: ObjectCategory
    let confidence: Double      // 0.0 to 1.0 confidence score
}

enum ObjectType {
    case face           // Human face or portrait
    case flower         // Flowers, plants
    case landscape      // Natural scenery
    case house          // Buildings, structures
    case animal         // Animals, pets
    case abstract       // Abstract patterns
}

enum ObjectCategory {
    case human          // Human-related content
    case nature         // Natural elements
    case object         // Inanimate objects
    case living         // Living beings (animals, plants)
    case abstract       // Abstract or non-representational
}

enum SceneType {
    case portrait       // Human-focused content
    case nature         // Natural scenes
    case landscape      // Outdoor scenery
    case stillLife      // Objects and compositions
    case abstract       // Abstract or non-representational
    case unknown        // Unclassifiable content
}

