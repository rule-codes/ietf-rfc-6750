extension IETF.RFC.`6750`.Bearer {

    @frozen public enum Error: Swift::Error, Equatable {
        case invalidRequest(String)
        case invalidToken(String)
        case insufficientScope(String)
    }
}

extension IETF.RFC.`6750`.Bearer.Error {
    public var errorCode: IETF.RFC.`6750`.Bearer.ErrorCode {
        switch self {
        case .invalidRequest:
            return .invalidRequest

        case .invalidToken:
            return .invalidToken

        case .insufficientScope:
            return .insufficientScope
        }
    }
}

extension IETF.RFC.`6750`.Bearer.Error: CustomStringConvertible {
    public var description: String {
        let label: String
        let message: String
        switch self {
        case .invalidRequest(let text):
            label = "Invalid request: "
            message = text

        case .invalidToken(let text):
            label = "Invalid token: "
            message = text

        case .insufficientScope(let text):
            label = "Insufficient scope: "
            message = text
        }
        var result = ""
        result.reserveCapacity(label.utf8.count + message.utf8.count)
        result += label
        result += message
        return result
    }
}

extension IETF.RFC.`6750`.Bearer.Error: Swift.Hashable {}
