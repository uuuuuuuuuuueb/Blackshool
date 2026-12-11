import WidgetKit
import SwiftUI

@main
struct LiveActivityBundle: WidgetBundle {
    var body: some Widget {
        SchoolLiveActivity()
    }
}

struct SchoolLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: SchoolActivityAttributes.self) { context in
            LockScreenView(context: context)
                .activityBackgroundTint(.black)
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text("9В").font(.caption.bold()).foregroundStyle(.white)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(timerInterval: Date.now...context.state.targetDate, countsDown: true)
                        .font(.system(.title3, design: .rounded).bold())
                        .monospacedDigit()
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.attributes.className)
                        .font(.caption.weight(.semibold))
                    Text(context.state.caption)
                        .font(.caption2).foregroundStyle(.gray)
                }
            } compactLeading: {
                Text("9В").font(.caption2.bold())
            } compactTrailing: {
                Text(timerInterval: Date.now...context.state.targetDate, countsDown: true)
                    .font(.caption2.monospacedDigit())
            } minimal: {
                Text("9В").font(.caption2.bold())
            }
            .keylineTint(.white)
        }
    }
}

struct LockScreenView: View {
    let context: ActivityViewContext<SchoolActivityAttributes>
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("BLACK SCHOOL · 9В")
                    .font(.caption2.bold()).tracking(1.2).foregroundStyle(.gray)
                Text(context.attributes.className)
                    .font(.headline.weight(.bold)).foregroundStyle(.white)
                Text(context.state.caption)
                    .font(.caption).foregroundStyle(.gray)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text("ОСТАЛОСЬ")
                    .font(.system(size: 8, weight: .bold)).foregroundStyle(.gray)
                Text(timerInterval: Date.now...context.state.targetDate, countsDown: true)
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .monospacedDigit().foregroundStyle(.white)
            }
        }
        .padding(.vertical, 8)
    }
}
