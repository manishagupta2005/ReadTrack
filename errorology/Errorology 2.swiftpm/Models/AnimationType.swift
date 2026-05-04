import Foundation

enum AnimationType: String, Equatable {
    case syntaxError
    case typeMismatch
    case declarationError // Legacy? Keep for safety.
    case undeclaredVariable
    case redeclarationVariable
    case invalidFunctionCall
    
    case nullPointer
    case outOfBounds
    case divisionByZero
    case fileNotFound
    case apiFailure
    
    case infiniteLoop
    case stackOverflow
    case memoryLeak
    case threadDeadlock
    case bufferOverflow
    
    case none
}

extension AnimationType {
    var iconName: String {
        switch self {
        case .syntaxError: return "text.badge.xmark"
        case .typeMismatch: return "arrow.up.right.circle"
        case .nullPointer: return "exclamationmark.triangle.fill"
        case .outOfBounds: return "rectangle.stack.badge.minus"
        case .infiniteLoop: return "infinity.circle.fill"
        case .stackOverflow: return "tray.full.fill"
        case .undeclaredVariable: return "questionmark.app.fill"
        case .redeclarationVariable: return "rectangle.on.rectangle.fill"
        case .invalidFunctionCall: return "bolt.horizontal.circle.fill"
        case .divisionByZero: return "divide.circle.fill"
        case .memoryLeak: return "memorychip.fill"
        case .threadDeadlock: return "lock.rotation"
        default: return "exclamationmark.circle.fill"
        }
    }
}
