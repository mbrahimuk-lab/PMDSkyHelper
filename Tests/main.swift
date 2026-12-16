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
