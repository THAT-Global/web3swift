//
//  NormalizedAddressTests.swift
//  Web3CoreTests
//
//  THAT fork, 2026-12-10. `normalizedAddress` lower-cases the address without first working out its EIP-55 checksum
//  (a keccak-256 and a walk of the string) only to lower-case that. These cells pin it equal to the definition it
//  replaces, `address.lowercased()`, over every shape of address string the apps hand `init(_address:)`.
//

import XCTest
@testable import Web3Core

final class NormalizedAddressTests: XCTestCase {

    /// The definition it replaces.
    private func reference(_ address: EthereumAddress) -> String { address.address.lowercased() }

    func testEqualsTheLowerCasedChecksumForEveryShape() {
        var seed: UInt64 = 0x5EED
        func nextHex() -> String {
            (0..<40).map { _ -> String in
                seed = seed &* 6364136223846793005 &+ 1442695040888963407
                return String((seed >> 33) % 16, radix: 16)
            }.joined()
        }
        for _ in 0..<500 {
            let hex = nextHex()
            let checksummed = EthereumAddress.toChecksumAddress(hex)!
            for written in ["0x" + hex, hex, "0x" + hex.uppercased(), checksummed, String(checksummed.dropFirst(2)),
                            "0X" + hex.uppercased()] {
                let address = EthereumAddress(_address: written)
                XCTAssertEqual(address.normalizedAddress, reference(address), written)
            }
        }
    }

    func testKnownAddresses() {
        let written = "0x5aAeb6053F3E94C9b9A09f33669435E7Ef1BeAed"
        XCTAssertEqual(EthereumAddress(_address: written).normalizedAddress, "0x5aaeb6053f3e94c9b9a09f33669435e7ef1beaed")
        XCTAssertEqual(EthereumAddress(written)?.normalizedAddress, "0x5aaeb6053f3e94c9b9a09f33669435e7ef1beaed")
        XCTAssertEqual(EthereumAddress.contractDeploymentAddress().normalizedAddress, "0x")
    }
}
