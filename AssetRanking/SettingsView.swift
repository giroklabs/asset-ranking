import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var showingMailHelp = false

    private let otherApps: [(name: String, about: String, id: String)] = [
        ("투자일기", "매매 이유와 결과를 적는 일기", "6749032183"),
        ("배당노트", "배당금 계산과 배당 일정", "6756231876"),
        ("증여공간", "증여 한도와 증여세 계산", "6751738408"),
    ]

    var body: some View {
        NavigationStack {
            List {
                Section("계산 방법") {
                    NavigationLink("층마다 필요한 금액") { FloorTableView() }
                    NavigationLink("자료 출처") { DataSourceView() }
                }
                Section {
                    Button("불편한 점 알려 주기") { openFeedbackMail() }
                }
                Section("기록랩스의 다른 앱") {
                    ForEach(otherApps, id: \.id) { app in
                        Link(destination: URL(string: "https://apps.apple.com/kr/app/id\(app.id)?ct=assetranking")!) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(app.name).foregroundStyle(Color.primary)
                                Text(app.about).font(.footnote).foregroundStyle(Color.secondary)
                            }
                        }
                    }
                }
                Section {
                    NavigationLink("이용약관") { TermsView() }
                    Link("개인정보 처리방침", destination: URL(string: "https://giroklabs.github.io/privacy.html")!)
                    LabeledContent("버전", value: Bundle.main.shortVersion)
                    LabeledContent("만든 곳", value: "기록랩스")
                }
            }
            .navigationTitle("설정")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("닫기") { dismiss() } }
            }
            .alert("메일 앱을 열 수 없어요", isPresented: $showingMailHelp) {
                Button("주소 복사") { UIPasteboard.general.string = "giroklabs@gmail.com" }
                Button("닫기", role: .cancel) {}
            } message: {
                Text("giroklabs@gmail.com으로 보내 주세요.")
            }
        }
        .tint(AppTheme.accent)
    }

    private func openFeedbackMail() {
        var parts = URLComponents()
        parts.scheme = "mailto"
        parts.path = "giroklabs@gmail.com"
        let device = "\(UIDevice.current.model), iOS \(UIDevice.current.systemVersion)"
        parts.queryItems = [
            URLQueryItem(name: "subject", value: "[자산랭킹] 불편한 점"),
            URLQueryItem(name: "body", value: "\n\n\n버전 \(Bundle.main.shortVersion)(\(Bundle.main.buildNumber)), \(device)"),
        ]
        guard let url = parts.url else { return }
        openURL(url) { accepted in if !accepted { showingMailHelp = true } }
    }
}

struct FloorTableView: View {
    var body: some View {
        List {
            Section {
                ForEach((1...10).reversed(), id: \.self) { floor in
                    LabeledContent {
                        Text(RankingResult.floorFrom(floor)).monospacedDigit()
                    } label: {
                        Text("\(floor)층")
                        Text("상위 \(100 - floor * 10)~\(110 - floor * 10)%")
                    }
                }
            } footer: {
                Text("전국 가구를 순자산 순서로 줄 세워 10%씩 나눈 층이에요. 상위 1%는 약 \(NetWorthDistribution.topOnePercentAmount / 100_000_000)억 원부터로 추정해요.")
            }
        }
        .navigationTitle("층마다 필요한 금액")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DataSourceView: View {
    var body: some View {
        List {
            Section {
                LabeledContent("조사", value: NetWorthDistribution.surveyName)
                LabeledContent("기준 시점", value: NetWorthDistribution.referenceDate)
                LabeledContent("발표", value: "2026년 12월")
                Link("공식 보도자료 보기", destination: URL(string: "https://www.korea.kr/briefing/pressReleaseView.do?newsId=156792146")!)
            } footer: {
                Text("국가데이터처·한국은행·금융감독원이 전국 약 2만 가구를 조사해 해마다 발표해요.\n\n1층부터 9층까지는 발표된 경계 금액을 그대로 쓰고, 그 사이는 고르게 나눠 계산해요. 10층 안의 순위는 상위 10%가 가진 순자산 비율(47.0%)로 추정해요.\n\n이 앱은 정부 기관이 만든 앱이 아니에요.")
            }
        }
        .navigationTitle("자료 출처")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct TermsView: View {
    var body: some View {
        ScrollView {
            Text(termsText)
                .font(.subheadline)
                .lineSpacing(4)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
        }
        .navigationTitle("이용약관")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private let termsText = """
제1조 (목적)
본 약관은 "자산랭킹"(이하 "서비스")이 제공하는 자산 통계 및 순위 계산 서비스의 이용조건 및 절차, 이용자와 서비스 제공자의 권리, 의무 및 책임사항을 규정함을 목적으로 합니다.

제2조 (서비스의 내용)
1. 본 서비스는 국가데이터처·한국은행·금융감독원이 발표하는 가계금융복지조사를 바탕으로, 사용자가 입력한 순자산액의 전국 가구 기준 순위를 계산하여 보여줍니다.
2. 본 서비스는 단순 참고용 시뮬레이션 정보를 제공하며, 어떠한 공식 금융 진단이나 자문 역할도 수행하지 않습니다.

제3조 (면책조항)
1. 본 서비스에서 계산되어 표시되는 자산 순위는 2026년 3월 말 기준 통계자료에 기반한 추정치로, 실제 가계 상황 및 금융기관의 평가 지표와 상이할 수 있습니다.
2. 서비스 제공자는 본 서비스의 정보를 신뢰하여 행한 자산 관리, 금융 거래 등 어떠한 결정에 대해서도 법적 책임을 지지 않습니다.
3. 서비스 통신 장애, 시스템 오류 등 서비스 일시 중단으로 발생한 어떠한 간접적 손해에 대해서도 책임을 지지 않습니다.

제4조 (이용자의 의무)
1. 이용자는 건전한 목적으로 본 서비스를 이용해야 하며, 허위 정보를 다량 입력하여 시스템에 부하를 주거나 조작하려는 시도를 해서는 안 됩니다.

부칙
본 약관은 앱 배포일부터 시행됩니다.
"""
