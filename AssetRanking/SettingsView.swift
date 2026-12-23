import SwiftUI

struct SettingsView: View {
    @State private var showingTerms = false
    @State private var showingDataSource = false
    @State private var showingThresholds = false
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                Color(white: 0.95)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        Spacer().frame(height: 10)
                        
                        // 정보 및 정책 섹션
                        VStack(alignment: .leading, spacing: 8) {
                            Text("정보 및 정책")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .padding(.leading, 20)
                            
                            VStack(spacing: 0) {
                                MenuRow(
                                    icon: "server.rack",
                                    title: "데이터 출처",
                                    iconColor: .orange
                                ) {
                                    showingDataSource = true
                                }
                                
                                MenuRow(
                                    icon: "building.columns.fill",
                                    title: "자산 층별 기준 안내",
                                    iconColor: .purple
                                ) {
                                    showingThresholds = true
                                }
                                
                                MenuRow(
                                    icon: "doc.text.fill",
                                    title: "서비스 이용약관",
                                    iconColor: .blue
                                ) {
                                    showingTerms = true
                                }
                                
                                MenuRow(
                                    icon: "hand.raised.fill",
                                    title: "개인정보 처리방침",
                                    iconColor: .green
                                ) {
                                    if let url = URL(string: "https://giroklabs.github.io/privacy.html") {
                                        UIApplication.shared.open(url)
                                    }
                                }
                                
                                HStack {
                                    Image(systemName: "info.circle.fill")
                                        .foregroundColor(.gray)
                                        .frame(width: 24, height: 24)
                                    
                                    Text("앱 버전")
                                        .font(.system(size: 16))
                                        .foregroundColor(.primary)
                                    
                                    Spacer()
                                    
                                    Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")
                                        .font(.system(size: 16))
                                        .foregroundColor(.secondary)
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 16)
                                
                                HStack {
                                    Image(systemName: "building.2.fill")
                                        .foregroundColor(.gray)
                                        .frame(width: 24, height: 24)
                                    
                                    Text("제작사")
                                        .font(.system(size: 16))
                                        .foregroundColor(.primary)
                                    
                                    Spacer()
                                    
                                    Text("GIROK Labs.")
                                        .font(.system(size: 16))
                                        .foregroundColor(.secondary)
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 16)
                            }
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                            .padding(.horizontal, 20)
                        }
                        
