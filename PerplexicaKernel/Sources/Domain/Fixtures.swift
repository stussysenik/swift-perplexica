import Foundation

/// Deterministic sample data for SwiftUI previews, the mock networking client, and
/// the offline demo experience. Kept in `Domain` (not behind `#if DEBUG`) so the
/// shipping demo mode and previews share one canonical dataset.
public enum Fixtures {
    /// A fixed reference instant so previews and tests are deterministic.
    public static let referenceDate = Date(timeIntervalSince1970: 1_750_000_000)

    public static let sources: [Source] = [
        Source(
            id: "src_1",
            ordinal: 1,
            title: "Apple Foundation Models — Apple Developer Documentation",
            url: URL(string: "https://developer.apple.com/documentation/foundationmodels")!,
            snippet: "Run a large language model on device with the Foundation Models framework.",
            faviconURL: URL(string: "https://developer.apple.com/favicon.ico"),
            publishedAt: referenceDate.addingTimeInterval(-86_400 * 30)
        ),
        Source(
            id: "src_2",
            ordinal: 2,
            title: "Meet the SwiftUI rendering pipeline — WWDC",
            url: URL(string: "https://developer.apple.com/videos/play/wwdc")!,
            snippet: "How SwiftUI batches updates and offloads transforms to the render server.",
            faviconURL: URL(string: "https://developer.apple.com/favicon.ico"),
            publishedAt: referenceDate.addingTimeInterval(-86_400 * 120)
        ),
        Source(
            id: "src_3",
            ordinal: 3,
            title: "Perplexica — open-source AI search",
            url: URL(string: "https://github.com/ItzCrazyKns/Perplexica")!,
            snippet: "An open-source alternative to Perplexity AI with source-traceable answers.",
            faviconURL: URL(string: "https://github.com/favicon.ico"),
            publishedAt: referenceDate.addingTimeInterval(-86_400 * 7)
        ),
    ]

    public static let answerBlocks: [Block] = [
        Block(id: "blk_1", kind: .heading, text: "On-device answers"),
        Block(
            id: "blk_2",
            kind: .paragraph,
            text: "Apple's Foundation Models framework runs a capable language model entirely on device, so lightweight tasks like titles and query refinement need no network round-trip.",
            citations: [1]
        ),
        Block(
            id: "blk_3",
            kind: .paragraph,
            text: "SwiftUI offloads opacity and transform animations to the render server, keeping them off the main thread and GPU-bound for smooth 60–120fps motion.",
            citations: [2]
        ),
    ]

    public static func assistantMessage(streaming: Bool = false) -> Message {
        Message(
            id: "msg_a1",
            role: .assistant,
            createdAt: referenceDate,
            text: "",
            blocks: answerBlocks,
            sources: sources,
            status: streaming ? .streaming : .complete
        )
    }

    public static let userMessage = Message(
        id: "msg_u1",
        role: .user,
        createdAt: referenceDate.addingTimeInterval(-2),
        text: "How does on-device AI work on Apple platforms?"
    )

    public static let chat = Chat(
        id: "chat_1",
        title: "On-device AI on Apple platforms",
        createdAt: referenceDate.addingTimeInterval(-3),
        updatedAt: referenceDate,
        mode: ModeConfig(focus: .academic, optimization: .quality),
        messages: [userMessage, assistantMessage()]
    )

    public static let library: [Chat] = [
        chat,
        Chat(
            id: "chat_2",
            title: "Best espresso ratio for a light roast",
            createdAt: referenceDate.addingTimeInterval(-86_400),
            updatedAt: referenceDate.addingTimeInterval(-86_400),
            mode: ModeConfig(focus: .reddit, optimization: .balanced),
            messages: [
                Message(id: "msg_u2", role: .user, createdAt: referenceDate.addingTimeInterval(-86_400),
                        text: "Best espresso ratio for a light roast?")
            ],
            isBookmarked: true
        ),
        Chat(
            id: "chat_3",
            title: "Spring vs. timing curves in UI motion",
            createdAt: referenceDate.addingTimeInterval(-86_400 * 2),
            updatedAt: referenceDate.addingTimeInterval(-86_400 * 2),
            mode: ModeConfig(focus: .all, optimization: .speed),
            messages: [
                Message(id: "msg_u3", role: .user, createdAt: referenceDate.addingTimeInterval(-86_400 * 2),
                        text: "When should I use a spring instead of an easing curve?")
            ]
        ),
    ]
}
