import Foundation

public enum L10n {

    public static var appName: String { t("app.name", "Showerbill") }
    public static var startShower: String { t("timer.start", "Iniciar banho") }
    public static var stopShower: String { t("timer.stop", "Encerrar banho") }
    public static var estimate: String { t("timer.estimate", "Estimativa aproximada") }
    public static var thisCycle: String { t("timer.cycle", "Neste ciclo") }
    public static var time: String { t("timer.time", "Tempo") }
    public static var cost: String { t("timer.cost", "Custo") }
    public static var showerCost: String { t("timer.showerCost", "Custo deste banho") }
    public static var remaining: String { t("timer.remaining", "Restante") }
    public static var target: String { t("timer.target", "Meta") }
    public static var budgetPrompt: String { t("timer.budgetPrompt", "Defina uma meta do ciclo nos Ajustes.") }
    public static var idleTitle: String { t("timer.idle", "Nenhum banho agora") }
    public static var runningTitle: String { t("timer.running", "Banho em andamento") }
    public static var electric: String { t("heat.electric", "Elétrico") }
    public static var glp: String { t("heat.glp", "Gás GLP (botijão)") }
    public static var piped: String { t("heat.piped", "Gás encanado") }
    public static var summer: String { t("preset.summer", "Verão") }
    public static var warm: String { t("preset.warm", "Morno") }
    public static var winter: String { t("preset.winter", "Inverno") }
    public static var stats: String { t("tab.stats", "Estatísticas") }
    public static var achievements: String { t("tab.achievements", "Conquistas") }
    public static var settings: String { t("tab.settings", "Ajustes") }
    public static var averageDuration: String { t("stats.avgDuration", "Média de duração") }
    public static var averageCost: String { t("stats.avgCost", "Média de custo") }
    public static var showers: String { t("stats.showers", "Banhos") }
    public static var rangeCycle: String { t("stats.range.cycle", "Ciclo") }
    public static var rangeWeek: String { t("stats.range.week", "7 dias") }
    public static var rangeMonth: String { t("stats.range.month", "30 dias") }
    public static var dayWithShower: String { t("stats.dayWith", "Com banho") }
    public static var dayWithoutShower: String { t("stats.dayWithout", "Sem banho") }
    public static var history: String { t("stats.history", "Histórico de ciclos") }
    public static var emptyCycle: String { t("stats.empty", "Sem banhos neste ciclo") }
    public static var averagesNote: String { t("stats.averagesNote", "As médias usam só banhos encerrados.") }
    public static var currentCycle: String { t("stats.currentCycle", "Ciclo atual") }
    public static var ranking: String { t("ach.ranking", "Ranking do ciclo") }
    public static var currentStreak: String { t("ach.currentStreak", "Sequência atual") }
    public static var bestStreak: String { t("ach.bestStreak", "Melhor sequência") }
    public static var timeSaved: String { t("ach.timeSaved", "Tempo economizado") }
    public static var unlocked: String { t("ach.unlocked", "Desbloqueada") }
    public static var locked: String { t("ach.locked", "Bloqueada") }
    public static var firstShower: String { t("ach.first.title", "Primeiro banho") }
    public static var firstShowerDetail: String { t("ach.first.detail", "Registre um banho.") }
    public static var tenShowers: String { t("ach.ten.title", "Dez banhos") }
    public static var tenShowersDetail: String { t("ach.ten.detail", "Complete 10 banhos.") }
    public static var twentyFive: String { t("ach.25.title", "Vinte e cinco banhos") }
    public static var twentyFiveDetail: String { t("ach.25.detail", "Complete 25 banhos.") }
    public static var streak3: String { t("ach.streak3.title", "Sequência de 3 dias") }
    public static var streak3Detail: String { t("ach.streak3.detail", "Tome banho em 3 dias seguidos.") }
    public static var streak7: String { t("ach.streak7.title", "Uma semana seguida") }
    public static var streak7Detail: String { t("ach.streak7.detail", "Tome banho em 7 dias seguidos.") }
    public static var quick: String { t("ach.quick.title", "Banho rápido") }
    public static var quickDetail: String { t("ach.quick.detail", "Um banho de até 5 minutos.") }
    public static var underAverage: String { t("ach.under.title", "Abaixo da média") }
    public static var underAverageDetail: String { t("ach.under.detail", "Um banho pelo menos 10% mais curto que a média do ciclo.") }
    public static var longShower: String { t("ach.long.title", "Banho longo") }
    public static var longShowerDetail: String { t("ach.long.detail", "Um banho de 20 minutos ou mais.") }
    public static var longest: String { t("rank.longest", "Banho mais longo do período") }
    public static var shortest: String { t("rank.shortest", "Banho mais curto do período") }
    public static var paywallTitle: String { t("pay.title", "Showerbill Pro") }
    public static var unlock: String { t("pay.unlock", "Desbloquear") }
    public static var restore: String { t("pay.restore", "Restaurar compras") }
    public static var oneTime: String { t("pay.oneTime", "Compra única. Sem assinatura.") }
    public static var lifetimeTitle: String { t("pay.lifetimeTitle", "Vitalício") }
    public static var lifetimeDetail: String { t("pay.lifetimeDetail", "Pague uma vez, use para sempre") }
    public static var unlockOnIPhone: String { t("pay.watch.title", "Desbloqueie no iPhone") }
    public static var watchLockedBody: String { t("pay.watch.body", "Compre o desbloqueio no app Showerbill do iPhone para cronometrar pelo relógio.") }
    public static var statsPitch: String { t("pay.stats", "Veja médias, gráficos e o histórico de cada ciclo.") }
    public static var achievementsPitch: String { t("pay.achievements", "Acompanhe sequências e um ranking dos seus banhos.") }
    public static var watchPitch: String { t("pay.watch", "Inicie e encerre o banho pelo Apple Watch.") }
    public static var productMissing: String { t("pay.missing", "Produto indisponível no momento.") }
    public static var purchaseUnverified: String { t("pay.unverified", "Não foi possível verificar a compra.") }
    public static var purchasePending: String { t("pay.pending", "Compra pendente.") }
    public static var purchaseFailed: String { t("pay.failed", "Não foi possível concluir a compra.") }
    public static var restoreEmpty: String { t("pay.restoreEmpty", "Nenhuma compra encontrada.") }
    public static var restoreFailed: String { t("pay.restoreFailed", "Não foi possível restaurar as compras.") }
    public static var entitlementOn: String { t("pay.on", "Desbloqueado") }
    public static var entitlementOff: String { t("pay.off", "Bloqueado") }
    public static var billingSection: String { t("set.billing", "Ciclo de faturamento") }
    public static var billingDay: String { t("set.billingDay", "Dia do fechamento") }
    public static var billingFooter: String { t("set.billingFooter", "O ciclo recomeça neste dia do mês. Se o mês não tiver esse dia, vale o último.") }
    public static var cycleBudget: String { t("set.budget", "Meta do ciclo") }
    public static var budgetFooter: String { t("set.budgetFooter", "Custo que você quer manter neste ciclo. Zero esconde o anel.") }
    public static var heatSection: String { t("set.heat", "Aquecimento") }
    public static var wattsSummer: String { t("set.wattsSummer", "Potência no verão") }
    public static var wattsWarm: String { t("set.wattsWarm", "Potência morna") }
    public static var wattsWinter: String { t("set.wattsWinter", "Potência no inverno") }
    public static var priceKWh: String { t("set.kwh", "Preço da energia") }
    public static var bottleSection: String { t("set.bottle", "Botijão") }
    public static var bottlePrice: String { t("set.bottlePrice", "Preço do botijão") }
    public static var bottleKg: String { t("set.bottleKg", "Peso do botijão") }
    public static var kgPerHour: String { t("set.kgh", "Consumo do aquecedor") }
    public static var currencySection: String { t("set.currency", "Moeda") }
    public static func currencyTitle(_ currency: AppCurrency) -> String {
        switch currency {
        case .brl: t("currency.BRL", "Real (R$)")
        case .usd: t("currency.USD", "Dólar (US$)")
        case .eur: t("currency.EUR", "Euro (€)")
        case .cny: t("currency.CNY", "Yuan (CN¥)")
        case .gbp: t("currency.GBP", "Libra (£)")
        case .jpy: t("currency.JPY", "Iene (¥)")
        }
    }
    public static func pricePerKg(_ currency: AppCurrency) -> String {
        withUnit("set.priceKg", "Preço por %@", ShowerbillFormat.perKilogramPrice(currency))
    }
    public static var pipedSection: String { t("set.piped", "Gás encanado") }
    public static var gasPrice: String { t("set.gasPrice", "Preço do gás") }
    public static var gasRate: String { t("set.gasRate", "Consumo do aquecedor") }
    public static var waterSection: String { t("set.water", "Água") }
    public static var includeWater: String { t("set.includeWater", "Incluir água na estimativa") }
    public static var flow: String { t("set.flow", "Vazão") }
    public static var waterPrice: String { t("set.waterPrice", "Preço da água") }
    public static var estimateFooter: String { t("set.footer", "Os valores vêm do rótulo do aquecedor e da sua conta. Estimativa aproximada. Não substitui a fatura.") }
    public static var unlockSection: String { t("set.unlock", "Desbloqueio") }
    public static var siriSection: String { t("set.siri", "Siri") }
    public static var siriHint: String { t("set.siriHint", "Diga “Iniciar banho no Showerbill” ou “Parar banho no Showerbill”.") }
    public static var about: String { t("set.about", "Sobre") }
    public static var version: String { t("set.version", "Versão") }
    public static var ok: String { t("set.ok", "OK") }
    public static var defaultTemperature: String { t("set.defaultTemperature", "Temperatura padrão") }
    public static var settingsOnIPhone: String { t("watch.settings", "Ajustes no iPhone") }
    public static var temperature: String { t("watch.temperature", "Temperatura") }
    public static var chooseTemperature: String { t("watch.preset.choose", "Escolher temperatura") }
    public static var inProgress: String { t("widget.running", "Em andamento") }
    public static var storeWarning: String { t("store.warning", "Não foi possível abrir a pasta compartilhada. Os dados podem não ser salvos.") }
    public static var startedDialog: String { t("intent.started", "Banho iniciado.") }
    public static var stoppedDialog: String { t("intent.stopped", "Banho encerrado.") }
    public static var alreadyRunning: String { t("intent.already", "O banho já está em andamento.") }
    public static var nothingRunning: String { t("intent.idle", "Nenhum banho em andamento.") }
    public static var startedDialogResource: LocalizedStringResource {
        LocalizedStringResource("intent.started", defaultValue: "Banho iniciado.")
    }
    public static var stoppedDialogResource: LocalizedStringResource {
        LocalizedStringResource("intent.stopped", defaultValue: "Banho encerrado.")
    }
    public static var alreadyRunningDialog: LocalizedStringResource {
        LocalizedStringResource("intent.already", defaultValue: "O banho já está em andamento.")
    }
    public static var nothingRunningDialog: LocalizedStringResource {
        LocalizedStringResource("intent.idle", defaultValue: "Nenhum banho em andamento.")
    }
    public static var stopShortcut: String { t("intent.stopTitle", "Parar banho") }
    public static var noRanking: String { t("ach.noRanking", "Encerre mais de um banho neste ciclo para comparar.") }

