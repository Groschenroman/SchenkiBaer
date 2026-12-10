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

    /// Pondering: one fist on the hip, the other paw scratching the side of the head, one brow raised, eyes
    /// up, mouth twisted to one side.
    static let ponder: BearPose = {
        var pose = BearPose.emptyPawed
        pose.leftPaw = PawPose(dx: -100, dy: -30, angle: -20, size: 0.8, elbowOut: 120)
        pose.rightPaw = PawPose(dx: 76, dy: -654, angle: -30)
        pose.browRightLift = -0.022
        pose.lookDown = -0.7
        pose.look = 0.012
        pose.mouthTwist = 1
        pose.headTilt = -3
        return pose
    }()

    /// Fists on the hips, elbows out.
    static let akimbo: BearPose = {
        var pose = BearPose.emptyPawed
        pose.leftPaw = PawPose(dx: -100, dy: -30, angle: -20, size: 0.8, elbowOut: 120)
        pose.rightPaw = PawPose(dx: 100, dy: -30, angle: 20, size: 0.8, elbowOut: 120)
        return pose
    }()

    /// Fists on the hips, head turned in profile toward the left edge of the screen.
    static let lookOutLeft: BearPose = {
        var pose = akimbo
        pose.headTurn = -1
        return pose
    }()

    /// The same toward the right.
    static let lookOutRight: BearPose = {
        var pose = akimbo
        pose.headTurn = 1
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
        pose.rightPaw = PawPose(dx: -60, dy: -680, angle: -170)
        // The fist is turned palm down, so the hammer it holds hangs head down.
        pose.hammerOpacity = 1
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

    /// Eyes shut in delight, a big smile, both paws held out to the sides, palms to the viewer, as in the
    /// emoji 🤗.
    static let openPaws: BearPose = {
        var pose = BearPose.emptyPawed
        pose.leftPaw = PawPose(dx: -150, dy: -260, angle: -18)
        pose.rightPaw = PawPose(dx: 150, dy: -260, angle: 18)
        pose.palms = 1
        pose.reach = 0.5
        pose.happyEyes = 1
        pose.squint = 0.01
        pose.browLift = -0.01
        pose.headTilt = 3
        return pose
    }()

    static let all: [(String, BearPose)] = [
        ("0-clasped", clasped), ("1-rest", .emptyPawed), ("2-shrug", shrug), ("3-ponder", ponder), ("4-akimbo", akimbo),
        ("5-out-left", lookOutLeft), ("6-out-right", lookOutRight), ("7-salute", salute), ("8-wipe", wipe), ("9-blush", blush),
        ("10-open-paws", openPaws),
    ]
}
