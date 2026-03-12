import SwiftUI
import UIKit

class PassThroughView: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        // Always return self so gestures are recognized,
        // but don't block subview touches
        return self
    }
    
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        return true
    }
}

struct ThreeFingerSwipeGesture: UIViewRepresentable {
    let onSwipeLeft: () -> Void
    let onSwipeRight: () -> Void
    
    func makeUIView(context: Context) -> PassThroughView {
        let view = PassThroughView()
        view.backgroundColor = .clear
        view.isMultipleTouchEnabled = true
        
        let leftSwipe = UISwipeGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.swipedLeft))
        leftSwipe.direction = .left
        leftSwipe.numberOfTouchesRequired = 3
        leftSwipe.cancelsTouchesInView = false
        view.addGestureRecognizer(leftSwipe)
        
        let rightSwipe = UISwipeGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.swipedRight))
        rightSwipe.direction = .right
        rightSwipe.numberOfTouchesRequired = 3
        rightSwipe.cancelsTouchesInView = false
        view.addGestureRecognizer(rightSwipe)
        
        return view
    }
    
    func updateUIView(_ uiView: PassThroughView, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onSwipeLeft: onSwipeLeft, onSwipeRight: onSwipeRight)
    }
    
    class Coordinator: NSObject, UIGestureRecognizerDelegate {
        let onSwipeLeft: () -> Void
        let onSwipeRight: () -> Void
        
        init(onSwipeLeft: @escaping () -> Void, onSwipeRight: @escaping () -> Void) {
            self.onSwipeLeft = onSwipeLeft
            self.onSwipeRight = onSwipeRight
        }
        
        @objc func swipedLeft() { onSwipeLeft() }
        @objc func swipedRight() { onSwipeRight() }
        
        // Allow simultaneous recognition with map gestures etc.
        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
            return true
        }
    }
}
