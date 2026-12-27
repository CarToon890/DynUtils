import AppKit

@main
struct SnowSimulationTests {
    private static let size = CGSize(width: 240, height: 220)

    static func main() {
        localizedImpactAndMovingLedge()
        sidewaysFlowFollowsWind()
        cursorSweepsOnlyWhileMoving()
        overflowReachesLowerLedge()
        draggingUsesBankSnowAndStacksThreeBalls()
        pickingUpMovesAnExistingBall()
        flickThrowsSnowballAlongMouseMotion()
        stationaryReleaseDropsSnowball()
        enteringAnotherDisplayDoesNotStartDrag()
        treeTrunkStaysOnFloor()
        cursorRollsSnowballAndPicksUpMoreSnow()
        rollingOffLedgeRespondsToImpactSpeed()
        depthLimitsAreIndependentAndCanBeLowered()
        legacyDeepSnowMigratesToDepthControls()
        snowmanFollowsItsWindowAndLandsOnLowerLedge()
        snowmanCanToppleOrShatter()
        snowmanSizesSurviveSavingAndAffectPhysics()
        foregroundWindowsCoverOnlyTheirOverlaps()
        snowPersistsAcrossABriefWindowTransition()
        resizingPreservesSnowMass()
        snowSlidesDownWallAndAccumulatesBelow()
        wallCollisionsRespectVisibilityAndBothSides()
        fasterWindowMovementShedsMoreSnow()
        centerSnowLagsThenMovesForwardWhenWindowBrakes()
        suddenDownwardMotionLiftsSnow()
        rainMeltsExistingSnowWithoutClearingIt()
        foliageStaysOnItsSurfaceAndCanBeSwept()
        rainSplashesAndRunsOffToLowerSurfaces()
        powerSavingFollowsTheChosenMode()
        dockLedgeComesFromReservedScreenSpace()
        windowLedgesFollowRoundedCorners()
        flakesLandOnTheRoundedCorner()
        originalWallpaperSurvivesSaving()
        stageManagerStripHoldsNoSnow()
        flakesFallSlowlyWithDepth()
        sweepingClearsThePathAndThrowsClumps()
        screenSaverEndsOnlyAfterNewInput()
        interruptionKeepsCraftedBalls()
        snowReturnsAfterReopening()
        banksRepaintOnlyWhenTheyLookDifferent()
        overflowSlidesOffTheBank()
        fullBanksKeepTheirMounds()
        fullDockShedsOnlyWhenSwept()
        fullBanksEndInARoundedLip()
        snowHangsOverWindowsButNotTheDock()
        print("Passed 45 weather, snow, crafting, and decoration regression checks")
    }

    private static func flakesLandOnTheRoundedCorner() {
        let bank = SnowBank(edge: DesktopEdge(minX: 40, maxX: 240, y: 100, id: 7))
        func landing(_ x: CGFloat) -> CGFloat {
            120 - 40 * bank.impact(from: CGPoint(x: x, y: 120), to: CGPoint(x: x, y: 80))!
        }
        precondition(abs(landing(140) - 100) < 0.01)
        let atCorner = 100 - bank.edge.cornerDrop(at: 44)
        precondition(atCorner < 95 && abs(landing(44) - atCorner) < 0.01)
    }

    private static func windowLedgesFollowRoundedCorners() {
        let window = DesktopEdge(minX: 40, maxX: 240, y: 100, id: 7)
        let radius = DesktopEdge.cornerRadius
        precondition(window.cornerDrop(at: 40) == radius && window.cornerDrop(at: 240) == radius)
        precondition(window.cornerDrop(at: 40 + radius) == 0 && window.cornerDrop(at: 140) == 0)
        precondition(window.cornerDrop(at: 44) > window.cornerDrop(at: 48))
        precondition(DesktopEdge(minX: 0, maxX: 240, y: 0, id: -1).cornerDrop(at: 0) == 0)
        precondition(DesktopEdge(minX: 0, maxX: 240, y: 72, id: -2, isDock: true).cornerDrop(at: 0) == 0)
        let dock = DesktopEdge(minX: 0, maxX: 240, y: 72, id: -2, isDock: true, dockRadius: 28)
        precondition(dock.cornerDrop(at: 0) == 28 && dock.cornerDrop(at: 240) == 28 && dock.cornerDrop(at: 120) == 0)
    }

    private static func dockLedgeComesFromReservedScreenSpace() {
        let screen = CGRect(x: 1470, y: -100, width: 1470, height: 956)
        func dock(_ visible: CGRect) -> DesktopWindowSnapshot.Surface? {
            DesktopWindowSnapshot.dockSurface(screen: screen, visible: visible, id: -2)
        }
        let bottom = dock(CGRect(x: 1470, y: -28, width: 1470, height: 851))!
        precondition(bottom.isDock && bottom.bounds == CGRect(x: 1470, y: -100, width: 1470, height: 72))
        let left = dock(CGRect(x: 1540, y: -100, width: 1400, height: 923))!
        precondition(left.bounds == CGRect(x: 1470, y: -100, width: 70, height: 923))
        let right = dock(CGRect(x: 1470, y: -100, width: 1400, height: 923))!
        precondition(right.bounds == CGRect(x: 2870, y: -100, width: 70, height: 923))
        precondition(bottom.spansSide)
        let trimmed = DesktopWindowSnapshot.dockSurface(
            screen: screen, visible: CGRect(x: 1470, y: -28, width: 1470, height: 851), id: -2,
            list: CGRect(x: 1800, y: -96, width: 800, height: 64))!
        precondition(!trimmed.spansSide && trimmed.bounds == CGRect(x: 1800, y: -100, width: 800, height: 72))
        let exact = DesktopWindowSnapshot(frame: screen, surfaces: [trimmed])
        precondition(exact.edges[0].minX == 330 && exact.edges[0].maxX == 1130 && exact.foreground[-1]?.count == 1)
        // A list on another display leaves the estimate in place.
        precondition(DesktopWindowSnapshot.dockSurface(
            screen: screen, visible: CGRect(x: 1470, y: -28, width: 1470, height: 851), id: -2,
            list: CGRect(x: 100, y: 8, width: 800, height: 64))!.spansSide)
        // Menu bar only, including the thin reveal strip of an auto-hidden Dock.
        precondition(dock(CGRect(x: 1470, y: -100, width: 1470, height: 923)) == nil)
        precondition(dock(CGRect(x: 1470, y: -96, width: 1470, height: 919)) == nil)

        let snapshot = DesktopWindowSnapshot(frame: screen, surfaces: [bottom])
        precondition(snapshot.edges == [DesktopEdge(minX: 0, maxX: 1470, y: 72, id: -2, isDock: true)])
        precondition(snapshot.foreground[-1] == [])
        var snow = SnowSimulation()
        snow.sync(width: screen.width, ground: true, ledges: snapshot.edges)
        precondition(snow.deposit(from: CGPoint(x: 700, y: 150), to: CGPoint(x: 700, y: -2), mass: 24))
        precondition(snow.banks.first { $0.edge.id == -2 }!.depth(at: 700) > 0)
    }

    private static func localizedImpactAndMovingLedge() {
        var snow = SnowSimulation()
        let edge = DesktopEdge(minX: 40, maxX: 110, y: 120, id: 1)
        snow.sync(width: size.width, ground: true, ledges: [edge])
        precondition(snow.deposit(from: CGPoint(x: 61, y: 175), to: CGPoint(x: 61, y: -2), mass: 28))
        precondition(snow.banks[0].depths.filter { $0 > 0 }.count == 1)
        precondition(snow.banks[1].depths.allSatisfy { $0 == 0 })

        let moved = DesktopEdge(minX: 65, maxX: 135, y: 149, id: edge.id)
        snow.sync(width: size.width, ground: true, ledges: [moved])
        precondition(snow.banks[0].depth(at: 86) > 0 && snow.banks[0].depth(at: 61) == 0)
        snow.sync(width: size.width, ground: true, ledges: [])
        precondition(snow.banks.count == 1 && snow.banks[0].edge.y == 0)
    }

