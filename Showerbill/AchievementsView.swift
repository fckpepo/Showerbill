import SwiftUI
import ShowerbillKit

struct AchievementsView: View {
    @Environment(ShowerController.self) private var controller

    var body: some View {
        TimelineView(.periodic(from: .now, by: 30)) { context in
            content(now: context.date)
        }
        .navigationTitle(L10n.achievements)
        .showerbillScrollToolbar()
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
        let best = AchievementEngine.bestStreak(showers: summaries, calendar: calendar)
        let completedCount = summaries.filter(\.isComplete).count
        let level = ProgressLevel.level(completedShowers: completedCount)
        let levelProgress = ProgressLevel.progress(completedShowers: completedCount)
        let cycle = BillingCycle.containing(now, resetDay: resetDay, calendar: calendar)
        let cycleShowers = summaries.filter { cycle.contains($0.startedAt) && $0.isComplete }
        let saved = TimeSaved.versusUsual(in: cycleShowers, baseline: summaries)

        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                levelHeader(
                    level: level,
                    progress: levelProgress,
                    percent: ProgressLevel.percent(completedShowers: completedCount)
                )
                progressTiles(streak: streak, best: best, saved: saved)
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

    private func levelHeader(level: Int, progress: Double, percent: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(L10n.level(level))
                    .font(.headline)
                Spacer()
                Text("\(percent)%")
                    .font(.headline)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: progress)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .center) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        }
        .accessibilityElement(children: .combine)
    }

    private func progressTiles(streak: Int, best: Int, saved: TimeInterval?) -> some View {
        HStack(spacing: 8) {
            progressTile("flame.fill", L10n.currentStreak, L10n.dayCount(streak))
            progressTile("trophy.fill", L10n.bestStreak, L10n.dayCount(best))
            if let saved {
                progressTile("hourglass", L10n.timeSaved, ShowerbillFormat.shortMinutes(saved))
            }
        }
    }

    private func progressTile(_ symbol: String, _ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: symbol)
                .foregroundStyle(Color.accentColor)
                .accessibilityHidden(true)
            Text(value)
                .font(.headline)
                .monospacedDigit()
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(alignment: .center) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        }
        .accessibilityElement(children: .combine)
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
            Text("\(ShowerbillFormat.clock(shower.duration)) · \(ShowerbillFormat.currency(shower.totalCost, currency: controller.settings.currency)) · \(L10n.presetTitle(shower.preset))")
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
