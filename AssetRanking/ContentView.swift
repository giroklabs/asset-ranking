import SwiftUI
import StoreKit

struct ContentView: View {
    /// 9조 9,999억까지
    private static let maxDigits = 13

    /// 입력 칸에 보이는 글자(쉼표 포함)
    @State private var input = ""
    @State private var isNegative = false
    @State private var result: RankingResult?
    @State private var history: [SearchHistory] = []
    @State private var showingSettings = false
    @FocusState private var isEditing: Bool
    @AppStorage("checkCount") private var checkCount = 0
    @AppStorage("reviewAskedVersion") private var reviewAskedVersion = ""
    @Environment(\.requestReview) private var requestReview

    private var amount: Int? {
        guard let value = Int(input.filter { $0 != "," }) else { return nil }
        return isNegative ? -value : value
    }

    /// 숫자만 남겨 자릿수를 자르고 쉼표를 붙인다. 붙여 넣은 글도 같은 길로 정리된다.
    private static func formatted(_ text: String) -> String {
        let numbers = text.filter { ("0"..."9").contains($0) }.prefix(maxDigits)
        return Int(numbers)?.commaText ?? ""
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    header
                    inputSection
                    if history.isEmpty { examples } else { historySection }
                    Text("\(NetWorthDistribution.surveyName)(\(NetWorthDistribution.referenceDate) 기준)로 계산해요. 입력한 금액은 이 기기에만 저장돼요.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(AppTheme.page)
            .navigationTitle("자산랭킹")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingSettings = true } label: { Image(systemName: "gearshape") }
                        .accessibilityLabel("설정")
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("완료") { isEditing = false }
                }
            }
            .navigationDestination(item: $result) { ResultView(result: $0) }
            .sheet(isPresented: $showingSettings) { SettingsView() }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !AdMobBannerView.isHidden && !isEditing {
                AdMobBannerView()
                    .frame(width: 320, height: 50)
                    .frame(maxWidth: .infinity)
                    .background(AppTheme.page)
            }
        }
        .onAppear { history = HistoryStore.load() }
        .onChange(of: result) { _, new in
            if new == nil { askForReviewIfNeeded() }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("우리 집 순자산은\n전국 몇 층일까")
                .font(.title.bold())
            Text("같이 사는 가족의 재산을 모두 더하고 빚을 뺀 금액을 넣어 주세요. 전세금과 보증금도 재산이에요.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    if isNegative { Text("-").font(.title.bold()) }
                    TextField("0", text: $input)
                        .onChange(of: input) { _, new in
                            let clean = Self.formatted(new)
                            if clean != new { input = clean }
                        }
                        .font(.title.bold().monospacedDigit())
                        .keyboardType(.numberPad)
                        .focused($isEditing)
                        .minimumScaleFactor(0.6)
                        .accessibilityLabel("순자산")
                    Text("원").font(.title3).foregroundStyle(.secondary)
                    if !input.isEmpty {
                        Button { input = "" } label: {
                            Image(systemName: "xmark.circle.fill").foregroundStyle(.tertiary)
                        }
                        .frame(width: 32, height: 44)
                        .accessibilityLabel("지우기")
                    }
                }
                .frame(minHeight: 44)
                Text(amount?.wonText(exact: true) ?? "금액을 직접 쓰거나 아래에서 더해 주세요")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .contentShape(Rectangle())
            .onTapGesture { isEditing = true }

            HStack(spacing: 8) {
                addButton("+1억", 100_000_000)
                addButton("+1,000만", 10_000_000)
                addButton("+100만", 1_000_000)
            }
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)

            Toggle("빚이 재산보다 많아요", isOn: $isNegative)
                .font(.subheadline)

            Button("몇 층인지 보기") { check() }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(amount == nil)
        }
        .cardStyle()
    }

    private func addButton(_ title: String, _ value: Int) -> some View {
        Button {
            let sum = abs(amount ?? 0) + value
            if String(sum).count <= Self.maxDigits { input = sum.commaText }
        } label: {
            Text(title)
                .font(.subheadline.weight(.medium))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: AppTheme.controlRadius))
        }
        .buttonStyle(.plain)
    }

    private var examples: some View {
        listSection(title: "이 금액은 몇 층일까") {
            row("전국 한가운데 집", detail: nil, amount: NetWorthDistribution.median)
            Divider()
            row("전국 평균", detail: nil, amount: NetWorthDistribution.mean)
            Divider()
            row("10층이 시작되는 금액", detail: nil, amount: NetWorthDistribution.deciles[8])
        }
    }

    private var historySection: some View {
        listSection(title: "최근에 본 금액", trailing: {
            Button("모두 지우기") {
                HistoryStore.clear()
                history = []
            }
            .font(.subheadline)
        }) {
            ForEach(Array(history.enumerated()), id: \.element.id) { index, item in
                if index > 0 { Divider() }
                row(item.netWorth.wonText, detail: item.date.formatted(.dateTime.year().month().day().locale(Locale(identifier: "ko_KR"))), amount: item.netWorth)
            }
        }
    }

    private func listSection<Trailing: View, Rows: View>(title: String, @ViewBuilder trailing: () -> Trailing = { EmptyView() }, @ViewBuilder rows: () -> Rows) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title).font(.headline)
                Spacer()
                trailing()
            }
            VStack(spacing: 0) { rows() }
                .padding(.horizontal, 16)
                .background(AppTheme.card, in: RoundedRectangle(cornerRadius: AppTheme.radius))
                .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).strokeBorder(AppTheme.hairline))
        }
    }

    private func row(_ title: String, detail: String?, amount: Int) -> some View {
        let ranking = RankingResult(netWorth: amount)
        return Button { open(ranking) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).foregroundStyle(.primary)
                    Text(detail ?? amount.wonText).font(.footnote).foregroundStyle(.secondary)
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(ranking.floor)층").fontWeight(.semibold)
                    Text(ranking.percentText).font(.footnote).foregroundStyle(.secondary)
                }
                .monospacedDigit()
            }
            .font(.body)
            .frame(minHeight: 60)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    private func check() {
        guard let amount else { return }
        history = HistoryStore.add(amount)
        checkCount += 1
        open(RankingResult(netWorth: amount))
    }

    private func open(_ ranking: RankingResult) {
        isEditing = false
        result = ranking
    }

    /// 세 번째로 결과를 보고 돌아왔을 때, 버전마다 한 번만
    private func askForReviewIfNeeded() {
        let version = Bundle.main.shortVersion
        guard checkCount >= 3, reviewAskedVersion != version else { return }
        reviewAskedVersion = version
        requestReview()
    }
}

extension Bundle {
    var shortVersion: String { infoDictionary?["CFBundleShortVersionString"] as? String ?? "" }
    var buildNumber: String { infoDictionary?["CFBundleVersion"] as? String ?? "" }
}

#Preview { ContentView() }
