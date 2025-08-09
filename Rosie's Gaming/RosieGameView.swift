import Foundation
import SwiftUI

struct RosieEntryScreen: View {
    @StateObject private var loader: RosieWebLoader

    init(loader: RosieWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            RosieWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                RosieProgressIndicator(value: percent)
            case .failure(let err):
                RosieErrorIndicator(err: err)  // err теперь String
            case .noConnection:
                RosieOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct RosieProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            RosieLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct RosieErrorIndicator: View {
    let err: String  // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct RosieOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
