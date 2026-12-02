import Testing
import Foundation

@testable import Palette_Studio

/// Visiting a published event link must never mutate data — these only check what gets parsed.
struct AppStoreEventLinkTests {

    @Test func currentAndLegacySlugParse() {
        #expect(AppStoreEventLink.parse(URL(string: "https://www.256arts.com/palettestudio/appstoreevent")!) != nil)
        #expect(AppStoreEventLink.parse(URL(string: "https://www.256arts.com/palette3d/appstoreevent")!) != nil)
    }

    @Test func wrongHostOrPathIsNil() {
        #expect(AppStoreEventLink.parse(URL(string: "https://evil.example.com/palettestudio/appstoreevent")!) == nil)
        #expect(AppStoreEventLink.parse(URL(string: "https://www.256arts.com/palettestudio/appstoreevent/extra")!) == nil)
        #expect(AppStoreEventLink.parse(URL(string: "https://www.256arts.com/somethingelse")!) == nil)
    }

    @Test func titleIsDecodedAndDestinationMapsToAnAllowlistedScreen() {
        let url = URL(string: "https://www.256arts.com/palettestudio/appstoreevent?title=Hello%20There&destination=pairs")!
        let link = AppStoreEventLink.parse(url)
        #expect(link?.title == "Hello There")
        #expect(link?.destination == .pairs)
    }

    @Test func bareOrUnknownDestinationIsNilButTitleStillParses() {
        let bare = URL(string: "https://www.256arts.com/palettestudio/appstoreevent")!
        #expect(AppStoreEventLink.parse(bare)?.destination == nil)

        let unknown = URL(string: "https://www.256arts.com/palettestudio/appstoreevent?destination=secretLab")!
        #expect(AppStoreEventLink.parse(unknown)?.destination == nil)

        let withTitle = URL(string: "https://www.256arts.com/palettestudio/appstoreevent?destination=secretLab&title=Hi")!
        #expect(AppStoreEventLink.parse(withTitle)?.title == "Hi")
    }

    @Test func duplicateParamsTakeTheFirstOccurrence() {
        let url = URL(string: "https://www.256arts.com/palettestudio/appstoreevent?destination=pairs&destination=color&title=First&title=Second")!
        let link = AppStoreEventLink.parse(url)
        #expect(link?.destination == .pairs)
        #expect(link?.title == "First")
    }
}
