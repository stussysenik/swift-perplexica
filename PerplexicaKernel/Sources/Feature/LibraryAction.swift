import Domain

public enum LibraryAction: Sendable {
    case task                       // screen appeared — load
    case loaded([Chat])
    case loadFailed(String)
    case filterChanged(LibraryState.Filter)
    case toggleBookmark(Chat.ID)
}
