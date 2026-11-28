import XCTest
@testable import Pulse

final class PulseTests: XCTestCase {
    func testPatternsStayInVisualRange() {
        for pattern in PatternKind.allCases {
            for index in 0...100 {
                let value = pattern.sample(at: Double(index) / 100)
                XCTAssertGreaterThanOrEqual(value, 0, "\(pattern) fell below range")
                XCTAssertLessThanOrEqual(value, 1.01, "\(pattern) exceeded range")
            }
        }
    }

    func testSimulationStateRoundTrip() throws {
        let state = SimulationState(isRunning: true, intensity: 82, frequency: 2.2, pattern: .heartbeat, startedAt: 100, revision: 4)
        XCTAssertEqual(try JSONDecoder().decode(SimulationState.self, from: JSONEncoder().encode(state)), state)
    }
}

