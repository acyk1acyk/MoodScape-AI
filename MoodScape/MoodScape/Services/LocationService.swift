import Foundation
import CoreLocation
import Combine

class LocationService: NSObject, ObservableObject {
    
    // MARK: - Published Properties
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var currentLocation: CLLocation?
    @Published var locationError: LocationError?
    @Published var isLocationAvailable: Bool = false
    
    // MARK: - Private Properties
    private let locationManager = CLLocationManager()
    private var locationContinuation: CheckedContinuation<CLLocation, Error>?
    
    // MARK: - Shared Instance
    static let shared = LocationService()
    
    // MARK: - Initialization
    override init() {
        super.init()
        setupLocationManager()
    }
    
    // MARK: - Public Methods
    
    // MARK: - Permission Request Tracking
    private var hasRequestedPermission = false
    
    /// Requests location permission from the user
    func requestLocationPermission() {
        print("📍 LocationService: Requesting location permission...")
        print("📍 LocationService: Current authorization status: \(authorizationStatus.rawValue)")
        print("📍 LocationService: Has requested permission before: \(hasRequestedPermission)")
        
        // Prevent multiple rapid permission requests
        guard !hasRequestedPermission else {
            print("📍 LocationService: Permission already requested, skipping")
            return
        }
        
        switch authorizationStatus {
        case .notDetermined:
            print("📍 LocationService: Status is notDetermined, requesting whenInUse authorization...")
            hasRequestedPermission = true
            locationManager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            print("⚠️ LocationService: Permission denied or restricted")
            locationError = .permissionDenied
        case .authorizedWhenInUse, .authorizedAlways:
            print("✅ LocationService: Already authorized")
            break
        @unknown default:
            print("📍 LocationService: Unknown status, requesting authorization...")
            hasRequestedPermission = true
            locationManager.requestWhenInUseAuthorization()
        }
    }
    
    /// Forces a location permission request (for debugging)
    func forceRequestLocationPermission() {
        print("🔧 LocationService: FORCING location permission request...")
        print("🔧 LocationService: Resetting hasRequestedPermission flag")
        hasRequestedPermission = false
        requestLocationPermission()
    }
    
