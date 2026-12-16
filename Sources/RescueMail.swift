import Foundation

extension PMDCrypto {
    // C2SP rev 0, ARM9 rescue permutation. Each entry is a displayed position.
    private static let rescueOrder = [
        13,7,25,15,4,29,42,49,8,19,45,24,14,26,27,41,1,32,
        33,34,17,51,38,0,53,10,43,31,18,35,44,23,39,16,28,48,
        11,2,36,9,50,5,40,52,46,3,30,12,37,20,47,22,6,21
    ]

    static func rescueText(_ input: String) -> String {
        String(input.uppercased().filter { !$0.isWhitespace })
            .replacingOccurrences(of: "♂", with: "#")
            .replacingOccurrences(of: "♀", with: "%")
    }

    private static func rescueChecksum(_ bytes: [UInt8]) -> UInt8 {
        var sum: UInt8 = 0
        for i in 1...32 { sum = sum &+ bytes[i] &+ UInt8(i) }
        return sum
    }

    private static func transformRescue(_ bytes: inout [UInt8], decrypt: Bool) {
        let seed = Int(bytes[0])
        let period = 8 + seed / 16 + seed % 16
        let direction = seed.isMultiple(of: 2) ? -1 : 1
        for i in 1...32 {
            let offset = ((i - 1) % period) * direction
            let key = skyKey[(seed + offset) & 255]
            bytes[i] = decrypt ? bytes[i] &- key : bytes[i] &+ key
        }
    }

    static func decodeRescue(_ input: String) throws -> [UInt8] {
        let chars = Array(rescueText(input))
        guard chars.count == 54 else {
            throw MailConversionError.invalidLength(expected: 54, actual: chars.count)
        }
        var bytes = [UInt8](repeating: 0, count: 34)
        for (i, position) in rescueOrder.enumerated() {
            let ch = chars[position]
            guard let value = skyCharset.firstIndex(of: ch) else {
                throw MailConversionError.invalidCharacter(ch)
            }
            for bit in 0..<5 {
                let p = i * 5 + bit
                bytes[p / 8] |= UInt8((value >> bit) & 1) << (p % 8)
            }
        }
        transformRescue(&bytes, decrypt: true)
        guard bytes[33] == 0, bytes[0] == rescueChecksum(bytes) else {
            throw MailConversionError.badRescue
        }
        return Array(bytes[1...32])
    }

    static func isValidSOSChecksum(_ input: String) -> Bool {
        guard let body = try? decodeRescue(input) else { return false }
        return (body[0] & 15) == 1
    }

    static func convertSOSToAOK(sosInput: String, region: GameRegion) throws -> String {
        guard region == .europe else { throw MailConversionError.wrongRegion }
        let sos = try decodeRescue(sosInput)
        guard (sos[0] & 15) == 1 else { throw MailConversionError.notSOS }
        // C2SP 0205C8C4: payload offsets exclude the checksum. Only SOS has
        // the 24-bit seed. A-OK has two extra 10-bit fields instead.
        var bytes = [UInt8](repeating: 0, count: 34)
        func write(_ start: Int, _ bits: Int, _ source: [UInt8], from: Int = 0) {
            for i in 0..<bits {
                let p = from + i
                let bit = (source[p / 8] >> (p % 8)) & 1
                bytes[1 + (start+i)/8] |= bit << ((start+i)%8)
            }
        }
        write(0, 4, [4])
        write(4, 14, sos, from: 4)       // dungeon and floor
        write(18, 68, sos, from: 42)     // original request ID and language
        write(86, 24, Array("SKY".utf8)) // zero-padded team name
        // Password replies cannot carry a helper or item. Leave both fields zero.
        write(186, 64, Array("SKYHELP1".utf8))
        write(250, 2, [2])
        bytes[0] = rescueChecksum(bytes)
        transformRescue(&bytes, decrypt: false)
        var output = Array(repeating: Character(" "), count: 54)
        for (i, position) in rescueOrder.enumerated() {
            let p = 5*i
            let low = Int(bytes[p/8])
            let high = (p/8 + 1 < bytes.count) ? Int(bytes[p/8+1]) : 0
            let pair = low | (high << 8)
            output[position] = skyCharset[(pair >> (p%8)) & 31]
        }
        return formatGroups(String(output), groupSize: 6, perLine: 3)
    }
}
