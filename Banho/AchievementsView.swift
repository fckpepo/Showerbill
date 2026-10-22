import SwiftUI
import BanhoKit

struct AchievementsView: View {
    @Environment(ShowerController.self) private var controller

    var body: some View {
        TimelineView(.periodic(from: .now, by: 30)) { context in
            content(now: context.date)
        }
        .navigationTitle(L10n.achievements)
        .toolbarMinimizationBehavior(.onScrollDown, for: .navigationBar)
    }

    private func content(now: Date) -> some View {
        let calendar = Calendar.current
        let summaries = controller.summaries(now: now)
        let resetDay = controller.settings.billingResetDay
        let achievements = AchievementEngine.evaluate(
            showers: summaries,
            resetDay: resetDay,
            now: now,
            calendar: calendar
        )
        let streak = AchievementEngine.currentStreak(showers: summaries, now: now, calendar: calendar)
        let cycle = BillingCycle.containing(now, resetDay: resetDay, calendar: calendar)
        let cycleShowers = summaries.filter { cycle.contains($0.startedAt) && $0.isComplete }

        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("\(L10n.currentStreak): \(L10n.dayCount(streak))")
                    .font(.headline)
                ForEach(achievements) { achievement in
                    achievementRow(achievement)
                }
                Text(L10n.ranking)
                    .font(.title3.weight(.semibold))
                    .padding(.top, 8)
                if cycleShowers.count < 2 {
                    Text(L10n.noRanking)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(cycleShowers.sorted { $0.startedAt > $1.startedAt }) { shower in
                        rankingRow(shower, among: cycleShowers)
                    }
                }
                Text(L10n.estimate)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(20)
        }
    }

    private func achievementRow(_ achievement: Achievement) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Image(systemName: achievement.symbolName)
                    .frame(width: 24)
                    .foregroundStyle(achievement.isUnlocked ? Color.accentColor : Color.secondary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.achievementTitle(achievement.id))
                        .font(.body.weight(.semibold))
                    Text(L10n.achievementDetail(achievement.id))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(achievement.isUnlocked ? L10n.unlocked : L10n.locked)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: achievement.progress)
                .accessibilityLabel(L10n.achievementTitle(achievement.id))
                .accessibilityValue(achievement.isUnlocked ? L10n.unlocked : L10n.locked)
        }
        .padding(14)
        .background(alignment: .center) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        }
    }

    private func rankingRow(_ shower: ShowerSummary, among showers: [ShowerSummary]) -> some View {
        let insights = AchievementEngine.insights(for: shower, in: showers)
        return VStack(alignment: .leading, spacing: 4) {
            Text(shower.startedAt.formatted(date: .abbreviated, time: .shortened))
                .font(.subheadline.weight(.semibold))
            Text("\(BanhoFormat.clock(shower.duration)) · \(BanhoFormat.currency(shower.totalCost)) · \(L10n.presetTitle(shower.preset))")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .monospacedDigit()
            ForEach(insights, id: \.text) { insight in
                Text(insight.text)
                    .font(.footnote)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 4)
    }
}
