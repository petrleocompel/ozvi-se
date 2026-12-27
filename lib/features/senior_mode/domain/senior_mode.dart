enum SeniorTextSize {
  large(1.15),
  larger(1.3),
  largest(1.5);

  const SeniorTextSize(this.scale);

  final double scale;

  static SeniorTextSize fromIndex(int index) =>
      values[index.clamp(0, values.length - 1)];
}

const double kSeniorAvatarSize = 56;
const double kSeniorButtonHeight = 56;
const double kSeniorIconSize = 28;
const double kSeniorPeoplePanelMinWidth = 340;
const double kSeniorPeoplePanelMaxWidth = 460;

List<T> selectSeniorPeople<T>(
  List<T> conversations,
  List<String> chosenIds,
  String Function(T conversation) idOf,
) {
  if (chosenIds.isEmpty) {
    return conversations;
  }
  final Map<String, T> byId = <String, T>{
    for (final T conversation in conversations)
      idOf(conversation): conversation,
  };
  final List<T> chosen = <T>[
    for (final String id in chosenIds)
      if (byId[id] case final T conversation) conversation,
  ];
  return chosen.isEmpty ? conversations : chosen;
}

/// Whether a launch lands on the people list instead of the place the app was
/// left in. A notification or a link that asked for a place still wins.
bool seniorLaunchOpensPeopleList({
  required bool seniorMode,
  required String? requestedPath,
  required String? rememberedLocation,
}) => seniorMode && requestedPath == null && rememberedLocation == null;
