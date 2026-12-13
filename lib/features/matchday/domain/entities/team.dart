import 'package:equatable/equatable.dart';

class Team extends Equatable {
  const Team({required this.id, required this.name, required this.shortName});

  final String id;
  final String name;
  final String shortName;

  @override
  List<Object> get props => [id, name, shortName];
}
