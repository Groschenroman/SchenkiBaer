import Foundation

/// The bear's key poses, which its animations move between. With Reduce Motion, the bear fades to them.
nonisolated enum BearPoseCatalog {
    /// Paws up and out, palms up, shoulders raised, brows up: "No idea."
    static let shrug: BearPose = {
        var pose = BearPose.emptyPawed
        pose.leftPaw = PawPose(dx: -85, dy: -190, angle: -45)
        pose.rightPaw = PawPose(dx: 85, dy: -190, angle: 45)
        pose.headLift = 0.018
        pose.headTilt = 6
        pose.browLift = -0.02
        return pose
    }()

    /// Looking down at the left paw on its belly.
    static let lookAtLeftPaw: BearPose = {
        var pose = BearPose.emptyPawed
        pose.lookDown = 1
        pose.headPitch = 0.8
        pose.look = -0.02
        pose.headTurn = -0.35
        pose.leftPaw = PawPose(dy: -30, angle: -10)
        return pose
    }()

    /// Looking down at the right paw.
    static let lookAtRightPaw: BearPose = {
        var pose = BearPose.emptyPawed
        pose.lookDown = 1
        pose.headPitch = 0.8
        pose.look = 0.02
        pose.headTurn = 0.35
        pose.rightPaw = PawPose(dy: -30, angle: 10)
        return pose
    }()

    /// Looking into the far distance on the left of the screen, shading the eyes with the left paw.
    static let lookOutLeft: BearPose = {
        var pose = BearPose.emptyPawed
        pose.headTurn = -1
        pose.look = -0.03
        pose.squint = 0.006
        pose.leftPaw = PawPose(dx: 70, dy: -664, angle: 80)
        return pose
    }()

    /// The same to the right.
    static let lookOutRight: BearPose = {
        var pose = BearPose.emptyPawed
        pose.headTurn = 1
        pose.look = 0.03
        pose.squint = 0.006
        pose.rightPaw = PawPose(dx: -70, dy: -664, angle: -80)
        return pose
    }()

    /// No present, paws clasped in front of the chest, claws interlaced: a happy, content idea.
    static let clasped: BearPose = {
        var pose = BearPose.emptyPawed
        pose.leftPaw = PawPose(dx: 100, dy: -110, angle: 12)
        pose.rightPaw = PawPose(dx: -100, dy: -110, angle: -12)
        return pose
    }()

    /// A salute with the right paw at the brow and a wink: "Understood!"
    static let salute: BearPose = {
        var pose = BearPose.emptyPawed
        pose.wink = 1
        pose.rightPaw = PawPose(dx: 45, dy: -665, angle: -55)
        pose.headTilt = -4
        pose.browLift = -0.008
        return pose
    }()

    /// Wiping the sweat off the forehead with the back of the right paw, which holds a hammer.
    static let wipe: BearPose = {
        var pose = BearPose.emptyPawed
        pose.rightPaw = PawPose(dx: -60, dy: -680, angle: -150)
        pose.hammerOpacity = 1
        // The fist is turned palm down, so the hammer hangs head down.
        pose.hammerAngle = -60
        pose.sweat = 0.4
        pose.sweatOpacity = 1
        pose.browLift = -0.01
        return pose
    }()

    /// Fists under the chin, eyes shut, blushing: all aflutter.
    static let blush: BearPose = {
        var pose = BearPose.emptyPawed
        pose.leftPaw = PawPose(dx: 125, dy: -330, angle: 20, size: 0.75)
        pose.rightPaw = PawPose(dx: -125, dy: -330, angle: -20, size: 0.75)
        pose.eyeOpenness = 0.05
        pose.squint = 0.012
        pose.blush = 1
        return pose
    }()

    static let all: [(String, BearPose)] = [
        ("0-clasped", clasped), ("1-rest", .emptyPawed), ("2-shrug", shrug), ("3-left-paw", lookAtLeftPaw), ("4-right-paw", lookAtRightPaw),
        ("5-out-left", lookOutLeft), ("6-out-right", lookOutRight), ("7-salute", salute), ("8-wipe", wipe), ("9-blush", blush),
    ]
}
