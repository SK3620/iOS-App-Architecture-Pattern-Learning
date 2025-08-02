
/**
 単一原則責任（SOLID原則）
 
 → 「型の責務（変更の理由）はふたつ以上存在してはならない」
 */

enum MessageType {
    case text
    case image
    case official
}

/**
 送信するメッセージのバリデーションだけに関心のあるMessageInputValidator クラスにバリデーションロジックのみを定義する
 
 しかし... → MessageInputValidator が「変更される理由」は複数以上ある状態...↓
 ・Message の種別ごとに必要なバリデーションロジックが違う
 　　→ 「TextMessageのバリデーション」と「ImageMessageのバリデーション」の変更理由は異なる
 　　　・それぞれ、今後、新たに別々のバリデーション処理を追加してほしい という要望が来るかもしれない
 */
struct MessageInputValidator {
    let messageType: MessageType
    let image: UIImage?
    let text: String?
    
    private var isTextValid: Bool {
        switch messageType {
        case .text: return text != nil && text!.count <= 300 // 300 字以内
        case .image: return text == nil || text!.count <= 80 // 80 字以内 or nil
        case .official: return false // OfficialMessage はありえない
        }
    }
    private var isImageValid: Bool {
        return image != nil // image の場合だけ考慮する
    }
    var isValid: Bool {
        switch messageType {
        case .text: return isTextValid
        case .image: return isTextValid && isImageValid
        case .official: return false // OfficialMessage はありえない
        }
    }
}

/**
 そのため、こいつらも別々のモジュールとして定義しておくべき！！！
 さらに分割して定義！！！
 
 メリット↓
 　分岐がなくなったので本来の関心だけを小さく切り取れて、見通しが良くなりました。
 　ImageMessage の入力値に関連するプロパティはimage とtext だと一目瞭然になりました。
 　テスト対象は小さければ小さいほどフットワークが軽くなります。小さく型を分けることはテストの書きやすさ、ひいては「早く開発する」ことにつながります。
 */
struct TextMessageInputValidator {
    let text: String?
    var isValid: Bool {
        // TextMessageのみに対するバリデーションに専念できる
        return true // or false
    }
}
struct ImageMessageInputValidator {
    let image: UIImage?
    let text: String?
    var isValid: Bool {
        if image == nil { return false }
        if let text = text, text.count > 80 { return false }
        return true
    }
}
