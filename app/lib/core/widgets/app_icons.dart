import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Semantic icon aliases over Phosphor. Feature code references
/// `AppIcons.home` rather than `PhosphorIconsRegular.house`, so swapping the
/// icon set or a specific glyph happens in one place.
///
/// `*Fill` variants are used for active/selected states.
abstract final class AppIcons {
  // Navigation
  static const PhosphorFlatIconData home = PhosphorIconsRegular.house;
  static const PhosphorFlatIconData homeFill = PhosphorIconsFill.house;
  static const PhosphorFlatIconData messages =
      PhosphorIconsRegular.chatCircleDots;
  static const PhosphorFlatIconData messagesFill =
      PhosphorIconsFill.chatCircleDots;

  /// A text to a customer, on the floating buttons (it was a pencil).
  static const PhosphorFlatIconData newText = PhosphorIconsBold.chatCircleText;

  /// The texts already going with a customer: two bubbles, so nobody expects a
  /// blank new conversation (Jason, 21 Nov).
  static const PhosphorFlatIconData texts = PhosphorIconsBold.chatsCircle;
  static const PhosphorFlatIconData phone = PhosphorIconsRegular.phone;
  static const PhosphorFlatIconData social = PhosphorIconsRegular.globe;
  static const PhosphorFlatIconData socialFill = PhosphorIconsFill.globe;
  static const PhosphorFlatIconData search =
      PhosphorIconsRegular.magnifyingGlass;
  static const PhosphorFlatIconData schedule = PhosphorIconsRegular.calendar;
  static const PhosphorFlatIconData scheduleFill = PhosphorIconsFill.calendar;
  static const PhosphorFlatIconData calendarCheck =
      PhosphorIconsFill.calendarCheck;

  // Message delivery status (pending / sent / read)
  static const PhosphorFlatIconData pendingClock = PhosphorIconsRegular.clock;
  static const PhosphorFlatIconData readChecks = PhosphorIconsBold.checks;
  static const PhosphorFlatIconData projects = PhosphorIconsRegular.folder;
  static const PhosphorFlatIconData projectsFill = PhosphorIconsFill.folder;

  // Actions
  static const PhosphorFlatIconData add = PhosphorIconsBold.plus;
  static const PhosphorFlatIconData minus = PhosphorIconsBold.minus;
  static const PhosphorFlatIconData check = PhosphorIconsBold.check;
  static const PhosphorFlatIconData successFill = PhosphorIconsFill.checkCircle;
  static const PhosphorFlatIconData circle = PhosphorIconsRegular.circle;
  static const PhosphorFlatIconData arrowUp = PhosphorIconsBold.arrowUp;
  static const PhosphorFlatIconData arrowDown = PhosphorIconsBold.arrowDown;
  static const PhosphorFlatIconData close = PhosphorIconsBold.x;
  static const PhosphorFlatIconData sort = PhosphorIconsBold.arrowsDownUp;
  static const PhosphorFlatIconData filter = PhosphorIconsBold.funnelSimple;
  static const PhosphorFlatIconData send = PhosphorIconsBold.paperPlaneTilt;
  static const PhosphorFlatIconData copy = PhosphorIconsBold.copySimple;
  static const PhosphorFlatIconData delete = PhosphorIconsBold.trashSimple;
  static const PhosphorFlatIconData trash = PhosphorIconsBold.trashSimple;
  static const PhosphorFlatIconData reply = PhosphorIconsBold.arrowBendUpLeft;
  static const PhosphorFlatIconData pin = PhosphorIconsBold.pushPin;
  static const PhosphorFlatIconData mute = PhosphorIconsBold.bellSlash;
  static const PhosphorFlatIconData archive = PhosphorIconsBold.archive;
  static const PhosphorFlatIconData markUnread = PhosphorIconsBold.envelope;
  static const PhosphorFlatIconData back = PhosphorIconsBold.caretLeft;
  static const PhosphorFlatIconData forward = PhosphorIconsBold.shareFat;
  static const PhosphorFlatIconData chevronRight =
      PhosphorIconsRegular.caretRight;
  static const PhosphorFlatIconData chevronLeft =
      PhosphorIconsRegular.caretLeft;
  static const PhosphorFlatIconData chevronDown =
      PhosphorIconsRegular.caretDown;
  static const PhosphorFlatIconData more = PhosphorIconsBold.dotsThree;
  static const PhosphorFlatIconData edit = PhosphorIconsRegular.pencilSimple;