    public static func averageCaption(_ value: String, locale: Locale = .current) -> String {
        String(format: t("timer.average", "Média: %@", locale: locale), locale: locale, value)
    }

    public static func startedAt(_ time: String, locale: Locale = .current) -> String {
        String(format: t("timer.started", "Início %@", locale: locale), locale: locale, time)
    }

    public static func level(_ level: Int, locale: Locale = .current) -> String {
        String(format: t("ach.level", "Nível %d", locale: locale), locale: locale, level)
    }

    public static func showerCount(_ count: Int, locale: Locale = .current) -> String {
        String(localized: "fmt.count \(count)", bundle: bundle(for: locale), locale: locale)
    }

    public static func dayCount(_ count: Int, locale: Locale = .current) -> String {
        String(localized: "fmt.days \(count)", bundle: bundle(for: locale), locale: locale)
    }

    public static func faster(percent: Int, locale: Locale = .current) -> String {
        String(format: t("rank.faster", "%d%% mais rápido que a média do mês", locale: locale), locale: locale, percent)
    }

    public static func slower(percent: Int, locale: Locale = .current) -> String {
        String(format: t("rank.slower", "%d%% mais longo que a média do mês", locale: locale), locale: locale, percent)
    }

    public static func text(_ key: StaticString, fallback: String.LocalizationValue, locale: Locale) -> String {
        t(key, fallback, locale: locale)
    }