    /// Gets the user's current location
    /// - Returns: CLLocation object with current coordinates
    func getCurrentLocation() async throws -> CLLocation {
        print("📍 LocationService: Getting current location...")
        
        // Check if location services are enabled on background queue
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                guard CLLocationManager.locationServicesEnabled() else {
                    print("⚠️ LocationService: Location services disabled, using mock location")
                    continuation.resume(returning: self.getMockLocation())
                    return
                }
                
                // Continue with location logic on background thread
                Task {
                    do {
                        let location = try await self.getLocationInternal()
                        continuation.resume(returning: location)
                    } catch {
                        continuation.resume(returning: self.getMockLocation())
                    }
                }
            }
        }
    }
    
    private func getLocationInternal() async throws -> CLLocation {
        print("📍 LocationService: Authorization status: \(authorizationStatus.rawValue)")
        
        // Check authorization status
        guard authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways else {
            print("⚠️ LocationService: Location permission denied (\(authorizationStatus)), using mock location")
            throw LocationError.permissionDenied
        }
        
        // Return cached location if recent (within 2 minutes for faster response)
        if let currentLocation = currentLocation,
           currentLocation.timestamp.timeIntervalSinceNow > -120 {
            print("✅ LocationService: Using cached location: \(currentLocation.coordinate.latitude), \(currentLocation.coordinate.longitude)")
            return currentLocation
        }
        
        // Request new location with timeout
        print("📍 LocationService: Requesting fresh location...")
        let startTime = Date()
        
        let location = try await withThrowingTaskGroup(of: CLLocation.self) { group in
            // Add location request task
            group.addTask {
                return try await withCheckedThrowingContinuation { continuation in
                    DispatchQueue.main.async {
                        self.locationContinuation = continuation
                        self.locationManager.requestLocation()
                    }
                }
            }
            
            // Add timeout task
            group.addTask {
                try await Task.sleep(nanoseconds: 3_000_000_000) // 3 second timeout for faster response
                throw LocationError.timeout
            }
            
            // Return the first result (either location or timeout)
            guard let result = try await group.next() else {
                throw LocationError.unknown
            }
            
            group.cancelAll()
            return result
        }
        
        let duration = Date().timeIntervalSince(startTime)
        print("✅ LocationService: Got fresh location in \(String(format: "%.2f", duration))s: \(location.coordinate.latitude), \(location.coordinate.longitude)")
        return location
    }
    
    /// Provides a mock location for development/testing
    private func getMockLocation() -> CLLocation {
        // San Francisco coordinates as default mock location
        return CLLocation(latitude: 37.7749, longitude: -122.4194)
    }
    
    /// Gets current location with completion handler (for non-async contexts)
    func getCurrentLocation(completion: @escaping (Result<CLLocation, LocationError>) -> Void) {
        Task {
            do {
                let location = try await getCurrentLocation()
                await MainActor.run {
                    completion(.success(location))
                }
            } catch {
                await MainActor.run {
                    completion(.failure(error as? LocationError ?? .unknown))
                }
            }
        }
    }
    
    /// Starts continuous location updates (for real-time tracking)
    func startLocationUpdates() {
        guard authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways else {
            locationError = .permissionDenied
            return
        }
        
        locationManager.startUpdatingLocation()
    }
    
    /// Stops continuous location updates
    func stopLocationUpdates() {
        locationManager.stopUpdatingLocation()
    }
    
    /// Gets formatted address string from coordinates
    func getAddressString(from location: CLLocation) async -> String {
        let geocoder = CLGeocoder()
        
        do {
            let placemarks = try await geocoder.reverseGeocodeLocation(location)
            guard let placemark = placemarks.first else {
                return "Unknown Location"
            }
            
            var addressComponents: [String] = []
            
            if let name = placemark.name {
                addressComponents.append(name)
            }
            if let locality = placemark.locality {
                addressComponents.append(locality)
            }
            if let administrativeArea = placemark.administrativeArea {
                addressComponents.append(administrativeArea)
            }
            
            return addressComponents.joined(separator: ", ")
        } catch {
            return "Unknown Location"
        }
    }
    
    // MARK: - Private Methods
    
    private func setupLocationManager() {
        // Setup on background queue to avoid any main thread blocking
        DispatchQueue.global(qos: .utility).async {
            DispatchQueue.main.async {
                self.locationManager.delegate = self
                self.locationManager.desiredAccuracy = kCLLocationAccuracyBest
                self.locationManager.distanceFilter = 10 // Update every 10 meters
                
                // Update initial authorization status
                self.authorizationStatus = self.locationManager.authorizationStatus
                self.updateLocationAvailability()
            }
        }
    }
    
    private func updateLocationAvailability() {
        // Check location services on background queue to avoid main thread warnings
        DispatchQueue.global(qos: .utility).async {
            let servicesEnabled = CLLocationManager.locationServicesEnabled()
            DispatchQueue.main.async {
                self.isLocationAvailable = servicesEnabled &&
                                        (self.authorizationStatus == .authorizedWhenInUse || self.authorizationStatus == .authorizedAlways)
            }
        }
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationService: CLLocationManagerDelegate {
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        DispatchQueue.main.async {
            self.currentLocation = location
            self.locationError = nil
        }
        
        // Complete async request if waiting
        if let continuation = locationContinuation {
            locationContinuation = nil
            continuation.resume(returning: location)
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        let locationError: LocationError
        
        if let clError = error as? CLError {
            switch clError.code {
            case .denied:
                locationError = .permissionDenied
            case .locationUnknown:
                locationError = .locationUnavailable
            case .network:
                locationError = .networkError
            default:
                locationError = .unknown
            }
        } else {
            locationError = .unknown
        }
        
        DispatchQueue.main.async {
            self.locationError = locationError
        }
        
        // Complete async request with error if waiting
        if let continuation = locationContinuation {
            locationContinuation = nil
            continuation.resume(throwing: locationError)
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        print("📍 LocationService: Authorization status changed to: \(status.rawValue)")
        
        DispatchQueue.main.async {
            self.authorizationStatus = status
            self.updateLocationAvailability()
            
            // Reset permission request flag when status changes
            if status != .notDetermined {
                self.hasRequestedPermission = false
            }
            
            // Handle authorization changes
            switch status {
            case .notDetermined:
                print("📍 LocationService: Permission not determined yet")
            case .denied:
                print("❌ LocationService: Permission denied by user")
                self.locationError = .permissionDenied
                self.currentLocation = nil
            case .restricted:
                print("❌ LocationService: Permission restricted")
                self.locationError = .permissionDenied
                self.currentLocation = nil
            case .authorizedWhenInUse:
                print("✅ LocationService: Permission granted for when in use")
                self.locationError = nil
            case .authorizedAlways:
                print("✅ LocationService: Permission granted for always")
                self.locationError = nil
            @unknown default:
                print("⚠️ LocationService: Unknown authorization status")
                break
            }
        }
    }
}

// MARK: - Location Error

enum LocationError: Error, LocalizedError {
    case permissionDenied
    case locationServicesDisabled
    case locationUnavailable
    case networkError
    case timeout
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "Location permission denied. Please enable location access in Settings."
        case .locationServicesDisabled:
            return "Location services are disabled. Please enable them in Settings."
        case .locationUnavailable:
            return "Unable to determine your location. Please try again."
        case .networkError:
            return "Network error while getting location. Please check your connection."
        case .timeout:
            return "Location request timed out. Please try again."
        case .unknown:
            return "An unknown error occurred while getting your location."
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .permissionDenied, .locationServicesDisabled:
            return "Go to Settings > Privacy & Security > Location Services to enable location access for MoodScape AI."
        case .locationUnavailable:
            return "Make sure you're in an area with good GPS signal and try again."
        case .networkError:
            return "Check your internet connection and try again."
        case .timeout:
            return "Location request took too long. Make sure you have good GPS signal and try again."
        case .unknown:
            return "Please try again or restart the app."
        }
    }
}

