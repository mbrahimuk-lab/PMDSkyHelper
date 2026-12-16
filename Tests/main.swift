import Foundation

let fixture = Data([80,77,68,49,88,2,0,0,1,3])
let parsed = SkyPacket(fixture)!
precondition(parsed.frame == 600 && parsed.dungeon == 1 && parsed.floor == 3)
precondition(SkyPacket(fixture.dropLast()) == nil)
precondition(SkyPacket(fixture + Data([0])) == nil)
for (index, value) in [(0,0),(8,0),(8,105),(8,173),(8,213),(9,0),(9,100)] {
    var bad = fixture
    bad[index] = UInt8(value)
    precondition(SkyPacket(bad) == nil)
}

// Independently generated with the public-domain wm.js implementation.
for (region, seed, expected) in [
    (GameRegion.europe, 300000, "N@48&5QS&0TM&@7MR8H6#PWN3N81C4CKF1"),
    (.europe, 300001, "K+5Y&9010T78K659T6QKTSRS70YQP30CN6"),
    (.europe, 300002, "#N1JCXHX8K5QM@R-P95K-7&K7%98%H+2-8"),
    (.usa, 300000, "1FM&MPT7@#6&484Q5C8@S0KRN8C&1NN3WH")
] {
    let code = PMDCrypto.generateWonderMailS(region: region, missionType: .rescueClient,
        dungeonID: 1, floor: 2, clientID: 25, targetID: 1, targetItemID: 73,
        rewardType: .item, rewardItemID: 93, flavorSeed: UInt32(seed))
    precondition(PMDCrypto.stripFormatting(code) == expected)
    let decoded = try! PMDCrypto.decodeWonderMailS(code).get()
    precondition(decoded.floor == 2 && decoded.rewardItemName == "Golden Seed" && decoded.targetName == "Pikachu")
    if case .success = PMDCrypto.decodeWonderMailS("X" + String(expected.dropFirst())) { fatalError("Bad CRC") }
}
print("::notice::Four independent WMS vectors and PMD1 tests passed")
