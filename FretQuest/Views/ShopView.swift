import SwiftUI

/// The shop: backgrounds and guitar skins, both bought with coins earned by clearing stages.
/// Things you own can be switched freely.
struct ShopView: View {
    enum Shelf: String, CaseIterable, Identifiable {
        case backgrounds = "Backgrounds"
        case skins = "Guitar skins"
        var id: String { rawValue }
    }

    /// One thing for sale, whichever shelf it is on.
    private struct Item: Identifiable {
        let id: String
        let name: String
        let price: Int
        let owned: Bool
        let inUse: Bool
        let use: () -> Void
        let buy: () -> Void
    }

    @Environment(GameState.self) private var game
    @Environment(\.dismiss) private var dismiss
    @State var shelf = Shelf.backgrounds
    @State private var offer: Item?          // asking "buy this one?"
    @State private var tooExpensive: Item?   // explaining that you need more coins

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    Picker("Shelf", selection: $shelf) {
                        ForEach(Shelf.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    Text(shelf == .backgrounds
                         ? "Earn coins by playing: \(GameState.coinsPerStar) for every new star, \(GameState.coinsPerDay) for every day you practise, and \(GameState.coinsPerTrainerGoal) for each stage you take to full speed in the speed trainer."
                         : "Skins change the fretboard you play on in every stage. Each is inspired by a famous style of guitar.")
                        .font(.game(.footnote, weight: .semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 14)], spacing: 14) {
                        if shelf == .backgrounds {
                            ForEach(Theme.all) { theme in
                                tile(item(for: theme)) {
                                    LinearGradient(colors: [theme.top, theme.bottom], startPoint: .top, endPoint: .bottom)
                                } art: {
                                    Image(systemName: theme.symbol)
                                        .font(.system(size: 34))
                                        .foregroundStyle(theme.accent)
                                }
                            }
                        } else {
                            ForEach(GuitarSkin.all) { skin in
                                tile(item(for: skin), caption: skin.story) {
                                    Color.black.opacity(0.45)
                                } art: {
                                    SkinSwatch(skin: skin)
                                        .frame(height: 64)
                                        .padding(.horizontal, 10)
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Shop")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    CoinLabel(amount: game.coins)
                        .fixedSize()
                        .padding(.horizontal, 6)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .alert("Buy \(offer?.name ?? "")?", isPresented: Binding(get: { offer != nil }, set: { if !$0 { offer = nil } }),
                   presenting: offer) { item in
                Button("Buy for \(item.price) coins") { item.buy() }
                Button("Cancel", role: .cancel) {}
            } message: { item in
                Text("You have \(game.coins) coins. You will have \(game.coins - item.price) left.")
            }
            .alert("Not enough coins", isPresented: Binding(get: { tooExpensive != nil }, set: { if !$0 { tooExpensive = nil } }),
                   presenting: tooExpensive) { _ in
                Button("OK", role: .cancel) {}
            } message: { item in
                Text("\(item.name) costs \(item.price) coins and you have \(game.coins). Keep playing: new stars, daily practice and speed-trainer goals all pay. That's about \(stagesNeeded(for: item.price)) at three stars, or \(daysNeeded(for: item.price)) of practice.")
            }
        }
    }

    private func item(for theme: Theme) -> Item {
        Item(id: theme.id, name: theme.name, price: theme.price, owned: game.owns(theme),
             inUse: game.themeID == theme.id,
             use: { game.themeID = theme.id }, buy: { _ = game.buy(theme) })
    }

    private func item(for skin: GuitarSkin) -> Item {
        Item(id: skin.id, name: skin.name, price: skin.price, owned: game.owns(skin),
             inUse: game.skinID == skin.id,
             use: { game.skinID = skin.id }, buy: { _ = game.buy(skin) })
    }

    private func daysNeeded(for price: Int) -> String {
        let days = Int((Double(price - game.coins) / Double(GameState.coinsPerDay)).rounded(.up))
        return days == 1 ? "1 day" : "\(days) days"
    }

    private func stagesNeeded(for price: Int) -> String {
        let stages = Int((Double(price - game.coins) / Double(GameState.coinsPerStar * 3)).rounded(.up))
        return stages == 1 ? "1 more stage" : "\(stages) more stages"
    }

    private func tile<Backdrop: View, Art: View>(_ item: Item, caption: String? = nil,
                                                 @ViewBuilder backdrop: () -> Backdrop,
                                                 @ViewBuilder art: () -> Art) -> some View {
        Button {
            if item.owned {
                item.use()
            } else if game.coins >= item.price {
                offer = item
            } else {
                tooExpensive = item
            }
        } label: {
            VStack(spacing: 8) {
                art()
                Text(item.name)
                    .font(.game(.headline))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                if let caption {
                    Text(caption)
                        .font(.game(.caption2, weight: .medium))
                        .foregroundStyle(.white.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                }
                if item.owned {
                    Label(item.inUse ? "In use" : "Owned", systemImage: item.inUse ? "checkmark.circle.fill" : "circle")
                        .font(.game(.caption))
                        .foregroundStyle(.white)
                } else {
                    HStack(spacing: 6) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                        CoinLabel(amount: item.price)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.black.opacity(0.45), in: Capsule())
                }
            }
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 140)
            .background(backdrop())
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(.white, lineWidth: item.inUse ? 4 : 0))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.owned ? "\(item.name), \(item.inUse ? "in use" : "owned")" : "\(item.name), locked, \(item.price) coins")
        .accessibilityHint(caption ?? "")
        .accessibilityAddTraits(item.inUse ? [.isButton, .isSelected] : .isButton)
    }
}
