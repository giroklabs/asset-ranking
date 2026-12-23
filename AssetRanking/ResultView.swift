import SwiftUI

struct ResultView: View {
    let result: AssetRankingResult
    let onBack: () -> Void
    
    @State private var showingDetails = false
    @State private var animationOffset: CGFloat = 50
    @State private var animationOpacity: Double = 0
    
    // 숫자를 쉼표로 포맷팅 (순위용)
    private func formatNumber(_ number: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: number)) ?? "\(number)"
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            // 배경 그라데이션
            AppTheme.backgroundGradient
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 고정 헤더
                HStack {
                    BackButton(action: {
                        print("🔙 뒤로가기 버튼 클릭됨")
                        onBack()
                    })
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                
                ScrollView {
                    VStack(spacing: 24) {
                        // 결과 타이틀
                        VStack(spacing: 8) {
                            Text("자산 순위 결과")
                                .font(AppTheme.getFont(size: 28, weight: .bold))
                                .foregroundColor(.primary)
                            
                            Text("당신의 순자산 순위는")
                                .font(AppTheme.getFont(size: 16, weight: .light))
                                .foregroundColor(.secondary)
                        }
                    
                    // 메인 결과 카드
                    CardView(cornerRadius: 20, shadowRadius: 12) {
                        VStack(spacing: 24) {
                            // 자산 금액
                            VStack(spacing: 8) {
                                Text("순자산액")
                                    .font(AppTheme.getFont(size: 16, weight: .light))
                                    .foregroundColor(.secondary)
                                
                                Text("₩\(result.netWorth.formattedKorean)")
                                    .font(AppTheme.getFont(size: 32, weight: .bold))
                                    .foregroundColor(RankColorHelper.colorForRank(result.percentile))
                            }
                            
                            // 순위 정보
                            VStack(spacing: 12) {
                                HStack {
                                    Text("전체 순위")
                                        .font(AppTheme.getFont(size: 14, weight: .light))
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    Text("\(formatNumber(result.rank))위")
                                        .font(AppTheme.getFont(size: 16, weight: .semibold))
                                        .foregroundColor(.primary)
                                }
                                
                                HStack {
                                    Text(result.percentile <= 50 ? "상위 비율" : "하위 비율")
                                        .font(AppTheme.getFont(size: 14, weight: .light))
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    Text(result.percentile <= 50 ? 
                                         "\(String(format: "%.2f", result.percentile))%" : 
                                         "\(String(format: "%.2f", 100 - result.percentile))%")
                                        .font(AppTheme.getFont(size: 16, weight: .semibold))
                                        .foregroundColor(.primary)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(.systemGray6))
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .offset(y: animationOffset)
                    .opacity(animationOpacity)
                    
                    // 자산 순위 시각화
                    AssetRankingVisualization(
                        percentile: result.percentile,
                        netWorth: result.netWorth
                    )
                    .padding(.horizontal, 20)
                    .offset(y: animationOffset + 10)
                    .opacity(animationOpacity * 0.9)
                    
                    // 상세 통계 카드들
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        ResultCard(
                            title: "평균 순자산",
                            value: "₩\(result.averageNetWorth.formattedKorean)",
                            subtitle: "전국 평균",
                            color: .blue
                        )
                        
                        ResultCard(
                            title: "중간값 순자산",
                            value: "₩\(result.medianNetWorth.formattedKorean)",
                            subtitle: "전국 중간값",
                            color: .green
                        )
                    }
                    .padding(.horizontal, 20)
                    .offset(y: animationOffset + 20)
                    .opacity(animationOpacity * 0.8)
                    
                    // 비교 정보
                    CardView(cornerRadius: 16, shadowRadius: 8) {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("분석 결과")
                                .font(AppTheme.getFont(size: 18, weight: .semibold))
                                .foregroundColor(.primary)
                            
                            VStack(alignment: .leading, spacing: 12) {
                                Text(result.medianComparison)
                                    .font(AppTheme.getFont(size: 16, weight: .light))
                                    .foregroundColor(.primary)
                                
                                Text(result.averageComparison)
                                    .font(AppTheme.getFont(size: 16, weight: .light))
                                    .foregroundColor(.primary)
                                
                                if let nextFloor = result.nextFloorRequirement {
                                    Divider()
                                        .padding(.vertical, 4)
                                    
                                    Text(nextFloor)
                                        .font(AppTheme.getFont(size: 16, weight: .light))
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .offset(y: animationOffset + 40)
                    .opacity(animationOpacity * 0.6)
                    
                    // 면책 조항
                    VStack(spacing: 8) {
                        Text("※ 면책 조항")
                            .font(AppTheme.getFont(size: 10, weight: .semibold))
                            .foregroundColor(.secondary)
                            .padding(.top, 40)
                        
                        Text("본 데이터는 2025년 3월 기준 통계청 가계금융복지조사 공식 발표 자료를 기반으로 통계적으로 추정한 참고 자료이며, 개인의 실제 순위와 다를 수 있습니다. 정확한 자산 순위는 전문 금융기관을 통해 확인하시기 바랍니다.")
                            .font(AppTheme.getFont(size: 9, weight: .light))
                            .foregroundColor(.secondary)
                            .opacity(0.6)
                            .multilineTextAlignment(.center)
                            .lineSpacing(2)
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 20)
                    
                    Spacer(minLength: 100)
                }
            }
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarHidden(true)
        .onAppear {
            startAnimation()
        }
    }
    
    private func startAnimation() {
        withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
            animationOffset = 0
            animationOpacity = 1
        }
    }
    
    private func shareResult() {
        let shareText = """
        💰 자산랭킹 결과
        
        순자산액: ₩\(result.netWorth.formattedKorean)
        전국 순위: \(result.rank.formattedKorean)위
        상위 비율: \(String(format: "%.1f", result.percentile))%
        자산 그룹: \(result.category.rawValue)
        
        \(result.description)
        
        #자산랭킹 #AssetRank
        """
        
        let activityViewController = UIActivityViewController(
            activityItems: [shareText],
            applicationActivities: nil
        )
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController?.present(activityViewController, animated: true)
        }
    }
}

#Preview {
    ResultView(
        result: AssetRankingResult(
            netWorth: 150000000,
            percentile: 15.5,
            rank: 8000000,
            totalPopulation: 52000000,
            averageNetWorth: 65000000,
            medianNetWorth: 45000000,
            category: .top25,
            description: "전국 상위 25%의 자산을 보유하고 있습니다",
            medianComparison: "전국 중간값 대비 3.3배 높습니다",
            averageComparison: "전국 평균값 대비 2.3배 높습니다",
            nextFloorRequirement: "다음 층(6층)으로 올라가려면 1억5천만원의 자산 추가가 필요합니다"
        ),
        onBack: {}
    )
}
