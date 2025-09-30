import SwiftUI

struct DrawingCanvasView: View {
    @State private var currentPath = Path()
    @State private var currentPoints: [CGPoint] = []
    @State private var paths: [DrawingPath] = []
    @State private var selectedColor: Color = .black
    @State private var strokeWidth: Double = 3.0
    @State private var hasStartedDrawing = false
    
    // Callback for mood analysis
    var onAnalyzeMood: (([DrawingPath]) -> Void)?
    
    var body: some View {
        VStack {
            // Drawing Canvas
            ZStack {
                Canvas { context, size in
                    // Draw all completed paths with their colors and stroke widths
                    for drawingPath in paths {
                        context.stroke(drawingPath.path, with: .color(drawingPath.swiftUIColor), lineWidth: drawingPath.strokeWidth)
                    }
                    
                    // Draw current path being drawn with selected color and stroke width
                    context.stroke(currentPath, with: .color(selectedColor), lineWidth: strokeWidth)
                }
                
                // Paint brush infographic - only show when canvas is empty
                if !hasStartedDrawing && paths.isEmpty && currentPath.isEmpty {
                    VStack(spacing: 16) {
                        // Paint brush icon
                        Image(systemName: "paintbrush.pointed.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.3))
                        
                        Text("Start drawing to express your mood")
                            .font(.subheadline)
                            .foregroundColor(.gray.opacity(0.6))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let point = value.location
                        
                        // Mark that user has started drawing
                        if !hasStartedDrawing {
                            hasStartedDrawing = true
                        }
                        
                        if currentPath.isEmpty {
                            currentPath.move(to: point)
                            currentPoints = [point]
                        } else {
                            currentPath.addLine(to: point)
                            currentPoints.append(point)
                        }
                    }
                    .onEnded { _ in
                        // Add completed path with its color and stroke width to paths array
                        let drawingPath = DrawingPath(
                            path: currentPath,
                            color: selectedColor,
                            strokeWidth: strokeWidth,
                            points: currentPoints
                        )
                        paths.append(drawingPath)
                        currentPath = Path()
                        currentPoints = []
                    }
            )
            .background(Color.white)
            .border(Color.gray.opacity(0.3), width: 1)
            
            // Drawing Controls
            HStack(spacing: 16) {
                // Color Picker
                ColorPicker("Drawing Color", selection: $selectedColor)
                    .labelsHidden()
                    .frame(width: 40, height: 40)
                
                // Stroke Width Adjustor
                VStack(spacing: 4) {
                    HStack(spacing: 8) {
                        Image(systemName: "plus")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        Slider(value: $strokeWidth, in: 1...20, step: 1)
                            .frame(width: 80)
                            .accentColor(.teal)
                    }
                    
                    Text("\(Int(strokeWidth))px")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                // Control Buttons
                HStack(spacing: 12) {
                    // Undo Button
                    Button(action: {
                        if !paths.isEmpty {
                            paths.removeLast()
                        }
                    }) {
                        Image(systemName: "arrow.uturn.backward")
                            .font(.title3)
                            .foregroundColor(paths.isEmpty ? .gray.opacity(0.5) : .gray)
                            .frame(width: 40, height: 40)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                    }
                    .disabled(paths.isEmpty)
                    
                    // Clear Button (Trash Icon)
                    Button(action: {
                        paths.removeAll()
                        currentPath = Path()
                        currentPoints = []
                        hasStartedDrawing = false
                    }) {
                        Image(systemName: "trash")
                            .font(.title3)
                            .foregroundColor(.red)
                            .frame(width: 40, height: 40)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(8)
                    }
                    
                    // Analyze Button
                    Button(action: {
                        // Handle mood analysis
                        analyzeMood()
                    }) {
                        Image(systemName: "magnifyingglass.circle.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(Color.teal)
                            .cornerRadius(8)
                            .overlay(
                                // Starshine effect for AI symbolism
                                Image(systemName: "sparkles")
                                    .font(.caption2)
                                    .foregroundColor(.yellow)
                                    .offset(x: 8, y: -8)
                            )
                    }
                    .disabled(paths.isEmpty && currentPath.isEmpty)
                }
            }
            .padding(.top, 4)
        }
        .padding(.horizontal)
        .padding(.vertical, 4)
    }
    
    private func analyzeMood() {
        // Call the mood analysis callback with current paths
        onAnalyzeMood?(paths)
    }
}

#Preview {
    DrawingCanvasView()
}