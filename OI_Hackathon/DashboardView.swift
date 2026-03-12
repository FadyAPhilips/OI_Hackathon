import SwiftUI
import MapKit

struct DashboardView: View {
    @State private var position: MapCameraPosition = .camera(
        MapCamera(
            centerCoordinate: CLLocationCoordinate2D(latitude: 43.6452, longitude: -79.3806),
            distance: 800,
            heading: 45,
            pitch: 60
        )
    )
    @State private var userHasPanned = false
    @State private var routeCoordinates: [CLLocationCoordinate2D] = []
    @State private var currentIndex = 0
    @State private var visitedCoordinates: [CLLocationCoordinate2D] = []
    
    let timer = Timer.publish(every: 1.5, on: .main, in: .common).autoconnect()
    let start = CLLocationCoordinate2D(latitude: 43.6452, longitude: -79.3806)
    let end   = CLLocationCoordinate2D(latitude: 43.6709, longitude: -79.3860)

    var body: some View {
        ZStack {
            
            Map(position: $position) {
                if visitedCoordinates.count > 1 {
                    MapPolyline(coordinates: visitedCoordinates)
                        .stroke(.blue, lineWidth: 6)
                }
                if currentIndex < routeCoordinates.count - 1 {
                    MapPolyline(coordinates: Array(routeCoordinates[currentIndex...]))
                        .stroke(.white.opacity(0.5), lineWidth: 6)
                }
                if let current = routeCoordinates[safe: currentIndex] {
                    Annotation("", coordinate: current) {
                        ZStack {
                            Circle()
                                .fill(.blue)
                                .frame(width: 22, height: 22)
                            Circle()
                                .fill(.white)
                                .frame(width: 9, height: 9)
                        }
                    }
                }
            }
            .mapStyle(.standard(elevation: .realistic, emphasis: .muted, pointsOfInterest: .excludingAll))
            .ignoresSafeArea()
            .onReceive(timer) { _ in advanceRoute() }
            .task { await fetchRoute() }
            .onMapCameraChange(frequency: .onEnd) { _ in
                userHasPanned = true
            }
            .safeAreaInset(edge: .bottom) {
                HStack {
                    Spacer()
                    MapCompass()
                        .mapControlVisibility(.visible)
                        .padding(.trailing, 40)
                        .padding(.bottom, 100)
                }
            }
            .mapControls {
                MapCompass()
                    .mapControlVisibility(.visible)
            }
            
            // Nav card + ETA — left side
            VStack(spacing: 32) {
                NavInstructionCard()
                ETABar()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(.leading, 40)

            // Media widget — far right
            HStack {
                Spacer()
                MediaWidget()
                    .padding(.trailing, 48)
            }
            .frame(maxHeight: .infinity, alignment: .center)

            // Re-center button
            if userHasPanned {
                Button(action: {
                    userHasPanned = false
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "location.fill")
                            .font(.system(size: 16))
                        Text("Re-center")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .glassEffect(in: Capsule())
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 100)
                .transition(.opacity)
                .animation(.easeInOut, value: userHasPanned)
            }
        }
    }
    
    func fetchRoute() async {
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: start))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: end))
        request.transportType = .automobile
        let directions = MKDirections(request: request)
        guard let response = try? await directions.calculate(),
              let route = response.routes.first else { return }
        var raw = [CLLocationCoordinate2D](repeating: .init(), count: route.polyline.pointCount)
        route.polyline.getCoordinates(&raw, range: NSRange(location: 0, length: route.polyline.pointCount))
        routeCoordinates = interpolate(raw, spacing: 10)
        visitedCoordinates = [routeCoordinates[0]]
    }

    func interpolate(_ coords: [CLLocationCoordinate2D], spacing: Double) -> [CLLocationCoordinate2D] {
        var result: [CLLocationCoordinate2D] = [coords[0]]
        var remainder: Double = 0
        for i in 1..<coords.count {
            let prev = coords[i - 1]
            let curr = coords[i]
            let segmentLength = distanceMeters(prev, curr)
            var covered = remainder
            while covered < segmentLength {
                let fraction = covered / segmentLength
                let lat = prev.latitude + fraction * (curr.latitude - prev.latitude)
                let lon = prev.longitude + fraction * (curr.longitude - prev.longitude)
                result.append(CLLocationCoordinate2D(latitude: lat, longitude: lon))
                covered += spacing
            }
            remainder = covered - segmentLength
        }
        return result
    }

    func distanceMeters(_ a: CLLocationCoordinate2D, _ b: CLLocationCoordinate2D) -> Double {
        CLLocation(latitude: a.latitude, longitude: a.longitude)
            .distance(from: CLLocation(latitude: b.latitude, longitude: b.longitude))
    }
    
    func advanceRoute() {
        guard !routeCoordinates.isEmpty,
              currentIndex < routeCoordinates.count - 1 else { return }
        currentIndex = min(currentIndex + 1, routeCoordinates.count - 1)
        visitedCoordinates.append(routeCoordinates[currentIndex])
        guard !userHasPanned else { return }
        let current = routeCoordinates[currentIndex]
        let previous = routeCoordinates[max(currentIndex - 1, 0)]
        let heading = bearingBetween(previous, current)
        withAnimation(.easeInOut(duration: 1.3)) {
            position = .camera(MapCamera(
                centerCoordinate: current,
                distance: 800,
                heading: heading,
                pitch: 60
            ))
        }
    }
    
    func bearingBetween(_ from: CLLocationCoordinate2D, _ to: CLLocationCoordinate2D) -> Double {
        let lat1 = from.latitude * .pi / 180
        let lat2 = to.latitude * .pi / 180
        let dLon = (to.longitude - from.longitude) * .pi / 180
        let y = sin(dLon) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon)
        return (atan2(y, x) * 180 / .pi + 360).truncatingRemainder(dividingBy: 360)
    }
}

