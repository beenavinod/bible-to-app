import SwiftUI

struct BibleReaderView: View {
    let onDismiss: () -> Void

    @StateObject private var model: BibleReaderViewModel

    @State private var showBookPicker = false
    @State private var showReaderOptions = false
    @State private var expandedBookNames: Set<String> = []

    init(
        onDismiss: @escaping () -> Void,
        persistence: AppPersistence,
        startBook: String = "Genesis",
        startChapter: Int = 1
    ) {
        self.onDismiss = onDismiss
        _model = StateObject(
            wrappedValue: BibleReaderViewModel(persistence: persistence, book: startBook, chapter: startChapter)
        )
    }

    private var palette: BibleReaderPalette {
        model.readerTheme.palette
    }

    private var chapterContentId: String {
        "\(model.book)|\(model.chapter)"
    }

    private var bodyPointSize: CGFloat {
        CGFloat(19 * model.fontScale)
    }

    private var verseNumSize: CGFloat {
        CGFloat(max(11, 12 * model.fontScale))
    }

    var body: some View {
        ZStack(alignment: .top) {
            palette.canvas
                .ignoresSafeArea()

            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Color.clear
                            .frame(height: 1)
                            .id("bibleScrollTop")

                        if let err = model.loadError {
                            Text(err)
                                .font(.subheadline)
                                .foregroundStyle(palette.body.opacity(0.85))
                                .padding(.horizontal, 14)
                                .padding(.top, 100)
                        } else {
                            VStack(alignment: .leading, spacing: 6) {
                                ForEach(model.verses, id: \.n) { verse in
                                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                                        Text("\(verse.n)")
                                            .font(.system(size: verseNumSize, weight: .medium, design: .rounded))
                                            .foregroundStyle(AppDesignTokens.accentDeep)
                                            .frame(width: 26, alignment: .trailing)

                                        Text(verse.t)
                                            .font(.system(size: bodyPointSize, weight: .regular, design: .serif))
                                            .foregroundStyle(palette.body)
                                            .lineSpacing(CGFloat(model.lineSpacingExtra))
                                            .multilineTextAlignment(.leading)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                    .padding(.horizontal, 12)
                                    .id("verse-\(verse.n)")
                                }
                            }
                            .padding(.top, 88)
                            .padding(.bottom, 120)
                            .id(chapterContentId)
                        }

                        if !model.copyright.isEmpty, model.loadError == nil {
                            Text(model.copyright)
                                .font(.caption2)
                                .foregroundStyle(palette.verseNumber)
                                .padding(.horizontal, 14)
                                .padding(.bottom, 32)
                        }
                    }
                }
                .id("bibleReaderScroll-\(model.readerContentRevision)")
                .scrollContentBackground(.hidden)
                .background(palette.canvas)
                .transaction { $0.animation = nil }
                .onChange(of: model.readerContentRevision) { _, _ in
                    DispatchQueue.main.async {
                        proxy.scrollTo("bibleScrollTop", anchor: .top)
                        DispatchQueue.main.async {
                            proxy.scrollTo("bibleScrollTop", anchor: .top)
                        }
                    }
                }
            }

            VStack {
                topChrome
                Spacer()
                bottomChapterPill
            }
        }
        .animation(nil, value: model.fontScale)
        .animation(nil, value: model.lineSpacingExtra)
        .task {
            await model.loadIndexAndChapter()
        }
        .onDisappear {
            model.flushReaderAppearancePersistence()
        }
        .sheet(isPresented: $showBookPicker) {
            BibleBookChapterPickerSheet(
                books: model.booksTOC,
                selectedBook: model.book,
                selectedChapter: model.chapter,
                expandedBookNames: $expandedBookNames,
                onSelect: { book, chapter in
                    model.selectChapter(book: book, chapter: chapter)
                    showBookPicker = false
                },
                onClose: { showBookPicker = false }
            )
            .presentationDragIndicator(.visible)
            .onAppear {
                expandedBookNames = [model.book]
            }
        }
        .sheet(isPresented: $showReaderOptions) {
            BibleReaderOptionsSheet(model: model)
                .presentationDetents([.height(340)])
                .presentationDragIndicator(.visible)
                .presentationBackground(AppDesignTokens.cardBg)
                .presentationBackgroundInteraction(.disabled)
        }
    }

    private var topChrome: some View {
        HStack {
            Button(action: onDismiss) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(palette.chromeGlyph)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(palette.chromeFill))
                    .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 3)
                    .buttonLabelHitCircle()
            }
            .buttonStyle(.plain)

            Spacer()

            VStack(spacing: 2) {
                Text(model.book)
                    .font(AppDesignTokens.display(size: 21))
                    .foregroundStyle(palette.body)
                Text("Chapter \(model.chapter)")
                    .font(.caption)
                    .foregroundStyle(palette.verseNumber)
            }

            Spacer()

            Button {
                showReaderOptions = true
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(palette.chromeGlyph)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(palette.chromeFill))
                    .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 3)
                    .buttonLabelHitCircle()
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }

    private var bottomChapterPill: some View {
        HStack {
            Button {
                showBookPicker = true
            } label: {
                Text("\(model.book) \(model.chapter)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.body)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(
                        Capsule(style: .continuous)
                            .fill(palette.chromeFill)
                            .shadow(color: Color.black.opacity(0.07), radius: 10, x: 0, y: 4)
                    )
                    .overlay(
                        Capsule(style: .continuous)
                            .stroke(palette.bottomPillStroke, lineWidth: 1)
                    )
                    .buttonLabelHitCapsule()
            }
            .buttonStyle(.plain)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 28)
    }
}