    private static func sidewaysFlowFollowsWind() {
        var rightWind = SnowBank(edge: DesktopEdge(minX: 0, maxX: 63, y: 20))
        rightWind.deposit(77, at: rightWind.center(of: 4))
        var leftWind = rightWind
        for _ in 0..<15 {
            _ = rightWind.settle(dt: 1.0 / 30, wind: 1, maximum: 12)
            _ = leftWind.settle(dt: 1.0 / 30, wind: -1, maximum: 12)
        }
        precondition(rightWind.depths[5] > rightWind.depths[3])
        precondition(leftWind.depths[3] > leftWind.depths[5])
        precondition(abs(rightWind.depths.reduce(0, +) * rightWind.spacing - 77) < 0.01)
    }

    private static func cursorSweepsOnlyWhileMoving() {
        var snow = SnowSimulation()
        snow.sync(width: size.width, ground: true, ledges: [])
        precondition(snow.deposit(from: CGPoint(x: 82, y: 20), to: CGPoint(x: 82, y: -1), mass: 12))
        let original = snow.banks[0].depths
        let start = CGPoint(x: 73, y: 2)
        step(&snow, pointer: start)
        step(&snow, pointer: start)
        precondition(snow.banks[0].depths == original)
        step(&snow, pointer: CGPoint(x: 96, y: 2))
        precondition(snow.banks[0].depth(at: 82) < 1 && snow.banks[0].depth(at: 116) > 0)
    }

    private static func overflowReachesLowerLedge() {
        var snow = SnowSimulation()
        let upper = DesktopEdge(minX: 40, maxX: 110, y: 140, id: 1)
        let lower = DesktopEdge(minX: 15, maxX: 210, y: 75, id: 2)
        snow.sync(width: size.width, ground: true, ledges: [lower, upper])
        precondition(snow.deposit(from: CGPoint(x: 108, y: 200), to: CGPoint(x: 108, y: 20), mass: 140))
        var emitted = false
        for _ in 0..<150 {
            step(&snow, wind: 1)
            emitted = emitted || !snow.clumps.isEmpty
        }
        precondition(emitted && snow.banks[0].depths.reduce(0, +) > 0)
        precondition(snow.banks[2].depths.allSatisfy { $0 == 0 })
    }

    private static func draggingUsesBankSnowAndStacksThreeBalls() {
        var craft = SnowCraft()
        var banks = [makeCraftBank()]
        let originalMass = banks[0].depths.reduce(0, +)
        let start = CGPoint(x: 26, y: 9)
        _ = craft.update(size: size, pointer: start, pressed: false, banks: &banks)
        _ = craft.update(size: size, pointer: start, pressed: true, banks: &banks)
        _ = craft.update(size: size, pointer: start, pressed: false, banks: &banks)
        precondition(craft.visibleBalls.isEmpty && banks[0].depths.reduce(0, +) == originalMass)

        var radii: [CGFloat] = []
        for count in 1...3 {
            let drop = CGPoint(x: 178, y: CGFloat(16 + (count - 1) * 15))
            let (snowman, radius) = roll(&craft, bank: &banks, to: drop)
            radii.append(radius)
            if count < 3 {
                precondition(snowman == nil && craft.visibleBalls.count == count)
                precondition(craft.visibleBalls.last!.center.x == drop.x)
            } else {
                precondition(snowman?.origin == CGPoint(x: 178, y: 0) && craft.visibleBalls.isEmpty)
                precondition(snowman?.snowballs.parts.map { $0.width / 2 } == radii)
            }
        }
        precondition(banks[0].depths.reduce(0, +) < originalMass)
    }

    private static func pickingUpMovesAnExistingBall() {
        var craft = SnowCraft()
        var banks = [makeCraftBank()]
        _ = roll(&craft, bank: &banks, to: CGPoint(x: 172, y: 13))
        let center = craft.visibleBalls[0].center
        let newPosition = CGPoint(x: 208, y: 18)
        let bankBefore = banks[0].depths
        _ = craft.update(size: size, pointer: center, pressed: true, banks: &banks)
        _ = craft.update(size: size, pointer: newPosition, pressed: true, banks: &banks)
        _ = craft.update(size: size, pointer: newPosition, pressed: false, banks: &banks)
        precondition(craft.visibleBalls.count == 1 && craft.visibleBalls[0].center.x == newPosition.x)
        precondition(banks[0].depths == bankBefore)
    }

    private static func flickThrowsSnowballAlongMouseMotion() {
        for direction: CGFloat in [-1, 1] {
            var craft = SnowCraft()
            var banks = [makeCraftBank()]
            _ = roll(&craft, bank: &banks, to: CGPoint(x: 155, y: 13))
            let center = craft.visibleBalls[0].center
            _ = craft.update(size: size, pointer: center, pressed: true, banks: &banks)
            _ = craft.update(size: size, pointer: CGPoint(x: 150, y: 64), pressed: true, banks: &banks)
            let release = CGPoint(x: 150 + direction * 28, y: 83)
            _ = craft.update(size: size, pointer: release, pressed: true, banks: &banks)
            precondition(craft.update(size: size, pointer: release, pressed: false, banks: &banks) == nil)
            _ = craft.update(size: size, pointer: nil, pressed: false, banks: &banks)
            let airborne = craft.visibleBalls[0].center
            precondition(direction * (airborne.x - release.x) > 2)
            precondition(airborne.y > release.y)
        }
    }

    private static func stationaryReleaseDropsSnowball() {
        var craft = SnowCraft()
        var banks = [makeCraftBank()]
        _ = roll(&craft, bank: &banks, to: CGPoint(x: 155, y: 13))
        let center = craft.visibleBalls[0].center
        _ = craft.update(size: size, pointer: center, pressed: true, banks: &banks)
        _ = craft.update(size: size, pointer: CGPoint(x: 150, y: 64), pressed: true, banks: &banks)
        let release = CGPoint(x: 183, y: 85)
        _ = craft.update(size: size, pointer: release, pressed: true, banks: &banks)
        for _ in 0..<3 {
            _ = craft.update(size: size, pointer: release, pressed: true, banks: &banks)
        }
        _ = craft.update(size: size, pointer: release, pressed: false, banks: &banks)
        _ = craft.update(size: size, pointer: nil, pressed: false, banks: &banks)
        let dropped = craft.visibleBalls[0].center
        precondition(dropped.x == release.x && dropped.y < release.y)
    }

    private static func enteringAnotherDisplayDoesNotStartDrag() {
        var craft = SnowCraft()
        var banks = [makeCraftBank()]
        let original = banks[0].depths
        _ = craft.update(size: size, pointer: nil, pressed: false, banks: &banks)
        _ = craft.update(size: size, pointer: nil, pressed: true, banks: &banks)
        _ = craft.update(size: size, pointer: CGPoint(x: 20, y: 9), pressed: true, banks: &banks)
        _ = craft.update(size: size, pointer: CGPoint(x: 112, y: 9), pressed: true, banks: &banks)
        _ = craft.update(size: size, pointer: CGPoint(x: 130, y: 9), pressed: false, banks: &banks)
        precondition(craft.visibleBalls.isEmpty && banks[0].depths == original)
    }

