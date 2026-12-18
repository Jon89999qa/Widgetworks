import SwiftUI

struct ContentView: View {
    @State private var elements = CanvasElement.starter()
    @State private var selectedID: UUID?
    @State private var selectedTool: CanvasElementKind = .rectangle
    @State private var showingLayers = true

    private let panel = Color(red: 0.145, green: 0.15, blue: 0.17)
    private let accent = Color(red: 0.43, green: 0.40, blue: 0.98)

    var body: some View {
        VStack(spacing: 0) {
            topBar
            Divider().overlay(.white.opacity(0.08))
            HStack(spacing: 0) {
                toolBar
                Divider().overlay(.white.opacity(0.08))
                canvasArea
                Divider().overlay(.white.opacity(0.08))
                inspector
            }
        }
        .background(Color(red: 0.105, green: 0.11, blue: 0.125))
        .foregroundStyle(.white)
    }

    private var topBar: some View {
        HStack(spacing: 14) {
            Image(systemName: "square.stack.3d.up.fill")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(accent)
            Text("Widgetworks").font(.system(size: 17, weight: .semibold))
            Text("Untitled Widget")
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.55))
                .padding(.leading, 12)
            Spacer()
            Button {} label: {
                Label("Preview", systemImage: "play.fill")
                    .font(.system(size: 13, weight: .medium))
                    .padding(.horizontal, 13).padding(.vertical, 8)
                    .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
            }
            Button {} label: {
                Label("Export", systemImage: "square.and.arrow.up")
                    .font(.system(size: 13, weight: .semibold))
                    .padding(.horizontal, 13).padding(.vertical, 8)
                    .background(accent, in: RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding(.horizontal, 18).padding(.vertical, 12)
        .background(panel)
    }

    private var toolBar: some View {
        VStack(spacing: 10) {
            ForEach(CanvasElementKind.allCases) { kind in
                Button {
                    selectedTool = kind
                    let item = CanvasElement(
                        kind: kind,
                        x: 70 + Double(elements.count % 4) * 18,
                        y: 70 + Double(elements.count % 4) * 18,
                        width: kind == .text ? 180 : 120,
                        height: kind == .text ? 42 : 90,
                        fillHex: kind == .text ? "#F4F4F7" : "#7777FF",
                        text: "New Text"
                    )
                    elements.append(item)
                    selectedID = item.id
                } label: {
                    Image(systemName: kind.symbol)
                        .font(.system(size: 17))
                        .foregroundStyle(selectedTool == kind ? accent : .white.opacity(0.78))
                        .frame(width: 42, height: 42)
                        .background(selectedTool == kind ? accent.opacity(0.16) : .clear,
                                    in: RoundedRectangle(cornerRadius: 9))
                }
            }
            Divider().overlay(.white.opacity(0.12)).padding(.vertical, 5)
            Button { showingLayers.toggle() } label: {
                Image(systemName: "square.3.layers.3d")
                    .font(.system(size: 17))
                    .foregroundStyle(showingLayers ? accent : .white.opacity(0.7))
                    .frame(width: 42, height: 42)
            }
            Spacer()
        }
        .padding(.horizontal, 8).padding(.top, 14)
        .frame(width: 58).background(panel)
    }

    private var canvasArea: some View {
        GeometryReader { proxy in
            ZStack {
                Color(red: 0.075, green: 0.08, blue: 0.09)
                Canvas { context, size in
                    var grid = Path()
                    let step: CGFloat = 24
                    stride(from: 0.0, through: size.width, by: step).forEach { x in
                        grid.move(to: CGPoint(x: x, y: 0))
                        grid.addLine(to: CGPoint(x: x, y: size.height))
                    }
                    stride(from: 0.0, through: size.height, by: step).forEach { y in
                        grid.move(to: CGPoint(x: 0, y: y))
                        grid.addLine(to: CGPoint(x: size.width, y: y))
                    }
                    context.stroke(grid, with: .color(.white.opacity(0.045)), lineWidth: 0.5)
                }
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color(red: 0.16, green: 0.17, blue: 0.19))
                        .shadow(color: .black.opacity(0.45), radius: 24, y: 10)
                    ForEach(elements) { element in
                        elementView(element)
                            .position(x: element.x + element.width / 2,
                                      y: element.y + element.height / 2)
                            .onTapGesture { selectedID = element.id }
                    }
                }
                .frame(width: min(proxy.size.width - 64, 430),
                       height: min(proxy.size.height - 64, 300))
                .overlay(alignment: .topLeading) {
                    Text("WIDGET CANVAS")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .tracking(1.3).foregroundStyle(.white.opacity(0.35))
                        .padding(14)
                }
            }
        }
    }

    @ViewBuilder
    private func elementView(_ element: CanvasElement) -> some View {
        let selected = selectedID == element.id
        let color = Color(hex: element.fillHex)
        Group {
            switch element.kind {
            case .rectangle: RoundedRectangle(cornerRadius: 9).fill(color)
            case .ellipse: Ellipse().fill(color)
            case .text:
                Text(element.text).font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(color)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            }
        }
        .frame(width: element.width, height: element.height)
        .overlay {
            if selected {
                RoundedRectangle(cornerRadius: 3)
                    .stroke(accent, style: StrokeStyle(lineWidth: 1.5, dash: [5, 3]))
                    .padding(-4)
            }
        }
    }

    private var inspector: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(showingLayers ? "Layers" : "Inspector")
                    .font(.system(size: 14, weight: .semibold))
                Spacer()
                Button { showingLayers.toggle() } label: {
                    Image(systemName: "slider.horizontal.3").foregroundStyle(.white.opacity(0.6))
                }
            }
            if showingLayers {
                ForEach(elements.reversed()) { element in
                    Button { selectedID = element.id } label: {
                        HStack(spacing: 9) {
                            Image(systemName: element.kind.symbol)
                                .frame(width: 18).foregroundStyle(.white.opacity(0.65))
                            Text(element.kind.title).font(.system(size: 12))
                            Spacer()
                            if selectedID == element.id {
                                Circle().fill(accent).frame(width: 7, height: 7)
                            }
                        }
                        .padding(8)
                        .background(selectedID == element.id ? accent.opacity(0.16) : .clear,
                                    in: RoundedRectangle(cornerRadius: 7))
                    }
                    .buttonStyle(.plain)
                }
            } else if let index = selectedIndex {
                Text(elements[index].kind.title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.6))
                propertyRow("X", value: binding(index, \.x))
                propertyRow("Y", value: binding(index, \.y))
                propertyRow("Width", value: binding(index, \.width))
                propertyRow("Height", value: binding(index, \.height))
                if elements[index].kind == .text {
                    TextField("Text", text: $elements[index].text)
                        .textFieldStyle(.roundedBorder)
                }
                Button(role: .destructive) {
                    elements.remove(at: index)
                    selectedID = nil
                } label: {
                    Label("Delete layer", systemImage: "trash")
                        .font(.system(size: 12, weight: .medium))
                }.padding(.top, 8)
            } else {
                Text("Select an element to edit its properties.")
                    .font(.system(size: 12)).foregroundStyle(.white.opacity(0.5))
            }
            Spacer()
        }
        .padding(14).frame(width: 220).background(panel)
    }

    private var selectedIndex: Int? {
        guard let selectedID else { return nil }
        return elements.firstIndex(where: { $0.id == selectedID })
    }

    private func binding(_ index: Int, _ keyPath: WritableKeyPath<CanvasElement, Double>) -> Binding<Int> {
        Binding(
            get: { Int(elements[index][keyPath: keyPath]) },
            set: { elements[index][keyPath: keyPath] = Double(max(1, $0)) }
        )
    }

    private func propertyRow(_ title: String, value: Binding<Int>) -> some View {
        HStack {
            Text(title).font(.system(size: 11)).foregroundStyle(.white.opacity(0.6))
            Spacer()
            TextField("", value: value, format: .number)
                .keyboardType(.numberPad).multilineTextAlignment(.trailing)
                .font(.system(size: 12, design: .monospaced))
                .frame(width: 70).textFieldStyle(.roundedBorder)
        }
    }
}

private extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        let value = UInt64(cleaned, radix: 16) ?? 0x7777FF
        self.init(.sRGB,
                  red: Double((value >> 16) & 0xFF) / 255,
                  green: Double((value >> 8) & 0xFF) / 255,
                  blue: Double(value & 0xFF) / 255,
                  opacity: 1)
    }
}
