import Foundation

class TextBuffer {
    private var buffer: String = ""
    private let maxLength: Int
    private let queue = DispatchQueue(label: "com.axo.textbuffer", qos: .userInteractive)

    var content: String {
        queue.sync { buffer }
    }

    var isEmpty: Bool {
        queue.sync { buffer.isEmpty }
    }

    var length: Int {
        queue.sync { buffer.count }
    }

    init(maxLength: Int = 500) {
        self.maxLength = maxLength
    }

    func append(_ text: String) {
        queue.sync {
            buffer.append(text)

            if buffer.count > maxLength {
                let overflow = buffer.count - maxLength
                buffer.removeFirst(overflow)
            }
        }
    }

    func removeLastCharacter() {
        queue.sync {
            if !buffer.isEmpty {
                buffer.removeLast()
            }
        }
    }

    func clear() {
        queue.sync {
            buffer = ""
        }
    }

    func getLastNCharacters(_ n: Int) -> String {
        queue.sync {
            if buffer.count <= n {
                return buffer
            }
            return String(buffer.suffix(n))
        }
    }

    func getLastSentence() -> String? {
        queue.sync {
            let trimmed = buffer.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty else { return nil }

            let sentenceEnders: CharacterSet = CharacterSet(charactersIn: ".!?")
            if let lastEnderRange = trimmed.rangeOfCharacter(from: sentenceEnders, options: .backwards) {
                let beforeLastEnder = trimmed[..<lastEnderRange.lowerBound]
                if let previousEnderRange = beforeLastEnder.rangeOfCharacter(from: sentenceEnders, options: .backwards) {
                    let startIndex = trimmed.index(after: previousEnderRange.lowerBound)
                    return String(trimmed[startIndex...]).trimmingCharacters(in: .whitespaces)
                } else {
                    return trimmed
                }
            }

            return trimmed
        }
    }
}
