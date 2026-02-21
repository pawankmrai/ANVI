import Foundation

protocol AvatarServiceProtocol: AnyObject {
    var currentExpression: AvatarExpression { get }
    var currentDialog: String { get }
    var isLipSyncing: Bool { get }

    func setExpression(_ expression: AvatarExpression)
    func beginLipSync(wordBoundaryStream: AsyncStream<WordBoundaryEvent>)
    func endLipSync()
    func handleEvent(_ event: DialogEvent) -> String
    func triggerReward()
    func triggerEncouragement()
}
