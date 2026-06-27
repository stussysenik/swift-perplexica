import Domain
import Networking

/// Every way search state can change. Intent from the UI (`queryChanged`,
/// `submit`, `cancel`) and facts from the effect (`event`, `streamFinished`,
/// `streamFailed`) are the same channel, which keeps the reducer the single place
/// state mutates.
public enum SearchAction: Sendable {
    // From the view
    case queryChanged(String)
    case modeChanged(ModeConfig)
    case submit
    case cancel
    case clear

    // From the streaming effect
    case event(SearchEvent)
    case streamFinished
    case streamFailed(String)
}
