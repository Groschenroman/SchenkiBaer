import SwiftUI

extension BearPoseCatalog {
    /// Holding the present, smiling a little wider: "All wrapped up."
    static let holdingPresent: BearPose = {
        var pose = BearPose()
        pose.squint = 0.008
        pose.headTilt = -3
        return pose
    }()

    /// Paws clasped, eyes shut with a broad smile, head tilted: beaming after giving a present away.
    static let beaming: BearPose = {
        var pose = clasped
        pose.eyeOpenness = 0.05
        pose.squint = 0.014
        pose.headTilt = 5
        pose.headLift = 0.008
        pose.blush = 0.4
        return pose
    }()

    /// The pose that stands for a gift's status, in place of a photo.
    static func pose(for status: GiftStatus) -> BearPose {
        switch status {
        case .idea: ponder
        case .ordered: salute
        case .inProgress: wipe
        case .ready: holdingPresent
        case .given: beaming
        }
    }
}

/// The bear in the pose of a gift's status, for gifts without a photo. Changing the status swaps the pose with a
/// little hop, or a fade with Reduce Motion.
struct StatusBear: View {
    enum Framing {
        /// Head, paws and chest, for small thumbnails where the whole bear would be too tiny to read.
        case upperBody
        /// The whole bear, standing on the bottom edge.
        case whole
    }

    let status: GiftStatus
    var framing = Framing.whole
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geometry in
            let height = framing == .upperBody ? geometry.size.height / 0.64 : geometry.size.height * 0.9
            BearFigure(pose: BearPoseCatalog.pose(for: status))
                .frame(width: height * BearFigure.aspectRatio, height: height)
                .frame(width: geometry.size.width, height: geometry.size.height, alignment: framing == .upperBody ? .top : .bottom)
                // Upper body: a little room above the ears. Whole: standing just above the bottom edge.
                .offset(y: framing == .upperBody ? geometry.size.height * 0.06 : -geometry.size.height * 0.03)
                .id(status)
                .transition(
                    reduceMotion
                        ? .opacity
                        : .asymmetric(insertion: .scale(scale: 0.8, anchor: .bottom).combined(with: .opacity), removal: .opacity)
                )
        }
        .animation(.spring(duration: 0.45, bounce: 0.4), value: status)
        // Decorative: the status is always written next to it.
        .accessibilityHidden(true)
    }
}

#Preview {
    HStack {
        ForEach(GiftStatus.allCases) { status in
            VStack {
                StatusBear(status: status, framing: .upperBody)
                    .frame(width: 48, height: 48)
                    .background(StatusBackground(status: status))
                    .clipShape(.rect(cornerRadius: 10))
                StatusBear(status: status)
                    .frame(width: 64, height: 110)
                    .background(StatusBackground(status: status))
            }
        }
    }
}