// MARK: - Media Widget
struct MediaWidget: View {
    @State private var isPlaying = true
    @State private var progress: Double = 0.41
    @State private var widgetIndex = 0
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    var currentTrack: Track { playlist[widgetIndex] }
    
    var body: some View {
        VStack(spacing: 16) {
            Image(currentTrack.imageName)
                .resizable()
                .scaledToFill()
                .frame(width: 280, height: 280)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            
            VStack(spacing: 6) {
                Text(currentTrack.title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Text(currentTrack.artist)
                    .font(.system(size: 18))
                    .foregroundColor(.gray)
            }
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.2)).frame(height: 3)
                    Capsule().fill(.white).frame(width: geo.size.width * progress, height: 3)
                }
            }
            .frame(height: 3)
            
            HStack(spacing: 0) {
                Spacer()
                Button(action: {
                    widgetIndex = (widgetIndex - 1 + playlist.count) % playlist.count
                    progress = 0
                }) {
                    Image(systemName: "backward.end.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.white)
                }
                Spacer()
                Button(action: { isPlaying.toggle() }) {
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.white)
                }
                Spacer()
                Button(action: {
                    widgetIndex = (widgetIndex + 1) % playlist.count
                    progress = 0
                }) {
                    Image(systemName: "forward.end.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.white)
                }
                Spacer()
            }
            .frame(maxWidth: .infinity)
        }
        .padding(24)
        .frame(width: 392, height: 542)
        .glassEffect(in: RoundedRectangle(cornerRadius: 24))
        .onReceive(timer) { _ in
            guard isPlaying else { return }
            progress = min(progress + 1 / currentTrack.duration, 1.0)
            if progress >= 1.0 {
                widgetIndex = (widgetIndex + 1) % playlist.count
                progress = 0
            }
        }
    }
}

#Preview(traits: .landscapeLeft) {
    DashboardView()
}
