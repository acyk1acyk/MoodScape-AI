import SwiftUI

// Optimized image cache for better performance
class ImageCache {
    static let shared = ImageCache()
    private let cache = NSCache<NSString, UIImage>()
    private var memoryWarningObserver: NSObjectProtocol?
    
    private init() {
        // Increased cache limits for better performance
        cache.countLimit = 200
        cache.totalCostLimit = 100 * 1024 * 1024 // 100MB
        
        // Clear cache on memory warning
        memoryWarningObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.didReceiveMemoryWarningNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.cache.removeAllObjects()
        }
    }
    
    deinit {
        if let observer = memoryWarningObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }
    
    func get(for key: String) -> UIImage? {
        return cache.object(forKey: NSString(string: key))
    }
    
    func set(_ image: UIImage, for key: String) {
        let cost = Int(image.size.width * image.size.height * 4) // Estimate memory cost
        cache.setObject(image, forKey: NSString(string: key), cost: cost)
    }
    
    func clearCache() {
        cache.removeAllObjects()
    }
}

struct EnhancedAsyncImage: View {
    let url: URL?
    let width: CGFloat?
    let height: CGFloat
    let cornerRadius: CGFloat
    
    @State private var image: UIImage?
    @State private var isLoading = false
    @State private var loadFailed = false
    
    init(url: URL?, width: CGFloat? = nil, height: CGFloat, cornerRadius: CGFloat = 8) {
        self.url = url
        self.width = width
        self.height = height
        self.cornerRadius = cornerRadius
    }
    
    var body: some View {
        Group {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: width, height: height)
                    .clipped()
                    .cornerRadius(cornerRadius)
            } else if isLoading {
                loadingView
            } else {
                placeholderView
            }
        }
        .frame(width: width, height: height)
        .onAppear {
            loadImage()
        }
    }
    
    private var loadingView: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.15))
            .frame(width: width, height: height)
            .cornerRadius(cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
            .overlay(
                ProgressView()
                    .scaleEffect(0.7)
                    .tint(.gray)
            )
    }
    
    private var placeholderView: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.2))
            .frame(width: width, height: height)
            .cornerRadius(cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
            .overlay(
                Image(systemName: "photo")
                    .foregroundColor(.gray.opacity(0.6))
                    .font(.title2)
            )
    }
    
    private func loadImage() {
        guard let url = url else {
            loadFailed = true
            return
        }
        
        let urlString = url.absoluteString
        
        // Check cache first for instant loading
        if let cachedImage = ImageCache.shared.get(for: urlString) {
            self.image = cachedImage
            return
        }
        
        isLoading = true
        
        // Optimized request with aggressive caching and compression
        var request = URLRequest(url: url)
        request.cachePolicy = .returnCacheDataElseLoad
        request.timeoutInterval = 3.0 // Faster timeout for better UX
        request.setValue("image/webp,image/jpeg,image/png", forHTTPHeaderField: "Accept")
        
        // Use optimized URLSession configuration
        let config = URLSessionConfiguration.default
        config.urlCache = URLCache(memoryCapacity: 50 * 1024 * 1024, diskCapacity: 200 * 1024 * 1024)
        config.requestCachePolicy = .returnCacheDataElseLoad
        let session = URLSession(configuration: config)
        
        session.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
                
                if let data = data, let uiImage = UIImage(data: data) {
                    // Optimize image for display (reduce memory usage)
                    let optimizedImage = optimizeImage(uiImage)
                    
                    // Cache the optimized image
                    ImageCache.shared.set(optimizedImage, for: urlString)
                    
                    // Animate the appearance for smooth UX
                    withAnimation(.easeInOut(duration: 0.2)) {
                        image = optimizedImage
                    }
                } else {
                    loadFailed = true
                }
            }
        }.resume()
    }
    
    private func optimizeImage(_ image: UIImage) -> UIImage {
        // Calculate optimal size based on display requirements
        let targetSize = CGSize(
            width: width ?? image.size.width,
            height: height
        )
        
        // Only resize if the image is significantly larger
        guard image.size.width > targetSize.width * 2 || image.size.height > targetSize.height * 2 else {
            return image
        }
        
        // Resize image to reduce memory usage
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
}

#Preview {
    VStack {
        EnhancedAsyncImage(
            url: URL(string: "https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=400&h=300&fit=crop&crop=center"),
            width: 160,
            height: 100
        )
        
        EnhancedAsyncImage(
            url: URL(string: "invalid-url"),
            width: 160,
            height: 100
        )
    }
}