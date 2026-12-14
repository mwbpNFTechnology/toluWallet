//
//  Se05xTag+Read.swift
//  toluWallet
//
//  Read operations the wallet needs: the chip's unique id, a key's public
//  point and where the key came from. Trimmed from toluTag's read extension.
//  All go through `execute`, so they work inside a session.
//

import Foundation

extension Se05xTag {

    /// The chip's factory unique identifier, as `0x`-prefixed hex.
    func readUniqueId() async throws -> String {
        let response = try await execute(cla: Se05x.cla, ins: Se05x.insRead,
                                         p1: Se05x.p1Default, p2: Se05x.p2Default,
                                         data: Tlv.encode(Se05x.tag1, Se05x.reservedUniqueId),
                                         extendedLength: true, operation: "read unique id")
        let value = Tlv.findValue(response, tag: Se05x.tag1) ?? response
        var hex = Hex.string(value)
        if hex.count < 40 { hex = String(repeating: "0", count: 40 - hex.count) + hex }
        return "0x" + hex
    }

    /// The uncompressed public key (`0x04 || X || Y`, 65 bytes) of a key pair.
    /// Only a point on secp256k1 counts: a key on another curve would give an
    /// address that nothing can sign for.
    func readPublicKeyPoint(objectId: [UInt8]) async throws -> [UInt8] {
        let response = try await execute(cla: Se05x.cla, ins: Se05x.insRead,
                                         p1: Se05x.p1Default, p2: Se05x.p2Default,
                                         data: Tlv.encode(Se05x.tag1, objectId),
                                         extendedLength: true, operation: "read public key")
        var foundPoint = false
        var i = 0
        while i + 65 <= response.count {
            if response[i] == 0x04 {
                let point = Array(response[i..<i + 65])
                if Secp256k1.isOnCurve(point) { return point }
                foundPoint = true
            }
            i += 1
        }
        throw foundPoint ? Se05xError.notSecp256k1 : Se05xError.noKey
    }

    /// The Origin attribute of an object: 0x01 written onto the tag, 0x02
    /// generated inside it, 0x03 provisioned by NXP. It sits 5 bytes from the
    /// end of the attributes (origin, then a 4-byte version), as toluTag reads it.
    func readOrigin(objectId: [UInt8]) async throws -> UInt8 {
        let response = try await execute(cla: Se05x.cla, ins: Se05x.insRead,
                                         p1: Se05x.p1Default, p2: Se05x.p2Attributes,
                                         data: Tlv.encode(Se05x.tag1, objectId),
                                         operation: "read attributes")
        guard let attributes = Tlv.findValue(response, tag: Se05x.tag3), attributes.count >= 19 else {
            throw Se05xError.apdu("read attributes", 0, 0)
        }
        return attributes[attributes.count - 5]
    }
}