  // Status / system
  static const PhosphorFlatIconData bell = PhosphorIconsRegular.bellSimple;
  static const PhosphorFlatIconData bellFill = PhosphorIconsFill.bellSimple;
  static const PhosphorFlatIconData lock = PhosphorIconsRegular.lock;
  static const PhosphorFlatIconData lockOpen = PhosphorIconsRegular.lockOpen;
  static const PhosphorFlatIconData bookmark =
      PhosphorIconsRegular.bookmarkSimple;
  static const PhosphorFlatIconData bookmarkFill =
      PhosphorIconsFill.bookmarkSimple;
  static const PhosphorFlatIconData warning = PhosphorIconsFill.warningCircle;
  static const PhosphorFlatIconData wifiOff = PhosphorIconsRegular.wifiSlash;

  // Quick actions
  static const PhosphorFlatIconData camera = PhosphorIconsRegular.camera;
  static const PhosphorFlatIconData video = PhosphorIconsRegular.videoCamera;
  static const PhosphorFlatIconData image = PhosphorIconsRegular.image;
  static const PhosphorFlatIconData job = PhosphorIconsRegular.briefcase;
  static const PhosphorFlatIconData quote = PhosphorIconsRegular.coins;
  static const PhosphorFlatIconData markDone = PhosphorIconsRegular.checkCircle;
  static const PhosphorFlatIconData timer = PhosphorIconsRegular.timer;
  static const PhosphorFlatIconData receipt = PhosphorIconsRegular.receipt;
  static const PhosphorFlatIconData refer = PhosphorIconsRegular.arrowUpRight;
  static const PhosphorFlatIconData magicLink = PhosphorIconsRegular.link;
  static const PhosphorFlatIconData mileage = PhosphorIconsRegular.mapPin;
  static const PhosphorFlatIconData restore =
      PhosphorIconsRegular.arrowClockwise;

  // Content
  static const PhosphorFlatIconData sparkle = PhosphorIconsRegular.sparkle;
  static const PhosphorFlatIconData sparkleFill = PhosphorIconsFill.sparkle;
  static const PhosphorFlatIconData addOns = PhosphorIconsRegular.puzzlePiece;
  static const PhosphorFlatIconData addOnsFill = PhosphorIconsFill.puzzlePiece;
  static const PhosphorFlatIconData update = PhosphorIconsRegular.arrowCircleUp;
  static const PhosphorFlatIconData assistantOff = PhosphorIconsRegular.robot;
  static const PhosphorFlatIconData mapPin = PhosphorIconsRegular.mapPin;
  // Live tracking / turn-by-turn guidance.
  static const PhosphorFlatIconData navigation =
      PhosphorIconsFill.navigationArrow;
  static const PhosphorFlatIconData turnLeft =
      PhosphorIconsBold.arrowBendUpLeft;
  static const PhosphorFlatIconData turnRight =
      PhosphorIconsBold.arrowBendUpRight;
  static const PhosphorFlatIconData straight = PhosphorIconsBold.arrowUp;
  static const PhosphorFlatIconData roundabout =
      PhosphorIconsBold.arrowsClockwise;
  static const PhosphorFlatIconData merge = PhosphorIconsBold.arrowsMerge;
  static const PhosphorFlatIconData destinationFlag =
      PhosphorIconsFill.flagCheckered;
  static const PhosphorFlatIconData price = PhosphorIconsRegular.currencyDollar;
  static const PhosphorFlatIconData microphone =
      PhosphorIconsRegular.microphone;
  static const PhosphorFlatIconData star = PhosphorIconsFill.star;
  static const PhosphorFlatIconData heart = PhosphorIconsRegular.heart;
  static const PhosphorFlatIconData heartFill = PhosphorIconsFill.heart;
  static const PhosphorFlatIconData share = PhosphorIconsRegular.shareNetwork;
  static const PhosphorFlatIconData verified = PhosphorIconsFill.sealCheck;
  static const PhosphorFlatIconData attach = PhosphorIconsRegular.paperclip;

  // Account / settings
  static const PhosphorFlatIconData settings = PhosphorIconsRegular.gear;
  static const PhosphorFlatIconData user = PhosphorIconsRegular.user;
  static const PhosphorFlatIconData signOut = PhosphorIconsRegular.signOut;

  // Material / trade categories (estimator material thumbnails fallback)
  static const PhosphorFlatIconData matPaint = PhosphorIconsRegular.paintRoller;
  static const PhosphorFlatIconData matPlumbing = PhosphorIconsRegular.wrench;
  static const PhosphorFlatIconData matElectrical =
      PhosphorIconsRegular.lightning;
  static const PhosphorFlatIconData matWood = PhosphorIconsRegular.hammer;
  static const PhosphorFlatIconData matFasteners = PhosphorIconsRegular.nut;
  static const PhosphorFlatIconData matCleaning = PhosphorIconsRegular.broom;
  static const PhosphorFlatIconData matLumber = PhosphorIconsRegular.tree;
  static const PhosphorFlatIconData matGeneric = PhosphorIconsRegular.package;
}