// MARK: - Book / chapter sheet

private struct BibleBookChapterPickerSheet: View {
    let books: [BibleBookTOC]
    let selectedBook: String
    let selectedChapter: Int
    @Binding var expandedBookNames: Set<String>
    let onSelect: (String, Int) -> Void
    let onClose: () -> Void

    private let grid = Array(repeating: GridItem(.flexible(), spacing: 10), count: 6)

    var body: some View {
        NavigationStack {
            ZStack {
                AppDesignTokens.bgCenter
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(books) { book in
                            bookRow(book)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 28)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppDesignTokens.cardBg, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(AppDesignTokens.ink)
                            .frame(width: 36, height: 36)
                            .background(Circle().fill(AppDesignTokens.cardBg))
                            .overlay(Circle().stroke(AppDesignTokens.hairline, lineWidth: 1))
                            .buttonLabelHitCircle()
                    }
                }
                ToolbarItem(placement: .principal) {
                    Text("Books")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(AppDesignTokens.ink)
                }
            }
        }
    }

    private func bookRow(_ book: BibleBookTOC) -> some View {
        let expanded = expandedBookNames.contains(book.name)
        return VStack(alignment: .leading, spacing: 0) {
            Button {
                if expanded {
                    expandedBookNames.remove(book.name)
                } else {
                    expandedBookNames.insert(book.name)
                }
            } label: {
                HStack {
                    Text(book.name)
                        .font(.body.weight(.medium))
                        .foregroundStyle(AppDesignTokens.ink)
                    Spacer()
                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(expanded ? .white : AppDesignTokens.sub)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(expanded ? AppDesignTokens.accent : AppDesignTokens.cardBg))
                        .overlay(Circle().stroke(AppDesignTokens.hairline, lineWidth: expanded ? 0 : 1))
                }
                .padding(.vertical, 14)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if expanded {
                LazyVGrid(columns: grid, spacing: 10) {
                    ForEach(1 ... book.chapterCount, id: \.self) { ch in
                        let isOn = selectedBook == book.name && selectedChapter == ch
                        Button {
                            onSelect(book.name, ch)
                        } label: {
                            Text("\(ch)")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppDesignTokens.ink)
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                                .background(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(AppDesignTokens.cardBg.opacity(0.95))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(isOn ? AppDesignTokens.accent : AppDesignTokens.hairline, lineWidth: isOn ? 2 : 1)
                                )
                                .buttonLabelHitRoundRect(cornerRadius: 10)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.bottom, 16)
            }

            Divider()
                .background(AppDesignTokens.hairline)
        }
    }
}

// MARK: - Reading options sheet

