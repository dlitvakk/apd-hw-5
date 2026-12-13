import SwiftUI
import Foundation
import CartDomain
import CatalogData
import ShoppingApp
import AppKit
import CoreText

@main struct ShopDemo: App {
    init() { registerBundledFonts() }
    var body: some Scene { WindowGroup { ShopView() } }
}

private func registerBundledFonts() {
    let urls = Bundle.module.urls(forResourcesWithExtension: "ttf", subdirectory: "Fonts") ?? []
    for url in urls { CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) }
}

private func inter(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
    let face: String
    switch weight {
    case .bold, .heavy, .black: face = "Inter-Bold"
    case .semibold, .medium: face = "Inter-SemiBold"
    default: face = "Inter-Regular"
    }
    if NSFont(name: face, size: size) != nil { return .custom(face, size: size) }
    return .system(size: size, weight: weight, design: .rounded)
}

private func money(_ cents: Int) -> String {
    let magnitude = cents.magnitude
    let text = "$\(magnitude / 100)." + String(format: "%02d", Int(magnitude % 100))
    return cents < 0 ? "-" + text : text
}

private func lineTotal(_ line: CartLine) -> Int? {
    let (value, overflow) = line.quantity.multipliedReportingOverflow(by: line.product.priceCents)
    return overflow ? nil : value
}

private struct NoDiscount: DiscountStrategy {
    func discountCents(for subtotalCents: Int) -> Int { 0 }
}
private struct TenPercentOff: DiscountStrategy {
    func discountCents(for subtotalCents: Int) -> Int { subtotalCents / 10 }
}

private struct Palette {
    let dark: Bool
    var canvas: Color { dark ? Color(red: 0.075, green: 0.110, blue: 0.094) : Color(red: 0.945, green: 0.957, blue: 0.941) }
    var paper: Color { dark ? Color(red: 0.118, green: 0.169, blue: 0.145) : .white }
    var ink: Color { dark ? Color(red: 0.90, green: 0.94, blue: 0.92) : Color(red: 0.09, green: 0.15, blue: 0.12) }
    var muted: Color { ink.opacity(0.62) }
    var hairline: Color { ink.opacity(0.14) }
    var accent: Color { dark ? Color(red: 0.42, green: 0.78, blue: 0.66) : Color(red: 0.04, green: 0.45, blue: 0.376) }
    var onAccent: Color { dark ? Color(red: 0.05, green: 0.12, blue: 0.09) : .white }
    var alert: Color { dark ? Color(red: 1.0, green: 0.62, blue: 0.54) : Color(red: 0.74, green: 0.20, blue: 0.16) }
}

private struct PillButton: ButtonStyle {
    let palette: Palette
    var filled = true
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(inter(13, .semibold))
            .padding(.horizontal, 14).padding(.vertical, 6)
            .foregroundColor(filled ? palette.onAccent : palette.accent)
            .background(Capsule().fill(filled ? palette.accent : Color.clear))
            .overlay(Capsule().stroke(palette.accent, lineWidth: filled ? 0 : 1.2))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

private struct StepButton: ButtonStyle {
    let palette: Palette
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(inter(15, .bold))
            .frame(width: 26, height: 26)
            .foregroundColor(palette.accent)
            .background(Circle().fill(palette.accent.opacity(configuration.isPressed ? 0.28 : 0.10)))
            .overlay(Circle().stroke(palette.accent.opacity(0.55), lineWidth: 1.2))
            .contentShape(Circle())
    }
}

struct ShopView: View {
    @State private var shop = Shop(source: LocalCatalog(data: Data("""
    [{"id":"apple","name":"Apple","priceCents":125},
     {"id":"tea","name":"Tea","priceCents":340}]
    """.utf8)))
    @State private var revision = 0          
    @State private var started = false
    @State private var message: String?
    @State private var promo = false
    @Environment(\.colorScheme) private var scheme

    private var p: Palette { Palette(dark: scheme == .dark) }

    var body: some View {
        HStack(spacing: 0) {
            shelf
            receipt
        }
        .font(inter(14))
        .background(p.canvas)
        .frame(minWidth: 720, minHeight: 460)
        .id(revision)
        .onAppear {
            guard !started else { return }
            started = true
            shop.reload()
            revision += 1
        }
    }

    private var subtotalCents: Int? { try? shop.cart.subtotalCents() }
    private var totalCents: Int? {
        let strategy: any DiscountStrategy
        if promo { strategy = TenPercentOff() } else { strategy = NoDiscount() }
        return try? checkoutTotal(cart: shop.cart, strategy: strategy)
    }
    private var discountCents: Int? {
        guard let subtotal = subtotalCents, let total = totalCents else { return nil }
        return subtotal - total
    }

    private func perform(_ action: () throws -> Void) {
        do {
            try action()
            message = nil
        } catch CartError.unknownProduct {
            message = "That item isn't on the shelf any more. Reload the catalog and try again."
        } catch CartError.invalidProduct {
            message = "This product's details are invalid, so it can't be added."
        } catch CartError.overflow {
            message = "The cart is too large to total."
        } catch {
            message = "Something went wrong. Try again."
        }
        revision += 1
    }

