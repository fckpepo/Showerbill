import XCTest
@testable import ShowerbillKit

final class CostCalculatorTests: XCTestCase {
    func testElectricCostMatchesWattHours() {
        let oneHour = CostCalculator.electricCost(watts: 1000, hours: 1, pricePerKWh: 1)
        XCTAssertEqual(oneHour, 1, accuracy: 0.000_001)

        let quarter = CostCalculator.electricCost(watts: 5500, hours: 0.25, pricePerKWh: 0.90)
        XCTAssertEqual(quarter, 1.2375, accuracy: 0.000_001)

        let half = CostCalculator.electricCost(watts: 2000, hours: 0.5, pricePerKWh: 0.80)
        XCTAssertEqual(half, 0.80, accuracy: 0.000_001)
    }

    func testNegativeElectricInputsClampToZero() {
        XCTAssertEqual(CostCalculator.electricCost(watts: -100, hours: 1, pricePerKWh: 2), 0)
        XCTAssertEqual(CostCalculator.electricCost(watts: 1000, hours: -1, pricePerKWh: 2), 0)
        XCTAssertEqual(CostCalculator.electricCost(watts: .nan, hours: 1, pricePerKWh: 1), 0)
    }

    func testGLPPriceAndCost() {
        XCTAssertEqual(CostCalculator.pricePerKilogram(bottlePrice: 130, bottleKilograms: 13), 10, accuracy: 0.000_001)
        XCTAssertEqual(CostCalculator.pricePerKilogram(bottlePrice: 110, bottleKilograms: 0), 0)
        XCTAssertEqual(CostCalculator.pricePerKilogram(bottlePrice: 0, bottleKilograms: 13), 0)

        let cost = CostCalculator.glpCost(kilogramsPerHour: 2, hours: 0.5, pricePerKilogram: 10)
        XCTAssertEqual(cost, 10, accuracy: 0.000_001)
    }

    func testPipedGasCost() {
        let cost = CostCalculator.pipedGasCost(cubicMetersPerHour: 1.5, hours: 2, pricePerCubicMeter: 4)
        XCTAssertEqual(cost, 12, accuracy: 0.000_001)
    }

    func testWaterCost() {
        let cost = CostCalculator.waterCost(litersPerMinute: 10, minutes: 6, pricePerCubicMeter: 5)
        XCTAssertEqual(cost, 0.30, accuracy: 0.000_001)
    }

    func testEstimateSplitsEnergyAndWater() {
        let inputs = CostInputs(
            heat: .electric,
            watts: 1000,
            pricePerKWh: 2,
            kilogramsPerHour: 9,
            pricePerKilogram: 9,
            cubicMetersPerHour: 9,
            gasPricePerCubicMeter: 9,
            includeWater: true,
            litersPerMinute: 10,
            waterPricePerCubicMeter: 5
        )
        let estimate = CostCalculator.estimate(inputs: inputs, duration: 3600)
        XCTAssertEqual(estimate.energy, 2, accuracy: 0.000_001)
        XCTAssertEqual(estimate.water, 3, accuracy: 0.000_001)
        XCTAssertEqual(estimate.total, 5, accuracy: 0.000_001)
    }

    func testWaterCanBeExcluded() {
        var inputs = SettingsSnapshot.standard.costInputs()
        inputs.includeWater = false
        inputs.litersPerMinute = 20
        inputs.waterPricePerCubicMeter = 10
        let estimate = CostCalculator.estimate(inputs: inputs, duration: 600)
        XCTAssertEqual(estimate.water, 0)
        XCTAssertEqual(estimate.total, estimate.energy)
    }

    func testZeroDurationIsFree() {
        let estimate = CostCalculator.estimate(inputs: SettingsSnapshot.standard.costInputs(), duration: 0)
        XCTAssertEqual(estimate.total, 0)
        XCTAssertEqual(estimate.duration, 0)
    }

    func testGLPEstimateUsesBottlePrice() {
        let price = CostCalculator.pricePerKilogram(bottlePrice: 130, bottleKilograms: 13)
        let inputs = CostInputs(
            heat: .glp,
            watts: 0,
            pricePerKWh: 0,
            kilogramsPerHour: 0.8,
            pricePerKilogram: price,
            cubicMetersPerHour: 0,
            gasPricePerCubicMeter: 0,
            includeWater: false,
            litersPerMinute: 0,
            waterPricePerCubicMeter: 0
        )
        let estimate = CostCalculator.estimate(inputs: inputs, duration: 1800)
        XCTAssertEqual(estimate.energy, 0.8 * 0.5 * 10, accuracy: 0.000_001)
    }
}