private struct BibleReaderOptionsSheet: View {
    @ObservedObject var model: BibleReaderViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            AppDesignTokens.cardBg
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 20) {
                HStack(alignment: .center) {
                    Text("Reading")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(AppDesignTokens.ink)
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Text("Done")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(AppDesignTokens.accent)
                            .padding(.vertical, 8)
                            .padding(.horizontal, 6)
                            .buttonLabelHitRect()
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 4)

                fontSizeRow
                lineSpacingRow
                themeRow
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .compositingGroup()
        .onDisappear {
            model.flushReaderAppearancePersistence()
        }
    }

    private var fontSizeRow: some View {
        HStack(spacing: 14) {
            Text("A")
                .font(.caption.weight(.bold))
                .foregroundStyle(AppDesignTokens.accent)
            PlainContinuousSlider(
                value: fontScaleBinding,
                range: 0.85 ... 1.45,
                trackColor: AppDesignTokens.hairline,
                fillColor: AppDesignTokens.accentSoft,
                thumbFill: AppDesignTokens.cardBg,
                thumbStroke: AppDesignTokens.accent.opacity(0.9)
            )
            Text("A")
                .font(.title2.weight(.bold))
                .foregroundStyle(AppDesignTokens.accent)
        }
    }

    private var lineSpacingRow: some View {
        HStack(spacing: 14) {
            lineSpacingIcon(compact: true)
            PlainContinuousSlider(
                value: lineSpacingBinding,
                range: 0 ... 16,
                trackColor: AppDesignTokens.hairline,
                fillColor: AppDesignTokens.accentSoft,
                thumbFill: AppDesignTokens.cardBg,
                thumbStroke: AppDesignTokens.accent.opacity(0.9)
            )
            lineSpacingIcon(compact: false)
        }
    }

    private var fontScaleBinding: Binding<Double> {
        Binding(
            get: { model.fontScale },
            set: { newValue in
                var transaction = Transaction()
                transaction.animation = nil
                withTransaction(transaction) {
                    model.fontScale = newValue
                }
            }
        )
    }

    private var lineSpacingBinding: Binding<Double> {
        Binding(
            get: { model.lineSpacingExtra },
            set: { newValue in
                var transaction = Transaction()
                transaction.animation = nil
                withTransaction(transaction) {
                    model.lineSpacingExtra = newValue
                }
            }
        )
    }

    private func lineSpacingIcon(compact: Bool) -> some View {
        VStack(spacing: compact ? 3 : 6) {
            ForEach(0 ..< 3, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 1)
                    .fill(AppDesignTokens.accent.opacity(0.85))
                    .frame(width: 22, height: 2)
            }
        }
        .frame(width: 28)
    }

    private var themeRow: some View {
        HStack(spacing: 12) {
            ForEach(BibleReaderTheme.allCases, id: \.self) { theme in
                let p = theme.palette
                let on = model.readerTheme == theme
                Button {
                    var transaction = Transaction()
                    transaction.animation = nil
                    withTransaction(transaction) {
                        model.readerTheme = theme
                    }
                } label: {
                    ZStack {
                        Capsule()
                            .fill(p.canvas)
                            .frame(height: 44)
                            .overlay(
                                Capsule()
                                    .stroke(AppDesignTokens.hairline, lineWidth: 1)
                            )
                        if on {
                            Image(systemName: "checkmark")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(theme == .midnight ? Color.white : AppDesignTokens.accent)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .buttonLabelHitCapsule()
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Custom reading controls (avoids system `Slider` styling artifacts)

private struct PlainContinuousSlider: View {
    @Binding var value: Double
    let range: ClosedRange<Double>
    let trackColor: Color
    let fillColor: Color
    let thumbFill: Color
    let thumbStroke: Color

    private let thumbDiameter: CGFloat = 22
    private let trackHeight: CGFloat = 6

    var body: some View {
        GeometryReader { geo in
            let width = max(1, geo.size.width)
            let midY = geo.size.height / 2
            let span = range.upperBound - range.lowerBound
            let t = span > 0 ? (value - range.lowerBound) / span : 0
            let tClamped = min(1, max(0, t))
            let travel = width - thumbDiameter
            let thumbLeading = travel * CGFloat(tClamped)
            let thumbCenterX = thumbLeading + thumbDiameter / 2
            let fillWidth = max(trackHeight / 2, thumbCenterX)

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(trackColor)
                    .frame(height: trackHeight)
                    .position(x: width / 2, y: midY)

                Capsule()
                    .fill(fillColor)
                    .frame(width: fillWidth, height: trackHeight)
                    .position(x: fillWidth / 2, y: midY)

                Circle()
                    .fill(thumbFill)
                    .frame(width: thumbDiameter, height: thumbDiameter)
                    .overlay(Circle().stroke(thumbStroke, lineWidth: 1))
                    .position(x: thumbCenterX, y: midY)
            }
            .frame(width: width, height: geo.size.height)
            .contentShape(Rectangle())
            .highPriorityGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        let x = min(width, max(0, gesture.location.x))
                        var tx = Transaction()
                        tx.animation = nil
                        let ratio = x / width
                        withTransaction(tx) {
                            value = range.lowerBound + Double(ratio) * span
                        }
                    }
            )
        }
        .frame(height: 28)
    }
}

#Preview("Bible reader") {
    BibleReaderView(onDismiss: {}, persistence: PreviewPersistence())
}