    private var shelf: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("Corner shop")
                .font(.system(size: 32, weight: .semibold, design: .serif))
                .foregroundColor(p.ink)

            switch shop.catalogState {
            case .idle, .loading:
                HStack(spacing: 10) {
                    ProgressView().controlSize(.small)
                    Text("Loading the catalog").foregroundColor(p.muted)
                }
            case .failed:
                VStack(alignment: .leading, spacing: 12) {
                    Text("The catalog didn't load.")
                        .font(inter(15, .semibold)).foregroundColor(p.alert)
                    Text("Check the catalog source, then try again.")
                        .foregroundColor(p.muted)
                    Button("Try again") { shop.reload(); revision += 1 }
                        .buttonStyle(PillButton(palette: p))
                }
            case .loaded(let products) where products.isEmpty:
                Text("The shelf is empty. Reload to check for new products.")
                    .foregroundColor(p.muted)
            case .loaded(let products):
                VStack(spacing: 0) {
                    ForEach(Array(products.enumerated()), id: \.offset) { index, product in
                        if index > 0 { Rectangle().fill(p.hairline).frame(height: 1) }
                        HStack(spacing: 16) {
                            Text(product.name)
                                .font(inter(17, .semibold))
                                .foregroundColor(p.ink)
                            Spacer()
                            Text(money(product.priceCents))
                                .font(inter(17))
                                .monospacedDigit()
                                .foregroundColor(p.muted)
                            Button("Add") { perform { try shop.add(id: product.id) } }
                                .buttonStyle(PillButton(palette: p))
                                .accessibilityLabel("Add \(product.name) to cart")
                        }
                        .padding(.vertical, 14)
                    }
                }
            }

            Spacer()

            Button("Reload catalog") { shop.reload(); revision += 1 }
                .buttonStyle(PillButton(palette: p, filled: false))
        }
        .padding(32)
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    private var receipt: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Your cart")
                .font(.system(size: 22, weight: .semibold, design: .serif))
                .foregroundColor(p.ink)

            if shop.cart.lines.isEmpty {
                Text("Nothing here yet. Add something from the shelf.")
                    .foregroundColor(p.muted)
            } else {
                VStack(spacing: 14) {
                    ForEach(Array(shop.cart.lines.enumerated()), id: \.offset) { _, line in
                        HStack(alignment: .center, spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(line.product.name).foregroundColor(p.ink)
                                Text("\(money(line.product.priceCents)) each")
                                    .font(inter(11)).foregroundColor(p.muted)
                            }
                            Spacer(minLength: 6)
                            Button("−") { perform { try shop.remove(id: line.product.id) } }
                                .buttonStyle(StepButton(palette: p))
                                .accessibilityLabel("Remove one \(line.product.name)")
                            Text("\(line.quantity)")
                                .font(inter(14, .semibold)).monospacedDigit()
                                .frame(minWidth: 18)
                                .foregroundColor(p.ink)
                            Button("+") { perform { try shop.add(id: line.product.id) } }
                                .buttonStyle(StepButton(palette: p))
                                .accessibilityLabel("Add one more \(line.product.name)")
                            Text(lineTotal(line).map(money) ?? "—")
                                .font(inter(14)).monospacedDigit()
                                .frame(minWidth: 58, alignment: .trailing)
                                .foregroundColor(p.ink)
                        }
                    }
                }
            }

            Spacer(minLength: 8)

            Rectangle()
                .stroke(p.muted.opacity(0.6), style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
                .frame(height: 1)

            Toggle("Apply 10% off", isOn: $promo)
                .toggleStyle(.checkbox)
                .foregroundColor(p.ink)

            VStack(spacing: 8) {
                HStack {
                    Text("Subtotal").foregroundColor(p.muted)
                    Spacer()
                    Text(subtotalCents.map(money) ?? "Too large")
                        .monospacedDigit().foregroundColor(p.ink)
                }
                if promo {
                    HStack {
                        Text("Discount").foregroundColor(p.muted)
                        Spacer()
                        Text(discountCents.map { "-" + money($0) } ?? "—")
                            .monospacedDigit().foregroundColor(p.accent)
                    }
                }
                HStack(alignment: .firstTextBaseline) {
                    Text("Total").font(inter(15, .semibold)).foregroundColor(p.ink)
                    Spacer()
                    Text(totalCents.map(money) ?? "Too large")
                        .font(inter(26, .semibold))
                        .monospacedDigit()
                        .foregroundColor(p.ink)
                }
            }

            if let message {
                Text(message)
                    .font(inter(12))
                    .foregroundColor(p.alert)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(26)
        .frame(width: 330)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(p.paper)
        .overlay(alignment: .leading) {
            Rectangle()
                .stroke(p.muted.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
                .frame(width: 1)
        }
    }
}