    private static func makeCraftBank() -> SnowBank {
        var bank = SnowBank(edge: DesktopEdge(minX: 0, maxX: size.width, y: 0, id: -1))
        for index in bank.depths.indices where bank.center(of: index) < 120 {
            bank.deposit(bank.spacing * 11, at: bank.center(of: index))
        }
        return bank
    }

    private static func roll(_ craft: inout SnowCraft, bank: inout [SnowBank], to drop: CGPoint) -> (SnowCraft.CompletedSnowman?, CGFloat) {
        let start = CGPoint(x: 26, y: 9)
        _ = craft.update(size: size, pointer: start, pressed: false, banks: &bank)
        _ = craft.update(size: size, pointer: start, pressed: true, banks: &bank)
        _ = craft.update(size: size, pointer: CGPoint(x: 108, y: 9), pressed: true, banks: &bank)
        _ = craft.update(size: size, pointer: drop, pressed: true, banks: &bank)
        let radius = craft.visibleBalls.last!.radius
        return (craft.update(size: size, pointer: drop, pressed: false, banks: &bank), radius)
    }

    private static func cursorRollsSnowballAndPicksUpMoreSnow() {
        var craft = SnowCraft()
        var banks = [makeCraftBank()]
        _ = roll(&craft, bank: &banks, to: CGPoint(x: 153, y: 13))
        let original = craft.visibleBalls[0]
        for index in banks[0].depths.indices where banks[0].center(of: index) >= 160 {
            banks[0].deposit(banks[0].spacing * 25, at: banks[0].center(of: index))
        }
        _ = craft.update(size: size, pointer: CGPoint(x: 110, y: original.center.y), pressed: false, banks: &banks)
        _ = craft.update(size: size, pointer: CGPoint(x: 193, y: original.center.y), pressed: false, banks: &banks)
        let atContact = craft.visibleBalls[0].center.x
        for _ in 0..<10 {
            _ = craft.update(size: size, pointer: nil, pressed: false, banks: &banks)
        }
        let moved = craft.visibleBalls[0]
        precondition(moved.center.x > atContact && moved.center.x > original.center.x)
        precondition(moved.rotation < 0 && moved.radius > original.radius)
    }

    private static func rollingOffLedgeRespondsToImpactSpeed() {
        for height: CGFloat in [20, 70, 175] {
            var craft = SnowCraft()
            var upper = SnowBank(edge: DesktopEdge(minX: 25, maxX: 142, y: height, id: 1))
            for index in upper.depths.indices where upper.center(of: index) < 100 {
                upper.deposit(upper.spacing * 16, at: upper.center(of: index))
            }
            var banks = [upper]
            let start = CGPoint(x: 33, y: height + 9)
            let drop = CGPoint(x: 121, y: height + 11)
            _ = craft.update(size: size, pointer: start, pressed: false, banks: &banks)
            _ = craft.update(size: size, pointer: start, pressed: true, banks: &banks)
            _ = craft.update(size: size, pointer: drop, pressed: true, banks: &banks)
            _ = craft.update(size: size, pointer: drop, pressed: false, banks: &banks)
            let original = craft.visibleBalls[0]
            _ = craft.update(size: size, pointer: CGPoint(x: 74, y: original.center.y), pressed: false, banks: &banks)
            _ = craft.update(size: size, pointer: CGPoint(x: 174, y: original.center.y), pressed: false, banks: &banks)

            var fell = false
            var bounced = false
            var hitFloor = false
            var emitted: [SnowCraft.Impact] = []
            for _ in 0..<110 {
                _ = craft.update(size: size, pointer: nil, pressed: false, banks: &banks)
                emitted.append(contentsOf: craft.impacts)
                if let ball = craft.visibleBalls.first {
                    let bottom = ball.center.y - ball.radius * (1 - ball.compression)
                    fell = fell || (bottom > 0.01 && bottom < height - 0.01)
                    bounced = bounced || (hitFloor && bottom > 0.01)
                    hitFloor = hitFloor || abs(bottom) < 0.01
                }
            }
            precondition(fell)
            switch height {
            case 20:
                precondition(bounced && hitFloor && emitted.isEmpty && craft.visibleBalls[0].compression == 0)
            case 70:
                precondition(hitFloor && emitted.count == 1 && craft.visibleBalls[0].compression > 0)
                precondition(craft.visibleBalls[0].radius < original.radius)
            default:
                precondition(emitted.count == 1 && emitted[0].speed >= 390 && craft.visibleBalls.isEmpty)
            }
        }
    }

    private static func treeTrunkStaysOnFloor() {
        let display = CGRect(origin: .zero, size: size)
        for floor: CGFloat in [0, 48] {
            for angle: CGFloat in [0, 15, -30, 345, 150] {
                let saved = DecorationLayout(x: 0.8, y: 0.63, angle: angle)
                let tree = saved.groundedTree(in: display, floor: floor)
                let trunk = DecorationLayout.treeTrunk.applying(CGAffineTransform(rotationAngle: tree.radians))
                precondition(abs(tree.origin.y + trunk.minY - floor) < 0.001)
                precondition(abs(tree.origin.x - display.width * saved.x) < 0.001)
            }
        }
    }

    private static func depthLimitsAreIndependentAndCanBeLowered() {
        var snow = SnowSimulation()
        let ledge = DesktopEdge(minX: 60, maxX: 180, y: 65, id: 1)
        snow.sync(width: size.width, ground: true, ledges: [ledge])
        for x: CGFloat in [15, 90] {
            precondition(snow.deposit(from: CGPoint(x: x, y: 100), to: CGPoint(x: x, y: -1), mass: 900))
        }
        // The limit is the height of the tallest mound, so a short bank may stay a little under it.
        func reaches(_ limit: CGFloat, _ bank: SnowBank) -> Bool {
            (limit * 0.6...limit).contains(bank.depths.max()!)
        }
        let limits = SnowDepthLimits(ground: 9, surfaces: 4)
        snow.advance(dt: 1.0 / 30, size: size, count: 0, heavy: false, limits: limits, wind: 1, pointer: nil)
        precondition(reaches(4, snow.banks[0]))
        precondition(reaches(9, snow.banks[1]))
        let lowered = SnowDepthLimits(ground: 3, surfaces: 4)
        snow.advance(dt: 1.0 / 30, size: size, count: 0, heavy: false, limits: lowered, wind: 1, pointer: nil)
        precondition(reaches(3, snow.banks[1]))
        precondition(reaches(4, snow.banks[0]))
        precondition(!snow.clumps.isEmpty)
    }

    private static func legacyDeepSnowMigratesToDepthControls() {
        let initial = Preferences()
        precondition(initial.groundSnowDepth == 17 && initial.surfaceSnowDepth == 12)
        let data = try! JSONEncoder().encode(initial)
        var old = try! JSONSerialization.jsonObject(with: data) as! [String: Any]
        old["deeperSnow"] = true
        var migrated = try! JSONDecoder().decode(Preferences.self, from: JSONSerialization.data(withJSONObject: old))
        precondition(migrated.groundSnowDepth == 30 && migrated.surfaceSnowDepth == 22)
        migrated.groundSnowDepth = 40
        migrated.surfaceSnowDepth = 100
        let saved = try! JSONDecoder().decode(Preferences.self, from: JSONEncoder().encode(migrated))
        precondition(saved.groundSnowDepth == 40 && saved.surfaceSnowDepth == 64)
    }

