import SwiftUI

extension View {
    /// Custom Liquid Glass on OS 26, a material fill on earlier systems.
    @ViewBuilder
    public func showerbillGlass(in shape: some Shape, interactive: Bool = false) -> some View {
        if #available(iOS 26.0, watchOS 26.0, *) {
            if interactive {
                self.glassEffect(.regular.interactive(), in: shape)
            } else {
                self.glassEffect(.regular, in: shape)
            }
        } else if interactive {
            self.background(.regularMaterial, in: shape)
        } else {
            self.background(.ultraThinMaterial, in: shape)
        }
    }

    /// Glass button styles on OS 26. Bordered styles before that.
    @ViewBuilder
    public func showerbillGlassButton(prominent: Bool = false) -> some View {
        if #available(iOS 26.0, watchOS 26.0, *) {
            if prominent {
                self.buttonStyle(.glassProminent)
            } else {
                self.buttonStyle(.glass)
            }
        } else if prominent {
            self.buttonStyle(.borderedProminent)
        } else {
            self.buttonStyle(.bordered)
        }
    }

    /// Navigation-bar minimization shipped in iOS 27. watchOS has no `onScrollDown` case.
    @ViewBuilder
    public func showerbillScrollToolbar() -> some View {
        #if os(iOS)
        if #available(iOS 27.0, *) {
            self.toolbarMinimizationBehavior(.onScrollDown, for: .navigationBar)
        } else {
            self
        }
        #else
        self
        #endif
    }
}

#if os(iOS)
extension View {
    /// Tab bar minimization shipped in iOS 26.
    @ViewBuilder
    public func showerbillTabBarMinimizes() -> some View {
        if #available(iOS 26.0, *) {
            self.tabBarMinimizeBehavior(.onScrollDown)
        } else {
            self
        }
    }
}
#endif

/// Groups nearby glass shapes on OS 26. Earlier systems lay the content out unchanged.
public struct ShowerbillGlassGroup<Content: View>: View {
    public var spacing: CGFloat
    @ViewBuilder public var content: () -> Content

    public init(spacing: CGFloat, @ViewBuilder content: @escaping () -> Content) {
        self.spacing = spacing
        self.content = content
    }

    public var body: some View {
        if #available(iOS 26.0, watchOS 26.0, *) {
            GlassEffectContainer(spacing: spacing, content: content)
        } else {
            content()
        }
    }
}
