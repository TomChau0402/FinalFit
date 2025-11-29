//
//  Accessibility+Helpers.swift
//  FinalFit
import SwiftUI

// MARK: - Accessibility Modifiers
struct AccessibilityCard: ViewModifier {
    let label: String
    let value: String
    
    func body(content: Content) -> some View {
        content
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(label), \(value)")
    }
}

extension View {
    func accessibilityCard(label: String, value: String) -> some View {
        self.modifier(AccessibilityCard(label: label, value: value))
    }
}

// MARK: - VoiceOver Helpers
struct VoiceOverReading: ViewModifier {
    let text: String
    
    func body(content: Content) -> some View {
        content
            .accessibilityElement()
            .accessibilityLabel(text)
    }
}

// MARK: - Dynamic Type Helpers
struct ScalableFont: ViewModifier {
    @Environment(\.sizeCategory) var sizeCategory
    let size: CGFloat
    let weight: Font.Weight
    
    func body(content: Content) -> some View {
        content
            .font(.system(size: UIFontMetrics.default.scaledValue(for: size), weight: weight))
    }
}

extension View {
    func scalableFont(size: CGFloat, weight: Font.Weight = .regular) -> some View {
        self.modifier(ScalableFont(size: size, weight: weight))
    }
}

// MARK: - Color Contrast Helpers
extension Color {
    static func highContrastColor(_ color: Color) -> Color {
        // In a real app, you might check contrast ratios and adjust accordingly
        return color
    }
}

// MARK: - Focus Management for TVOS and Accessibility
#if os(tvOS) || os(iOS)
import SwiftUI

struct FocusableButton: ViewModifier {
    let isFocused: Bool
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isFocused ? 1.1 : 1.0)
            .shadow(color: .blue, radius: isFocused ? 8 : 0)
            .animation(.easeInOut(duration: 0.2), value: isFocused)
    }
}
#endif

// MARK: - Utility Extensions
extension Int {
    var formattedWithSeparator: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: self)) ?? "\(self)"
    }
}

extension Double {
    func formatted(to decimalPlaces: Int) -> String {
        String(format: "%.\(decimalPlaces)f", self)
    }
}
