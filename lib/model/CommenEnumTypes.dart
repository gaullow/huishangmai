enum FeeType {
  free(0, "免费加入"),
  fee(1, "入会费"),
  unknown(-1, '');

  const FeeType(this.number, this.value);

  final int number;

  final String value;

  static FeeType getTypeByTitle(String title) =>
      FeeType.values.firstWhere((activity) => activity.name == title,
          orElse: () => FeeType.unknown);

  static FeeType getType(int number) =>
      FeeType.values.firstWhere((activity) => activity.number == number,
          orElse: () => FeeType.unknown);

  static String getValue(int number) => FeeType.values
      .firstWhere((activity) => activity.number == number,
          orElse: () => FeeType.unknown)
      .value;
}

enum OrgKindType {
  folk(0, "民 办"),
  official(1, "官 方"),
  unknown(-1, '');

  const OrgKindType(this.number, this.value);

  final int number;

  final String value;

  static OrgKindType getTypeByTitle(String title) =>
      OrgKindType.values.firstWhere((activity) => activity.name == title,
          orElse: () => OrgKindType.unknown);

  static OrgKindType getType(int number) =>
      OrgKindType.values.firstWhere((activity) => activity.number == number,
          orElse: () => OrgKindType.unknown);

  static String getValue(int number) => OrgKindType.values
      .firstWhere((activity) => activity.number == number,
          orElse: () => OrgKindType.unknown)
      .value;
}
