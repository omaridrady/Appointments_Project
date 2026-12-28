class DtoCreateTeam {
  final String name;

  const DtoCreateTeam({required this.name});

  Map<String, dynamic> toJson() => {"name": name};
}
