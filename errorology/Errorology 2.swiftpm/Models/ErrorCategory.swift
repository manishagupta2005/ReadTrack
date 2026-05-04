import Foundation

enum ErrorCategory: String, CaseIterable, Identifiable {
    case compileTime = "Compile Time Error"
    case runTime = "Run Time Error"
    case logicalSystem = "System Error"
    
    var id: String { self.rawValue }
    
    var iconName: String {
        switch self {
        case .compileTime: return "hammer.fill"
        case .runTime: return "bolt.fill"
        case .logicalSystem: return "exclamationmark.triangle.fill"
        }
    }
    
    var description: String {
        switch self {
        case .compileTime: return "Caught before execution."
        case .runTime: return "Occurs during execution."
        case .logicalSystem: return "Crashes the system."
        }
    }
}