    public static func presetTitle(_ preset: ElectricPreset) -> String {
        switch preset {
        case .verao: summer
        case .morno: warm
        case .inverno: winter
        }
    }

    public static func heatTitle(_ heat: HeatKind) -> String {
        switch heat {
        case .electric: electric
        case .glp: glp
        case .piped: piped
        }
    }

    public static func achievementTitle(_ id: String) -> String {
        switch id {
        case AchievementID.first: firstShower
        case AchievementID.ten: tenShowers
        case AchievementID.twentyFive: twentyFive
        case AchievementID.streak3: streak3
        case AchievementID.streak7: streak7
        case AchievementID.quick: quick
        case AchievementID.underAverage: underAverage
        case AchievementID.longShower: longShower
        default: id
        }
    }

    public static func achievementDetail(_ id: String) -> String {
        switch id {
        case AchievementID.first: firstShowerDetail
        case AchievementID.ten: tenShowersDetail
        case AchievementID.twentyFive: twentyFiveDetail
        case AchievementID.streak3: streak3Detail
        case AchievementID.streak7: streak7Detail
        case AchievementID.quick: quickDetail
        case AchievementID.underAverage: underAverageDetail
        case AchievementID.longShower: longShowerDetail
        default: ""
        }
    }

    private static func t(_ key: StaticString, _ fallback: String.LocalizationValue, locale: Locale = .current) -> String {
        String(localized: key, defaultValue: fallback, bundle: bundle(for: locale), locale: locale)
    }

    /// `String(localized:locale:)` formats with the locale but still loads the
    /// language preferred by the process. The matching `.lproj` selects the catalog.
    private static func bundle(for locale: Locale) -> Bundle {
        let available = Bundle.main.localizations
        var names: [String] = []
        let identifier = locale.identifier.replacingOccurrences(of: "_", with: "-")
        names.append(identifier)
        if let language = locale.language.languageCode?.identifier {
            if let region = locale.region?.identifier {
                names.append("\(language)-\(region)")
            }
            names.append(language)
        }
        for name in names where available.contains(name) {
            if let path = Bundle.main.path(forResource: name, ofType: "lproj"),
               let bundle = Bundle(path: path) {
                return bundle
            }
        }
        if let language = locale.language.languageCode?.identifier,
           let match = available.first(where: { $0 == language || $0.hasPrefix("\(language)-") }),
           let path = Bundle.main.path(forResource: match, ofType: "lproj"),
           let bundle = Bundle(path: path) {
            return bundle
        }
        return .main
    }

    private static func withUnit(_ key: StaticString, _ fallback: String.LocalizationValue, _ unit: String) -> String {
        String(format: t(key, fallback), locale: .current, unit)
    }
}