    private static func snowmanFollowsItsWindowAndLandsOnLowerLedge() {
        let upper = DesktopEdge(minX: 25, maxX: 180, y: 80, id: 1)
        let moved = DesktopEdge(minX: 45, maxX: 200, y: 85, id: 1)
        let lower = DesktopEdge(minX: 30, maxX: 220, y: 66, id: 2)
        var body = SnowmanPhysics(origin: CGPoint(x: 100, y: 80), angle: 0, surfaces: [upper, lower])
        precondition(body.advance(dt: 1.0 / 30, width: size.width, surfaces: [moved, lower], pointer: nil) == nil)
        precondition(abs(body.origin.x - 120) < 0.01 && body.origin.y == 85)
        let firstFall = body.advance(dt: 1.0 / 30, width: size.width, surfaces: [lower], pointer: nil)
        precondition(firstFall == nil && (66..<85).contains(body.origin.y))
        for _ in 0..<30 {
            precondition(body.advance(dt: 1.0 / 30, width: size.width, surfaces: [lower], pointer: nil) == nil)
        }
        precondition(body.origin.y == 66 && body.isResting)
    }

    private static func snowmanCanToppleOrShatter() {
        let floor = DesktopEdge(minX: 0, maxX: size.width, y: 0, id: -1)
        var body = SnowmanPhysics(origin: CGPoint(x: 115, y: 0), angle: 0, surfaces: [floor])
        _ = body.advance(dt: 1.0 / 30, width: size.width, surfaces: [floor], pointer: CGPoint(x: 55, y: 69))
        _ = body.advance(dt: 1.0 / 30, width: size.width, surfaces: [floor], pointer: CGPoint(x: 145, y: 69))
        precondition(body.angle < 0 && body.origin.x > 115)
        var toppled: SnowCraft.Impact?
        for _ in 0..<20 where toppled == nil {
            toppled = body.advance(dt: 1.0 / 30, width: size.width, surfaces: [floor], pointer: nil)
        }
        precondition(toppled?.surface == floor.id && toppled!.point.x > 115)

        let ledge = DesktopEdge(minX: 50, maxX: 180, y: 150, id: 1)
        var falling = SnowmanPhysics(origin: CGPoint(x: 115, y: 150), angle: 0, surfaces: [floor, ledge])
        var landed: SnowCraft.Impact?
        for _ in 0..<50 where landed == nil {
            landed = falling.advance(dt: 1.0 / 30, width: size.width, surfaces: [floor], pointer: nil)
        }
        precondition(landed?.surface == floor.id && landed?.point.y == 0)
    }

