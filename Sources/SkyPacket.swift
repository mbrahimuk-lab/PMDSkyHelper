import Foundation

struct SkyPacket {
    let frame: UInt32
    let dungeon: Int
    let floor: Int

    init?(_ data: Data) {
        guard data.count == 10, data.prefix(4).elementsEqual("PMD1".utf8) else { return nil }
        let bytes = Array(data)
        frame = bytes[4..<8].reversed().reduce(UInt32(0)) { ($0 << 8) | UInt32($1) }
        dungeon = Int(bytes[8])
        floor = Int(bytes[9])
        guard (1...212).contains(dungeon), ![105,106,171,172,173].contains(dungeon),
              (1...99).contains(floor) else { return nil }
    }
}
