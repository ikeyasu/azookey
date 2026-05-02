import CustardKit
import Foundation
import SwiftUI

// Unified variation model that can represent both Flick (4-way) and Qwerty (linear) variants.
public struct UnifiedVariation: Sendable, Equatable {
    public let label: KeyLabelType
    public let pressActions: [ActionType]
    public let longPressActions: LongpressActionType

    public init(label: KeyLabelType, pressActions: [ActionType], longPressActions: LongpressActionType = .none) {
        self.label = label
        self.pressActions = pressActions
        self.longPressActions = longPressActions
    }
}

public enum UnifiedVariationSpace: Sendable, Equatable {

    case none
    // Four directional variations (Flick)
    case fourWay([FlickDirection: UnifiedVariation])
    // Linear variations (Qwerty) with presentation direction
    case linear([QwertyVariationsModel.VariationElement], direction: VariationsViewDirection)
}

extension KeyLabelType {
    private var mainTextForDirectionalLabel: String? {
        switch self {
        case let .text(text):
            text
        case let .symbols(symbols):
            symbols.first
        case let .mainAndDirections(main, _):
            main
        case let .selectable(primary, secondary):
            primary + secondary
        case .image, .customImage, .changeKeyboard:
            nil
        }
    }

    private var subTextForDirectionalLabel: String? {
        switch self {
        case let .text(text):
            text
        case let .symbols(symbols):
            symbols.joined()
        case let .mainAndDirections(main, _):
            main
        case let .selectable(primary, secondary):
            primary + secondary
        case .image, .customImage, .changeKeyboard:
            nil
        }
    }

    func applyingFlickDirectionLabels(_ flickMap: [FlickDirection: UnifiedVariation]) -> KeyLabelType {
        guard !flickMap.isEmpty else {
            return self
        }
        if case .mainAndDirections = self {
            return self
        }
        guard let mainText = self.mainTextForDirectionalLabel, !mainText.isEmpty else {
            return self
        }

        var directions = CustardKeyDirectionalLabel()
        directions.left = flickMap[.left]?.label.subTextForDirectionalLabel
        directions.top = flickMap[.top]?.label.subTextForDirectionalLabel
        directions.right = flickMap[.right]?.label.subTextForDirectionalLabel
        directions.bottom = flickMap[.bottom]?.label.subTextForDirectionalLabel

        let labels = [directions.left, directions.top, directions.right, directions.bottom]
        guard labels.contains(where: { label in
            guard let label else { return false }
            return !label.isEmpty
        }) else {
            return self
        }
        return .mainAndDirections(mainText, directions)
    }
}
