class DtoCreateTeamRequest {
  final String message;

  DtoCreateTeamRequest({required this.message});

  Map<String, dynamic> toJson() => {"message": message};
}
