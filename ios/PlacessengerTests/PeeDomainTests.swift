import XCTest
@testable import PeeDomain

final class PeeDomainTests: XCTestCase {
    private let publishedAt = Date(timeIntervalSince1970: 1_000)

    func testPublicationTrimsTextAndMakesBlankTitleOptional() throws {
        let (pee, _) = try makePee(title: " \n ", text: "  Ein Pee am Ort.  ")

        XCTAssertNil(pee.metadata.title)
        XCTAssertEqual(pee.content.text, "Ein Pee am Ort.")
        XCTAssertEqual(pee.authorControlState, .published)
    }

    func testRestoreDoesNotRevalidateOriginalFixAgainstCurrentTime() throws {
        let publishedAt = Date(timeIntervalSinceNow: -86_400)
        let location = try GeoLocation(
            latitude: 52.52,
            longitude: 13.405,
            capturedAt: publishedAt.addingTimeInterval(-5),
            horizontalAccuracyMeters: 8
        )
        let metadata = PeeMetadata(
            authorID: AuthorID(),
            origin: location,
            publishedAt: publishedAt,
            title: nil
        )
        let content = try PeeContent(text: "Persistierter Text")

        let restored = try Pee.restore(
            metadata: metadata,
            content: content,
            authorControlState: .published
        )

        XCTAssertEqual(restored.metadata, metadata)
        XCTAssertEqual(restored.content, content)
    }

    func testContentRejectsEmptyText() {
        XCTAssertThrowsError(try PeeContent(text: " \n\t ")) {
            XCTAssertEqual($0 as? PeeDomainError, .emptyText)
        }
    }

    func testLocationRejectsCoordinatesOutsideGeographicRanges() {
        XCTAssertThrowsError(try makeLocation(latitude: 90.1)) {
            XCTAssertEqual($0 as? PeeDomainError, .invalidLatitude)
        }
        XCTAssertThrowsError(try makeLocation(longitude: 180.1)) {
            XCTAssertEqual($0 as? PeeDomainError, .invalidLongitude)
        }
    }

    func testLocationRejectsInvalidAccuracy() {
        XCTAssertThrowsError(try makeLocation(accuracy: -1)) {
            XCTAssertEqual($0 as? PeeDomainError, .invalidLocationAccuracy)
        }
        XCTAssertThrowsError(try makeLocation(accuracy: .infinity)) {
            XCTAssertEqual($0 as? PeeDomainError, .invalidLocationAccuracy)
        }
    }

    func testPublicationRejectsLocationCapturedAfterPublication() throws {
        let location = try makeLocation(capturedAt: publishedAt.addingTimeInterval(1))
        let metadata = PeeMetadata(
            authorID: AuthorID(),
            origin: location,
            publishedAt: publishedAt,
            title: nil
        )
        let content = try PeeContent(text: "Text")

        XCTAssertThrowsError(try Pee.publish(metadata: metadata, content: content)) {
            XCTAssertEqual($0 as? PeeDomainError, .locationCapturedAfterPublication)
        }
    }

    func testPublicationAcceptsMaximumFixAgeAndAccuracy() throws {
        let pee = try makePee(
            capturedAt: publishedAt.addingTimeInterval(-PeeLocationPolicy.prototype.maximumFixAge),
            accuracy: PeeLocationPolicy.prototype.maximumHorizontalAccuracyMeters
        ).0

        XCTAssertEqual(pee.authorControlState, .published)
    }

    func testPublicationRejectsFixOlderThanMaximumAge() throws {
        let metadata = try makeMetadata(
            capturedAt: publishedAt.addingTimeInterval(-PeeLocationPolicy.prototype.maximumFixAge - 0.001)
        )
        let content = try PeeContent(text: "Text")

        XCTAssertThrowsError(try Pee.publish(metadata: metadata, content: content)) {
            XCTAssertEqual($0 as? PeeDomainError, .locationFixTooOld)
        }
    }

    func testPublicationRejectsAccuracyBeyondMaximum() throws {
        let metadata = try makeMetadata(
            accuracy: PeeLocationPolicy.prototype.maximumHorizontalAccuracyMeters + 0.001
        )
        let content = try PeeContent(text: "Text")

        XCTAssertThrowsError(try Pee.publish(metadata: metadata, content: content)) {
            XCTAssertEqual($0 as? PeeDomainError, .locationAccuracyExceedsLimit)
        }
    }