    private static func snowmanSizesSurviveSavingAndAffectPhysics() {
        let snowballs = SnowmanSnowballs(base: 2_500, torso: 900, head: 400)
        let layout = DecorationLayout(x: 0.4, y: 0, snowballs: snowballs)
        let encoded = try! JSONEncoder().encode(layout)
        let saved = try! JSONDecoder().decode(DecorationLayout.self, from: encoded)
        precondition(saved.snowballs == snowballs)
        let parts = saved.snowballs!.parts
        precondition(parts.map(\.width) == [81, 51, 36])
        precondition(parts[0].minY == 0 && parts[2].minY < parts[1].maxY)

        let old = Data(#"{"x":0.4,"y":0,"angle":0,"lights":true}"#.utf8)
        precondition(try! JSONDecoder().decode(DecorationLayout.self, from: old).snowballs == nil)

        let floor = DesktopEdge(minX: 0, maxX: size.width, y: 0, id: -1)
        var body = SnowmanPhysics(origin: CGPoint(x: 120, y: 160), angle: 0, surfaces: [floor], snowballs: snowballs)
        var impact: SnowCraft.Impact?
        for _ in 0..<35 where impact == nil {
            impact = body.advance(dt: 1.0 / 30, width: size.width, surfaces: [floor], pointer: nil)
        }
        precondition(impact?.mass == snowballs.totalMass)
    }

    private static func foregroundWindowsCoverOnlyTheirOverlaps() {
        let frame = CGRect(origin: .zero, size: size)
        let front = DesktopWindowSnapshot.Surface(id: 1, bounds: CGRect(x: 82, y: 35, width: 65, height: 135))
        let back = DesktopWindowSnapshot.Surface(id: 2, bounds: CGRect(x: -35, y: 24, width: 249, height: 91))
        let dock = DesktopWindowSnapshot.Surface(id: 3, bounds: CGRect(x: 20, y: 0, width: 190, height: 53), isDock: true)
        let menu = DesktopWindowSnapshot.Surface(id: 4, bounds: CGRect(x: 54, y: 57, width: 88, height: 75), isDock: true)
        let snapshot = DesktopWindowSnapshot(frame: frame, surfaces: [dock, menu, front, back])
        precondition(snapshot.edges.map(\.id) == [3, 1, 2])
        precondition(snapshot.edges[2].minX == -35 && snapshot.edges[2].maxX == 214)
        precondition(snapshot.coveredLedges[2] == [82...147] && snapshot.coveredLedges[1] == nil)
        precondition(snapshot.foreground[2] == [dock.bounds, front.bounds])

        var snow = SnowSimulation()
        snow.sync(width: size.width, ground: false, ledges: snapshot.edges, coveredLedges: snapshot.coveredLedges)
        precondition(!snow.deposit(from: CGPoint(x: 95, y: 155), to: CGPoint(x: 95, y: 70), mass: 24))
        precondition(snow.deposit(from: CGPoint(x: 180, y: 155), to: CGPoint(x: 180, y: 70), mass: 24))
        let reordered = DesktopWindowSnapshot(frame: frame, surfaces: [dock, back, front])
        snow.sync(width: size.width, ground: false, ledges: reordered.edges, coveredLedges: reordered.coveredLedges)
        precondition(snow.banks.first(where: { $0.edge.id == 2 })!.depth(at: 180) > 0)
        precondition(snow.deposit(from: CGPoint(x: 95, y: 155), to: CGPoint(x: 95, y: 70), mass: 24))
    }

    private static func snowPersistsAcrossABriefWindowTransition() {
        var snow = SnowSimulation()
        let edge = DesktopEdge(minX: 45, maxX: 185, y: 90, id: 1)
        snow.sync(width: size.width, ground: false, ledges: [edge])
        precondition(snow.deposit(from: CGPoint(x: 95, y: 150), to: CGPoint(x: 95, y: 65), mass: 24))
        snow.sync(width: size.width, ground: false, ledges: [])
        precondition(snow.banks.isEmpty)
        precondition(!snow.deposit(from: CGPoint(x: 95, y: 150), to: CGPoint(x: 95, y: 65), mass: 24))
        for _ in 0..<10 { step(&snow) }
        snow.sync(width: size.width, ground: false, ledges: [edge])
        precondition(snow.banks[0].depth(at: 95) > 0)

        snow.sync(width: size.width, ground: false, ledges: [])
        for _ in 0..<30 { step(&snow) }
        snow.sync(width: size.width, ground: false, ledges: [edge])
        precondition(snow.banks[0].depths.allSatisfy { $0 == 0 })
    }

    private static func resizingPreservesSnowMass() {
        var bank = SnowBank(edge: DesktopEdge(minX: 25, maxX: 81, y: 120, id: 1))
        bank.deposit(56, at: bank.center(of: 3))
        bank.move(to: DesktopEdge(minX: -20, maxX: 106, y: 120, id: 1))
        precondition(abs(bank.depths.reduce(0, +) * bank.spacing - 56) < 0.001)
        precondition(bank.depths.filter { $0 > 0 }.count > 1)
    }

    private static func snowSlidesDownWallAndAccumulatesBelow() {
        let frame = CGRect(origin: .zero, size: size)
        let topWindow = DesktopWindowSnapshot.Surface(id: 1, bounds: CGRect(x: 65, y: 44, width: 95, height: 96))
        let lowerWindow = DesktopWindowSnapshot.Surface(id: 2, bounds: CGRect(x: 20, y: 3, width: 120, height: 25))
        let snapshot = DesktopWindowSnapshot(frame: frame, surfaces: [topWindow, lowerWindow])
        var snow = SnowSimulation()
        snow.sync(width: size.width, ground: true, ledges: snapshot.edges,
                  coveredLedges: snapshot.coveredLedges, walls: snapshot.snowWalls)
        var flake = SnowSimulation.Flake(position: CGPoint(x: 42, y: 100), velocity: CGVector(dx: 75, dy: -65),
                                         radius: 2, phase: 0)
        precondition(!snow.moveFlake(&flake, dt: 0.35, mass: 32))
        precondition(flake.wall?.windowID == 1 && flake.wall?.leftSide == true)
        precondition(flake.position.x == 63 && flake.velocity.dx == 0 && abs(flake.velocity.dy) < 65)
        let impacted = flake.position
        precondition(!snow.moveFlake(&flake, dt: 1.0 / 30, mass: 32))
        precondition(flake.position.x == impacted.x && flake.position.y < impacted.y)

        let moved = DesktopWindowSnapshot.Surface(id: 1, bounds: topWindow.bounds.offsetBy(dx: 12, dy: 0))
        let updated = DesktopWindowSnapshot(frame: frame, surfaces: [moved, lowerWindow])
        snow.sync(width: size.width, ground: true, ledges: updated.edges,
                  coveredLedges: updated.coveredLedges, walls: updated.snowWalls)
        precondition(!snow.moveFlake(&flake, dt: 1.0 / 30, mass: 32))
        precondition(flake.position.x == 75)
        var landed = false
        for _ in 0..<80 where !landed {
            landed = snow.moveFlake(&flake, dt: 1.0 / 30, mass: 32)
        }
        precondition(landed)
        precondition(snow.banks[1].depth(at: 75) > 0 && snow.banks[0].depths.allSatisfy { $0 == 0 })
        precondition(snow.banks[2].depths.allSatisfy { $0 == 0 })
    }

    private static func wallCollisionsRespectVisibilityAndBothSides() {
        let frame = CGRect(origin: .zero, size: size)
        let foreground = DesktopWindowSnapshot.Surface(id: 1, bounds: CGRect(x: 42, y: 74, width: 44, height: 41))
        let background = DesktopWindowSnapshot.Surface(id: 2, bounds: CGRect(x: 66, y: 40, width: 80, height: 115))
        let snapshot = DesktopWindowSnapshot(frame: frame, surfaces: [foreground, background])
        var snow = SnowSimulation()
        snow.sync(width: size.width, ground: false, ledges: snapshot.edges, walls: snapshot.snowWalls)
        var hidden = SnowSimulation.Flake(position: CGPoint(x: 59, y: 94), velocity: CGVector(dx: 68, dy: -20),
                                          radius: 2, phase: 0)
        precondition(!snow.moveFlake(&hidden, dt: 0.2, mass: 5) && hidden.wall == nil)
        var fromRight = SnowSimulation.Flake(position: CGPoint(x: 154, y: 104), velocity: CGVector(dx: -68, dy: -20),
                                             radius: 2, phase: 0)
        precondition(!snow.moveFlake(&fromRight, dt: 0.2, mass: 5))
        precondition(fromRight.wall?.windowID == 2 && fromRight.wall?.leftSide == false && fromRight.position.x == 148)
        var fromAbove = SnowSimulation.Flake(position: CGPoint(x: 115, y: 166), velocity: CGVector(dx: 4, dy: -40),
                                             radius: 2, phase: 0)
        precondition(snow.moveFlake(&fromAbove, dt: 0.4, mass: 5) && fromAbove.wall == nil)
        precondition(snow.banks[1].depth(at: 116) > 0)
    }

    private static func fasterWindowMovementShedsMoreSnow() {
        let original = DesktopEdge(minX: 35, maxX: 175, y: 120, id: 1)
        var initial = SnowBank(edge: original)
        initial.deposit(35, at: original.minX + 7)
        initial.deposit(35, at: original.minX + 63)
        initial.move(to: original, sampledAt: 0)
        let dt = 1.0 / 30
        func moved(by offset: CGFloat) -> DesktopEdge {
            DesktopEdge(minX: original.minX + offset, maxX: original.maxX + offset, y: original.y, id: original.id)
        }
        var slow = initial
        var moderate = initial
        var fast = initial
        slow.move(to: moved(by: 2), sampledAt: dt)
        moderate.move(to: moved(by: 14), sampledAt: dt)
        fast.move(to: moved(by: 36), sampledAt: dt)
        let slowShed = slow.advanceInertia(dt: dt)
        let moderateShed = moderate.advanceInertia(dt: dt)
        let fastShed = fast.advanceInertia(dt: dt)
        precondition(slowShed.isEmpty && !moderateShed.isEmpty && !fastShed.isEmpty)
        precondition(fastShed[0].mass > moderateShed[0].mass && fastShed[0].x < fast.edge.minX)
        precondition(abs(fast.depths.reduce(0, +) * fast.spacing + fastShed[0].mass - 70) < 0.001)
    }

    private static func centerSnowLagsThenMovesForwardWhenWindowBrakes() {
        let edge = DesktopEdge(minX: 0, maxX: 320, y: 120, id: 1)
        let dt = 1.0 / 30
        var bank = SnowBank(edge: edge)
        bank.deposit(36, at: 170)
        bank.move(to: edge, sampledAt: 0)
        func relativeCenter(_ bank: SnowBank) -> CGFloat {
            let weighted = bank.depths.indices.reduce(CGFloat(0)) { result, index in
                result + (bank.center(of: index) - bank.edge.minX) * bank.depths[index]
            }
            return weighted / bank.depths.reduce(0, +)
        }
        let original = relativeCenter(bank)
        for frame in 1...8 {
            let displacement = CGFloat(frame) * 19
            let moved = DesktopEdge(minX: displacement, maxX: 320 + displacement, y: 120, id: 1)
            bank.move(to: moved, sampledAt: CGFloat(frame) * dt)
            precondition(bank.advanceInertia(dt: dt).isEmpty)
        }
        let lagged = relativeCenter(bank)
        precondition(lagged < original - 35)
        bank.move(to: bank.edge, sampledAt: 9 * dt)
        precondition(bank.advanceInertia(dt: dt).isEmpty)
        precondition(relativeCenter(bank) > lagged)
    }

    private static func suddenDownwardMotionLiftsSnow() {
        let high = DesktopEdge(minX: 30, maxX: 200, y: 142, id: 1)
        let low = DesktopEdge(minX: 30, maxX: 200, y: 110, id: 1)
        let firstWall = DesktopSnowWall(windowID: 1, bounds: CGRect(x: 30, y: 62, width: 170, height: 80), foreground: [])
        let movedWall = DesktopSnowWall(windowID: 1, bounds: CGRect(x: 30, y: 30, width: 170, height: 80), foreground: [])
        let resizedWall = DesktopSnowWall(windowID: 1, bounds: CGRect(x: 30, y: 62, width: 170, height: 48), foreground: [])
        let dt = 1.0 / 30
        var snow = SnowSimulation()
        snow.sync(width: size.width, ground: true, ledges: [high], walls: [firstWall], sampledAt: 0)
        precondition(snow.deposit(from: CGPoint(x: 115, y: 172), to: CGPoint(x: 115, y: 139), mass: 45))
        var resizing = snow
        resizing.sync(width: size.width, ground: true, ledges: [low], walls: [resizedWall], sampledAt: dt)
        step(&resizing)
        precondition(resizing.clumps.isEmpty)

        snow.sync(width: size.width, ground: true, ledges: [low], walls: [movedWall], sampledAt: dt)
        step(&snow)
        precondition(snow.clumps.contains { $0.position.y > low.y && $0.mass > 0 })
        precondition(snow.banks[1].depths.allSatisfy { $0 == 0 })
    }

    private static func rainMeltsExistingSnowWithoutClearingIt() {
        var snow = SnowSimulation()
        snow.sync(width: size.width, ground: true, ledges: [])
        for x: CGFloat in [55, 92] {
            precondition(snow.deposit(from: CGPoint(x: x, y: 50), to: CGPoint(x: x, y: -1), mass: 60))
        }
        var materials = WeatherMaterials()
        materials.setSurfaces([], width: size.width, covered: [:])
        let original = snow.depth(at: 55, on: -1)
        let baseline = snow
        materials.select(.rain)
        precondition(snow.depth(at: 55, on: -1) == original)
        materials.advance(dt: 1.0 / 30, size: size, count: 0, wind: 0, pointer: nil, snow: &snow)
        precondition(snow.depth(at: 55, on: -1) < original && snow.depth(at: 55, on: -1) > 0)
        var drop = material(.rain, at: CGPoint(x: 55, y: 0))
        precondition(materials.hit(&drop, from: CGPoint(x: 55, y: 35), snow: &snow))
        precondition(snow.depth(at: 55, on: -1) < snow.depth(at: 92, on: -1))
        for _ in 0..<260 {
            materials.advance(dt: 1.0 / 30, size: size, count: 0, wind: 0, pointer: nil, snow: &snow)
        }
        precondition(!snow.hasDeposits)

        var drizzleSnow = baseline
        materials.select(.drizzle)
        for _ in 0..<260 {
            materials.advance(dt: 1.0 / 30, size: size, count: 0, wind: 0, pointer: nil, snow: &drizzleSnow)
        }
        precondition(drizzleSnow.hasDeposits)
    }

    private static func foliageStaysOnItsSurfaceAndCanBeSwept() {
        var snow = SnowSimulation()
        let edge = DesktopEdge(minX: 25, maxX: 135, y: 72, id: 1)
        var materials = WeatherMaterials()
        materials.setSurfaces([edge], width: size.width, covered: [:])
        materials.select(.leaves)
        for kind in [WeatherMaterials.Kind.leaf, .petal] {
            var leaf = material(kind, at: CGPoint(x: 91, y: 55))
            precondition(materials.hit(&leaf, from: CGPoint(x: 90, y: 85), snow: &snow))
        }
        precondition(materials.litter.count == 2 && materials.litter[1].layer > 0)
        materials.select(.rain)
        let moved = DesktopEdge(minX: 46, maxX: 156, y: 85, id: 1)
        materials.setSurfaces([moved], width: size.width, covered: [:])
        let originalX = materials.litter[0].x
        materials.advance(dt: 0.03, size: size, count: 0, wind: 0, pointer: nil, snow: &snow)
        precondition(abs(materials.litter[0].x - originalX - 21) < 0.01 && materials.litter[0].wetness > 0)
        materials.select(.snow)
        for x: CGFloat in [65, 174] {
            materials.advance(dt: 0.03, size: size, count: 0, wind: 0,
                              pointer: CGPoint(x: x, y: 85), snow: &snow)
        }
        precondition(materials.litter.isEmpty && materials.loose.count == 2)
    }

    private static func rainSplashesAndRunsOffToLowerSurfaces() {
        var snow = SnowSimulation()
        let edge = DesktopEdge(minX: 26, maxX: 132, y: 72, id: 1)
        var materials = WeatherMaterials()
        materials.setSurfaces([edge], width: size.width, covered: [:])
        var drop = material(.rain, at: CGPoint(x: 128, y: 59))
        precondition(materials.hit(&drop, from: CGPoint(x: 128, y: 100), snow: &snow))
        precondition(materials.splashes.count == 2 && materials.puddles.first?.edgeID == 1)
        var ranOff = false
        var reachedFloor = false
        for _ in 0..<60 {
            materials.advance(dt: 1.0 / 30, size: size, count: 0, wind: 0.5, pointer: nil, snow: &snow)
            ranOff = ranOff || materials.loose.contains(where: { $0.kind == .drizzle && $0.point.x > edge.maxX })
            reachedFloor = reachedFloor || materials.puddles.contains(where: { $0.edgeID == -1 && $0.water > 0.19 })
        }
        precondition(ranOff && reachedFloor)
        for _ in 0..<100 {
            materials.advance(dt: 1.0 / 30, size: size, count: 0, wind: 0, pointer: nil, snow: &snow)
        }
        precondition(materials.puddles.isEmpty)
    }

    private static func material(_ kind: WeatherMaterials.Kind, at point: CGPoint) -> WeatherMaterials.Particle {
        WeatherMaterials.Particle(kind: kind, point: point, velocity: CGVector(dx: 0, dy: -250),
                                  radius: 2, phase: 0, angle: 0)
    }

    private static func step(_ snow: inout SnowSimulation, wind: CGFloat = 0, pointer: CGPoint? = nil) {
        snow.advance(dt: 1.0 / 30, size: size, count: 0, heavy: false, limits: .standard,
                     wind: wind, pointer: pointer)
    }
    private static func powerSavingFollowsTheChosenMode() {
        var preferences = Preferences()
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        let legacy = try! encoder.encode(preferences)
        precondition((try! decoder.decode(Preferences.self, from: legacy)).powerSaving == .automatic)
        // The switch of earlier versions, when it was on.
        var old = try! JSONSerialization.jsonObject(with: legacy) as! [String: Any]
        old["weatherBatterySaver"] = true
        let on = try! decoder.decode(Preferences.self, from: JSONSerialization.data(withJSONObject: old))
        precondition(on.powerSaving == .always && !on.keepsFullFrameRate)
        preferences.powerSaving = .never
        preferences.keepsFullFrameRate = true
        let saved = try! decoder.decode(Preferences.self, from: encoder.encode(preferences))
        precondition(saved.powerSaving == .never && saved.keepsFullFrameRate)

        func active(_ mode: PowerSaving, battery: Bool = false, low: Bool = false, hot: Bool = false) -> Bool {
            mode.isActive(onBattery: battery, lowPowerMode: low, hot: hot)
        }
        precondition(!active(.automatic) && active(.automatic, battery: true))
        precondition(active(.automatic, low: true) && active(.automatic, hot: true))
        precondition(active(.always) && !active(.never, battery: true, low: true, hot: true))
    }

    private static func overflowSlidesOffTheBank() {
        var snow = SnowSimulation()
        let size = CGSize(width: 600, height: 400)
        let ledge = DesktopEdge(minX: 100, maxX: 500, y: 200, id: 1)
        snow.sync(width: size.width, ground: false, ledges: [ledge])
        for x in stride(from: 103.5, to: 500, by: 7) {
            snow.deposit(from: CGPoint(x: x, y: 260), to: CGPoint(x: x, y: 199), mass: 120)
        }
        var started = 0, fell = 0, wasSliding = false
        for frame in 0..<600 {
            snow.advance(dt: 1.0 / 60, size: size, count: 0, heavy: false, limits: .standard, wind: 0, pointer: nil)
            for crumb in snow.clumps {
                if let path = crumb.slide {
                    // Still touching the snow it came from.
                    let x = path.right ? ledge.maxX - path.inset : ledge.minX + path.inset
                    let surface = CGPoint(x: x, y: ledge.y + snow.banks[0].rise(at: x))
                    let gap = hypot(crumb.position.x - surface.x, crumb.position.y - surface.y)
                    // Skips the first moments, while the overfull bank itself drops to its limit.
                    precondition(path.inset < 27 && (frame < 30 || gap < crumb.radius + 1.5), "gap \(gap) radius \(crumb.radius) inset \(path.inset) frame \(frame)")
                    started += 1
                } else {
                    precondition(crumb.position.x <= ledge.minX || crumb.position.x >= ledge.maxX)
                    fell += 1
                }
            }
            wasSliding = snow.clumps.contains { $0.slide != nil }
        }
        precondition(started > 0 && fell > 0)
        // A window that closes lets go of the snow still sliding on it.
        if wasSliding {
            snow.sync(width: size.width, ground: false, ledges: [])
            snow.advance(dt: 1.0 / 60, size: size, count: 0, heavy: false, limits: .standard, wind: 0, pointer: nil)
            precondition(snow.clumps.allSatisfy { $0.slide == nil })
        }
    }

    private static func fullDockShedsOnlyWhenSwept() {
        var snow = SnowSimulation()
        let size = CGSize(width: 600, height: 400)
        let dock = DesktopEdge(minX: 100, maxX: 500, y: 74, id: -2, isDock: true, dockRadius: 28)
        snow.sync(width: size.width, ground: false, ledges: [dock])
        func step(_ pointer: CGPoint? = nil, wind: CGFloat = 0) {
            snow.advance(dt: 1.0 / 60, size: size, count: 100, heavy: true, limits: .standard, wind: wind, pointer: pointer)
            if pointer == nil { precondition(snow.clumps.isEmpty) }
        }
        for x in stride(from: 103.5, to: 500, by: 7) {
            snow.deposit(from: CGPoint(x: x, y: 260), to: CGPoint(x: x, y: 73), mass: 120)
        }
        for frame in 0..<1800 { step(wind: frame < 900 ? 0 : 1) }
        precondition(snow.banks[0].depths.max()! <= 12.001 && snow.banks[0].depth(at: 300) > 6)
        for x in stride(from: 200.0, through: 400, by: 10) { step(CGPoint(x: x, y: 80)) }
        precondition(!snow.clumps.isEmpty && snow.banks[0].depth(at: 300) < 3)
    }

    private static func fullBanksEndInARoundedLip() {
        for dock in [false, true] {
            var bank = SnowBank(edge: DesktopEdge(minX: 0, maxX: 700, y: 0, id: dock ? -2 : 4, isDock: dock, dockRadius: 28))
            for _ in 0..<600 {
                for x in stride(from: 3.5, to: 700, by: 7) { bank.deposit(8, at: x) }
                _ = bank.settle(dt: 1.0 / 30, wind: 0, maximum: 20)
                _ = bank.enforceLimit(20, wind: 0)
            }
            for right in [false, true] {
                func rise(_ inset: CGFloat) -> CGFloat { bank.rise(at: right ? 700 - inset : inset) }
                // Thick close to the end, then down in one curve that gets steeper all the way.
                precondition(rise(12) > 8 && rise(24) > 10)
                precondition(rise(12) - rise(6) < rise(6) - rise(1))
                precondition(rise(1) < 0 && rise(1) > -bank.edge.radius * 0.5)
            }
        }
        // Bare corners stay bare.
        let bare = SnowBank(edge: DesktopEdge(minX: 0, maxX: 700, y: 0, id: 4))
        precondition(bare.rise(at: 3) == -bare.edge.cornerDrop(at: 3))
    }

    private static func snowHangsOverWindowsButNotTheDock() {
        func bank(_ id: Int, dock: Bool = false) -> SnowBank {
            SnowBank(edge: DesktopEdge(minX: 0, maxX: 700, y: 0, id: id, isDock: dock, dockRadius: 28))
        }
        let window = bank(4)
        for x in stride(from: 0, through: 700, by: 1) {
            let x = CGFloat(x)
            let full = window.overhang(at: x, depth: 20)
            precondition(full > 1 && full <= SnowBank.overhangLimit)
            precondition(window.overhang(at: x, depth: 2) < 1 && window.overhang(at: x, depth: 0) == 0)
            precondition(bank(-2, dock: true).overhang(at: x, depth: 20) == 0 && bank(-1).overhang(at: x, depth: 20) == 0)
        }
        for dock in [false, true] {
            var full = bank(dock ? -2 : 4, dock: dock)
            for x in stride(from: 3.5, to: 700, by: 7) { full.deposit(140, at: x) }
            let crown = full.crown(right: false, in: full.contour)!
            for x in stride(from: crown.inset, through: 60, by: 0.5) {
                let under = full.underside(at: x, inset: x - crown.inset, depth: 20, crown: crown)
                // Clear of the Dock's face, and of a window's close button: 14 pt wide, 9 pt from both sides.
                let button = abs(x - 16) < 7 ? 16 - sqrt(49 - (x - 16) * (x - 16)) : .infinity
                precondition(dock ? under <= full.edge.cornerDrop(at: x) : under + 2 < button)
            }
        }
    }

    private static func fullBanksKeepTheirMounds() {
        var bank = SnowBank(edge: DesktopEdge(minX: 0, maxX: 700, y: 0, id: -1))
        for x in stride(from: 3.5, to: 700, by: 7) { bank.deposit(400, at: x) }
        _ = bank.enforceLimit(20, wind: 0)
        let outline = bank.contour.dropFirst(5).dropLast(5)
        precondition(outline.max()! <= 20 && outline.max()! - outline.min()! > 3)
    }

    private static func banksRepaintOnlyWhenTheyLookDifferent() {
        var bank = SnowBank(edge: DesktopEdge(minX: 0, maxX: 700, y: 0, id: 1))
        let drawn = bank.contour
        bank.deposit(0.7, at: 350)
        precondition(!SnowBank.looksDifferent(bank.contour, from: drawn))
        // Small amounts add up against what was drawn, so slow growth is never missed.
        for _ in 0..<20 { bank.deposit(0.7, at: 350) }
        precondition(SnowBank.looksDifferent(bank.contour, from: drawn))
        precondition(SnowBank.looksDifferent([1, 1], from: [1]))
    }

    private static func snowReturnsAfterReopening() {
        let window = DesktopEdge(minX: 100, maxX: 500, y: 300, id: 42)
        let dock = DesktopEdge(minX: 200, maxX: 600, y: 70, id: -2, isDock: true, dockRadius: 20)
        var banks = [window, dock, DesktopEdge(minX: 0, maxX: 800, y: 0, id: -1)].map { SnowBank(edge: $0) }
        for index in banks.indices { banks[index].deposit(140, at: 350) }
        let saved = SavedSnow(
            banks: banks.map { SavedSnow.Bank(edge: $0.edge, depths: $0.depths) },
            balls: [SavedSnow.Balls(base: CGPoint(x: 300, y: 300), surface: window, masses: [400])])
        let data = SnowStore.encode(["display": saved], login: "a")!

        func reopen(login: String) -> (SnowSimulation, SnowCraft) {
            let loaded = SnowStore.decode(data, login: login)["display"]!
            var snow = SnowSimulation()
            var craft = SnowCraft()
            snow.restore(loaded.banks)
            craft.restore(loaded.balls)
            // The Dock has another id, as when the displays are listed in another order.
            let movedDock = DesktopEdge(minX: 200, maxX: 600, y: 70, id: -3, isDock: true, dockRadius: 20)
            snow.sync(width: 800, ground: true, ledges: [movedDock, window], sampledAt: 1)
            _ = snow.updateCraft(&craft, size: CGSize(width: 800, height: 600), pointer: nil, pressed: false,
                                 dt: 1.0 / 60, inputInterval: 1.0 / 60)
            return (snow, craft)
        }
        let (same, ball) = reopen(login: "a")
        precondition([-3, 42, -1].allSatisfy { same.depth(at: 350, on: $0) > 5 })
        precondition(ball.visibleBalls.count == 1 && ball.visibleBalls[0].center.x == 300)

        // After a new login the same window number belongs to another window.
        let (later, _) = reopen(login: "b")
        precondition(later.depth(at: 350, on: 42) == 0)
        precondition([-3, -1].allSatisfy { later.depth(at: 350, on: $0) > 5 })

        // Unreadable or mismatched data must not stop the app from opening.
        precondition(SnowStore.decode(Data("x".utf8), login: "a").isEmpty)
        precondition(SnowBank(SavedSnow.Bank(edge: window, depths: [1, 2])) == nil)
    }

    private static func interruptionKeepsCraftedBalls() {
        let ledge = DesktopEdge(minX: 0, maxX: 600, y: 100, id: 1)
        var banks = [SnowBank(edge: ledge)]
        for x in stride(from: 3.0, to: 600, by: 7) { banks[0].deposit(70, at: x) }
        let size = CGSize(width: 600, height: 400)
        var craft = SnowCraft()
        func frame(_ point: CGPoint?, pressed: Bool) {
            _ = craft.update(size: size, pointer: point, pressed: pressed, dt: 1.0 / 60, banks: &banks)
        }
        func roll(from start: CGFloat, release: Bool) {
            frame(CGPoint(x: start, y: 108), pressed: false)
            for step in 0...20 { frame(CGPoint(x: start + CGFloat(step) * 5, y: 108), pressed: true) }
            if release { frame(CGPoint(x: start + 100, y: 108), pressed: false) }
        }
        roll(from: 60, release: true)
        for _ in 0..<60 { frame(nil, pressed: false) }
        let placed = craft.visibleBalls
        precondition(placed.count == 1)

        // Interrupted with nothing in hand: the pointer returning elsewhere must not move the ball.
        craft.suspend()
        frame(CGPoint(x: 400, y: 300), pressed: false)
        frame(CGPoint(x: 400, y: 300), pressed: false)
        precondition(craft.visibleBalls == placed)

        // Interrupted while holding a second ball: it stays near where it was held, not at the new pointer.
        roll(from: 300, release: false)
        precondition(craft.visibleBalls.count == 2)
        craft.suspend()
        for _ in 0..<60 { frame(CGPoint(x: 560, y: 300), pressed: false) }
        precondition(craft.visibleBalls.count == 2 && craft.visibleBalls.contains { abs($0.center.x - 400) < 30 })
    }

    private static func screenSaverEndsOnlyAfterNewInput() {
        // Nothing touched since long before it started, then the click that started it, then a later key.
        precondition(!DesktopSaver.inputArrived(idleSeconds: 300, sinceStart: 5))
        precondition(!DesktopSaver.inputArrived(idleSeconds: 4.8, sinceStart: 5))
        precondition(DesktopSaver.inputArrived(idleSeconds: 0.1, sinceStart: 5))
    }

    private static func sweepingClearsThePathAndThrowsClumps() {
        var snow = SnowSimulation()
        let size = CGSize(width: 600, height: 400)
        let ledge = DesktopEdge(minX: 100, maxX: 500, y: 200, id: 1)
        snow.sync(width: size.width, ground: false, ledges: [ledge])
        for x in stride(from: 103.5, to: 500, by: 7) {
            snow.deposit(from: CGPoint(x: x, y: 230), to: CGPoint(x: x, y: 199), mass: 63)
        }
        func total() -> CGFloat {
            snow.banks.reduce(0) { $0 + $1.depths.reduce(0, +) * $1.spacing } + snow.clumps.reduce(0) { $0 + $1.mass }
        }
        func step(_ pointer: CGPoint?) {
            snow.advance(dt: 1.0 / 60, size: size, count: 0, heavy: false, limits: .standard, wind: 0, pointer: pointer)
        }
        step(nil)
        let before = total()
        var most = 0
        var highest: CGFloat = 0
        for x in stride(from: 180.0, through: 400, by: 10) {
            step(CGPoint(x: x, y: 206))
            most = max(most, snow.clumps.count)
        }
        // The path is cleared, and no snow is invented.
        precondition(snow.banks[0].depth(at: 300) < 2 && total() <= before)
        for _ in 0..<20 { step(nil); highest = max(highest, snow.clumps.map(\.position.y).max() ?? 0) }
        precondition(most >= 6 && highest > 215 && highest < 270)
        precondition(snow.banks[0].depths.allSatisfy { $0 <= 12.001 })
    }

    private static func flakesFallSlowlyWithDepth() {
        for heavy in [false, true] {
            var snow = SnowSimulation()
            let size = CGSize(width: 800, height: 900)
            for _ in 0..<90 {
                snow.advance(dt: 1.0 / 30, size: size, count: 100, heavy: heavy, limits: .standard, wind: 0, pointer: nil)
            }
            precondition(snow.flakes.count == 100)
            let bySize = snow.flakes.sorted { $0.radius < $1.radius }
            precondition(bySize.allSatisfy { (17...54).contains(-$0.velocity.dy) && abs($0.velocity.dx) <= 6.1 })
            precondition(bySize[0].velocity.dy > bySize[99].velocity.dy && bySize[0].opacity < bySize[99].opacity)
        }
    }

    private static func stageManagerStripHoldsNoSnow() {
        func window(_ id: Int, _ owner: String, _ rect: CGRect) -> [String: Any] {
            [kCGWindowNumber as String: id, kCGWindowOwnerName as String: owner, kCGWindowLayer as String: 0,
             kCGWindowAlpha as String: 1.0, kCGWindowBounds as String: rect.dictionaryRepresentation]
        }
        let thumbnail = CGRect(x: 16, y: 355, width: 86, height: 110)
        let surfaces = DesktopWindowSnapshot.windowSurfaces(from: [
            window(1, "Editor", CGRect(x: 263, y: 69, width: 1170, height: 812)),
            window(2, "WindowManager", CGRect(x: -7, y: 419, width: 66, height: 82)),
            window(3, "WindowManager", thumbnail),
            window(4, "System Settings", thumbnail.offsetBy(dx: 0.5, dy: 0))
        ], mainTop: 956)
        precondition(surfaces.map(\.holdsSnow) == [true, false, false, false])
        let snapshot = DesktopWindowSnapshot(frame: CGRect(x: 0, y: 0, width: 1470, height: 956), surfaces: surfaces)
        precondition(snapshot.edges.map(\.id) == [1] && snapshot.snowWalls.map(\.windowID) == [1])
        // They still hide floor snow behind them.
        precondition(snapshot.foreground[-1]?.count == 4)
    }

    private static func originalWallpaperSurvivesSaving() {
        var preferences = Preferences()
        let legacy = try! JSONEncoder().encode(preferences)
        precondition(try! JSONDecoder().decode(Preferences.self, from: legacy).originalWallpapers == nil)
        let original = OriginalWallpaper(url: URL(fileURLWithPath: "/tmp/holiday photo.png"), options: [
            .imageScaling: NSNumber(value: NSImageScaling.scaleNone.rawValue), .allowClipping: NSNumber(value: false),
            .fillColor: NSColor(srgbRed: 0.25, green: 0.5, blue: 0.75, alpha: 1)
        ])
        preferences.originalWallpapers = ["display": original]
        let saved = try! JSONEncoder().encode(preferences)
        let loaded = try! JSONDecoder().decode(Preferences.self, from: saved).originalWallpapers!["display"]!
        precondition(loaded == original && !loaded.isSystemDefault && loaded.options.count == 3)
        precondition((loaded.options[.imageScaling] as? NSNumber)?.uintValue == NSImageScaling.scaleNone.rawValue)
    }

}