// MARK: - Convenience Extensions

extension CLLocation {
    /// Returns a formatted coordinate string
    var coordinateString: String {
        return String(format: "%.6f, %.6f", coordinate.latitude, coordinate.longitude)
    }
    
    /// Checks if the location is recent (within specified time interval)
    func isRecent(within timeInterval: TimeInterval = 300) -> Bool {
        return timestamp.timeIntervalSinceNow > -timeInterval
    }
}

// MARK: - Usage Examples
/*
 
 Basic Usage:
 
 // Request permission
 LocationService.shared.requestLocationPermission()
 
 // Get current location (async/await)
 do {
     let location = try await LocationService.shared.getCurrentLocation()
     print("Current location: \(location.coordinate)")
 } catch {
     print("Location error: \(error)")
 }
 
 // Get current location (completion handler)
 LocationService.shared.getCurrentLocation { result in
     switch result {
     case .success(let location):
         print("Location: \(location.coordinateString)")
     case .failure(let error):
         print("Error: \(error.localizedDescription)")
     }
 }
 
 // Observe location changes in SwiftUI
 @StateObject private var locationService = LocationService.shared
 
 var body: some View {
     VStack {
         if locationService.isLocationAvailable {
             Text("Location: \(locationService.currentLocation?.coordinateString ?? "Unknown")")
         } else {
             Button("Enable Location") {
                 locationService.requestLocationPermission()
             }
         }
     }
 }
 
 */