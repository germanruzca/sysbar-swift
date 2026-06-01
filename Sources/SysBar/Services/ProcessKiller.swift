import Foundation

struct ProcessKiller {
    static func kill(pid: Int) {
        Foundation.kill(Int32(pid), SIGTERM)

        DispatchQueue.global().asyncAfter(deadline: .now() + 2.0) {
            let stillAlive = Foundation.kill(Int32(pid), 0) == 0
            if stillAlive {
                Foundation.kill(Int32(pid), SIGKILL)
            }
        }
    }
}