                        Spacer().frame(height: 40)
                    }
                }
            }
            .navigationTitle("설정")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("닫기") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingTerms) {
                TermsOfServiceView()
            }
            .sheet(isPresented: $showingDataSource) {
                DataSourceView()
            }
            .sheet(isPresented: $showingThresholds) {
                AssetThresholdsDefinitionView()
            }
        }
    }
    
    // MARK: - Menu Row Component
    private struct MenuRow: View {
        let icon: String
        let title: String
        let iconColor: Color
        var titleColor: Color = .primary
        let action: () -> Void
        
        var body: some View {
            Button(action: action) {
                HStack {
                    Image(systemName: icon)
                        .foregroundColor(iconColor)
                        .frame(width: 24, height: 24)
                    
                    Text(title)
                        .font(.system(size: 16))
                        .foregroundColor(titleColor)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary)
                        .font(.system(size: 14, weight: .medium))
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
}

// MARK: - Terms of Service View
struct TermsOfServiceView: View {
    @Environment(\.dismiss) var dismiss
    
    let termsText = """
    제1조 (목적)
    본 약관은 "자산랭킹"(이하 "서비스")이 제공하는 자산 통계 및 순위 계산 서비스의 이용조건 및 절차, 이용자와 서비스 제공자의 권리, 의무 및 책임사항을 규정함을 목적으로 합니다.
    
    제2조 (서비스의 내용)
    1. 본 서비스는 통계청에서 제공하는 가계금융복지조사 공식 데이터를 기반으로 사용자가 입력한 순자산액의 전국 백분위 순위를 계산하여 보여줍니다.
    2. 본 서비스는 단순 참고용 시뮬레이션 정보를 제공하며, 어떠한 공식 금융 진단이나 자문 역할도 수행하지 않습니다.
    
    제3조 (면책조항)
    1. 본 서비스에서 계산되어 표시되는 자산 순위는 2025년 3월 기준의 통계자료에 기반한 추정치로, 실제 가계 상황 및 금융기관의 평가 지표와 상이할 수 있습니다.
    2. 서비스 제공자는 본 서비스의 정보를 신뢰하여 행한 자산 관리, 금융 거래 등 어떠한 결정에 대해서도 법적 책임을 지지 않습니다.
    3. 서비스 통신 장애, 시스템 오류 등 서비스 일시 중단으로 발생한 어떠한 간접적 손해에 대해서도 책임을 지지 않습니다.
    
    제4조 (이용자의 의무)
    1. 이용자는 건전한 목적으로 본 서비스를 이용해야 하며, 허위 정보를 다량 입력하여 시스템에 부하를 주거나 조작하려는 시도를 해서는 안 됩니다.
    
    부칙
    본 약관은 앱 배포일부터 시행됩니다.
    """
    
    var body: some View {
        NavigationStack {
            ScrollView {
                Text(termsText)
                    .font(.system(size: 14))
                    .lineSpacing(6)
                    .foregroundColor(.primary)
                    .padding()
            }
            .navigationTitle("서비스 이용약관")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("닫기") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Data Source View
struct DataSourceView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("본 서비스는 대한민국 통계청(kostat.go.kr)에서 공식 발표하는 '2025년 가계금융복지조사(2025년 3월 15일 기준)' 마이크로데이터 및 보도자료 통계 정보를 바탕으로 설계되었습니다.")
                        .lineSpacing(6)
                    
                    Text("• 통계 기초자료: 통계청 가계금융복지조사 결과\n• 조사 대상 시점: 2025년 3월 15일\n• 데이터 업데이트: 연 1회 공식 통계 발표 후 갱신")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .lineSpacing(4)
                }
                .font(.system(size: 16))
                .foregroundColor(.primary)
                .padding()
            }
            .navigationTitle("데이터 출처")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("닫기") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Asset Thresholds Definition View
struct AssetThresholdsDefinitionView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("2025년 통계청 가계금융복지조사 데이터를 기반으로 한 자산 층별 기준 정의입니다.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.bottom, 8)
                    
                    floorRow(title: "팬트하우스", icon: "crown.fill", color: .yellow, desc: "순자산 50억원 이상 (상위 0.001% 내외의 초고자산가)")
                    floorRow(title: "8층", icon: "building.fill", color: .red, desc: "순자산 20억원 이상 (대한민국 상위 1% 자산가)")
                    floorRow(title: "7층", icon: "building.fill", color: .orange, desc: "순자산 12억원 이상 (상위 5% 경계선)")
                    floorRow(title: "6층", icon: "building.fill", color: .brown, desc: "순자산 9억원 이상 (상위 10% 경계선)")
                    floorRow(title: "5층", icon: "building.fill", color: .green, desc: "순자산 4.5억원 이상 (상위 25% 경계선)")
                    floorRow(title: "4층", icon: "building.fill", color: .blue, desc: "순자산 2.4억원 이상 (상위 50%, 대한민국 평균적 중간값)")
                    floorRow(title: "3층", icon: "building.fill", color: .cyan, desc: "순자산 1.2억원 이상 (상위 75% 경계선)")
                    floorRow(title: "2층", icon: "building.fill", color: .purple, desc: "순자산 5천만원 이상 (상위 90% 경계선)")
                    floorRow(title: "1층", icon: "house.fill", color: .gray, desc: "순자산 5천만원 미만 (상위 90% 이하 영역)")
                }
                .padding()
            }
            .navigationTitle("자산 층별 기준 안내")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("닫기") { dismiss() }
                }
            }
        }
    }
    
    private func floorRow(title: String, icon: String, color: Color, desc: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(color)
                    .frame(width: 24, alignment: .leading)
                Text(title)
                    .font(.headline)
                    .foregroundColor(color)
            }
            Text(desc)
                .font(.system(size: 15))
                .foregroundColor(.primary)
                .lineSpacing(4)
            Divider().padding(.top, 8)
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
