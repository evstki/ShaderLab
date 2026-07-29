import SwiftUI

extension GeometryProxy {
    /// The public iOS 26 approximation of the current device or window corner
    /// radius. SwiftUI resolves these insets from the system container shape,
    /// so the value adapts across iPhone models, rotation, and window sizes.
    var resolvedContainerCornerRadius: CGFloat? {
        let corners = containerCornerInsets
        let components = [
            corners.topLeading.width,
            corners.topLeading.height,
            corners.topTrailing.width,
            corners.topTrailing.height,
            corners.bottomLeading.width,
            corners.bottomLeading.height,
            corners.bottomTrailing.width,
            corners.bottomTrailing.height,
        ].filter { $0 > 0 }

        guard !components.isEmpty else { return nil }
        return components.reduce(0, +) / CGFloat(components.count)
    }
}
