import Foundation
import Testing
@testable import Domain

@Suite("Domain value types")
struct DomainTests {
    @Test("Typed identifiers round-trip through JSON as bare strings")
    func identifierCodableIsBareString() throws {
        let id: Chat.ID = "chat_42"
        let data = try JSONEncoder().encode(id)
        #expect(String(decoding: data, as: UTF8.self) == "\"chat_42\"")

        let decoded = try JSONDecoder().decode(Chat.ID.self, from: data)
        #expect(decoded == id)
    }

    @Test("Source.host extracts the URL host")
    func sourceHost() {
        let source = Fixtures.sources[0]
        #expect(source.host == "developer.apple.com")
    }

    @Test("Chat.lastQuery returns the most recent user turn")
    func lastQuery() {
        #expect(Fixtures.chat.lastQuery == "How does on-device AI work on Apple platforms?")
    }

    @Test("Message.isStreaming tracks pending and streaming status")
    func messageStreamingFlag() {
        #expect(Fixtures.assistantMessage(streaming: true).isStreaming)
        #expect(!Fixtures.assistantMessage(streaming: false).isStreaming)
    }

    @Test("ModeConfig default is all + balanced")
    func modeConfigDefault() {
        #expect(ModeConfig.default.focus == .all)
        #expect(ModeConfig.default.optimization == .balanced)
    }

    @Test("Domain values are Codable end to end")
    func chatCodableRoundTrips() throws {
        let data = try JSONEncoder().encode(Fixtures.chat)
        let decoded = try JSONDecoder().decode(Chat.self, from: data)
        #expect(decoded == Fixtures.chat)
    }
}