    func testPreferredAccuracyIsNotAnAcceptanceLimit() throws {
        let accuracy = PeeLocationPolicy.prototype.preferredHorizontalAccuracyMeters + 1
        let pee = try makePee(accuracy: accuracy).0

        XCTAssertEqual(pee.metadata.origin.horizontalAccuracyMeters, accuracy)
    }

    func testPrototypePolicySeparatesFixQualityFromAcquisitionWait() {
        let policy = PeeLocationPolicy.prototype

        XCTAssertEqual(policy.preferredHorizontalAccuracyMeters, 5)
        XCTAssertEqual(policy.maximumHorizontalAccuracyMeters, 25)
        XCTAssertEqual(policy.maximumFixAge, 10)
        XCTAssertEqual(policy.maximumAcquisitionWait, 20)
    }

    func testOnlyAuthorCanRevokeAndContentRemainsUnchanged() throws {
        let (pee, authorID) = try makePee(title: "Titel", text: "Unveränderter Text")
        let revokedAt = publishedAt.addingTimeInterval(10)

        XCTAssertThrowsError(try pee.revoked(by: AuthorID(), at: revokedAt)) {
            XCTAssertEqual($0 as? PeeDomainError, .unauthorizedRevocation)
        }

        let revoked = try pee.revoked(by: authorID, at: revokedAt)

        XCTAssertEqual(revoked.metadata, pee.metadata)
        XCTAssertEqual(revoked.content, pee.content)
        XCTAssertEqual(revoked.authorControlState, .revoked(at: revokedAt))
    }

    func testRevocationIsTerminalAndCannotPrecedePublication() throws {
        let (pee, authorID) = try makePee()

        XCTAssertThrowsError(try pee.revoked(by: authorID, at: publishedAt.addingTimeInterval(-1))) {
            XCTAssertEqual($0 as? PeeDomainError, .revocationBeforePublication)
        }

        let revoked = try pee.revoked(by: authorID, at: publishedAt)
        XCTAssertThrowsError(try revoked.revoked(by: authorID, at: publishedAt.addingTimeInterval(1))) {
            XCTAssertEqual($0 as? PeeDomainError, .alreadyRevoked)
        }
    }

    func testNewPublicationReceivesANewIdentity() throws {
        let first = try makePee().0
        let second = try makePee().0

        XCTAssertNotEqual(first.id, second.id)
    }

    func testLocalReplicaRequiresStorageAfterPublicationAndAnExplicitSource() throws {
        let pee = try makePee().0

        XCTAssertThrowsError(
            try LocalPeeReplica(
                pee: pee,
                source: .intentionalRetrieval,
                storedAt: publishedAt.addingTimeInterval(-1)
            )
        ) {
            XCTAssertEqual($0 as? PeeDomainError, .replicaStoredBeforePublication)
        }

        let authorCopy = try LocalPeeReplica(
            pee: pee,
            source: .authorOriginal,
            storedAt: publishedAt
        )
        let retrievedCopy = try LocalPeeReplica(
            pee: pee,
            source: .intentionalRetrieval,
            storedAt: publishedAt.addingTimeInterval(1)
        )

        XCTAssertEqual(authorCopy.peeID, pee.id)
        XCTAssertEqual(retrievedCopy.source, .intentionalRetrieval)
    }

    private func makePee(
        title: String? = nil,
        text: String = "Text am Ort.",
        capturedAt: Date? = nil,
        accuracy: Double = 8
    ) throws -> (Pee, AuthorID) {
        let authorID = AuthorID()
        let metadata = try makeMetadata(
            authorID: authorID,
            title: title,
            capturedAt: capturedAt,
            accuracy: accuracy
        )
        let content = try PeeContent(text: text)
        return (try Pee.publish(metadata: metadata, content: content), authorID)
    }

    private func makeMetadata(
        authorID: AuthorID = AuthorID(),
        title: String? = nil,
        capturedAt: Date? = nil,
        accuracy: Double = 8
    ) throws -> PeeMetadata {
        PeeMetadata(
            authorID: authorID,
            origin: try makeLocation(capturedAt: capturedAt, accuracy: accuracy),
            publishedAt: publishedAt,
            title: title
        )
    }

    private func makeLocation(
        latitude: Double = 52.52,
        longitude: Double = 13.405,
        capturedAt: Date? = nil,
        accuracy: Double = 8
    ) throws -> GeoLocation {
        try GeoLocation(
            latitude: latitude,
            longitude: longitude,
            capturedAt: capturedAt ?? publishedAt,
            horizontalAccuracyMeters: accuracy
        )
    }
}
