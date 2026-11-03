import 'package:verger/core/month_range.dart';
import 'package:verger/data/exceptions.dart';

/// User-entered data, validated by the repositories before being written.
/// Persisted models are the drift data classes (`User`, `Fruit`, `Orchard`…).

class RegisterInput {
  final String username;
  final String email;
  final String password;

  const RegisterInput({
    required this.username,
    required this.email,
    required this.password,
  });
}

class FruitInput {
  final String name;
  final String? type;
  final MonthRange? flowering;
  final MonthRange? harvest;
  final String? description;
  final String? illustrationPath;

  const FruitInput({
    required this.name,
    this.type,
    this.flowering,
    this.harvest,
    this.description,
    this.illustrationPath,
  });

  void validate() {
    if (name.trim().isEmpty) {
      throw const ValidationException('Le nom du fruit est requis');
    }
  }
}

class OrchardInput {
  final String name;
  final String place;
  final String? description;
  final String? illustrationPath;
  final String? mapPath;

  const OrchardInput({
    required this.name,
    required this.place,
    this.description,
    this.illustrationPath,
    this.mapPath,
  });

  void validate() {
    if (name.trim().isEmpty) {
      throw const ValidationException('Le nom du verger est requis');
    }
    if (place.trim().isEmpty) {
      throw const ValidationException('La localisation est requise');
    }
  }
}

class NoteInput {
  final String title;
  final String content;
  final DateTime date;

  /// Rich text document (Quill Delta JSON), optional.
  final String? body;

  const NoteInput({
    required this.title,
    required this.content,
    required this.date,
    this.body,
  });

  void validate() {
    if (title.trim().isEmpty) {
      throw const ValidationException('Le titre est requis');
    }
  }
}

/// Where a new tree (or line) goes: at the end, or just before an existing one.
sealed class InsertPosition {
  const InsertPosition();
}

class InsertAtEnd extends InsertPosition {
  const InsertAtEnd();
}

class InsertBefore extends InsertPosition {
  /// Id of the existing line / tree the new one is inserted before.
  final String id;

  const InsertBefore(this.id);
}

class TreeInput {
  final String name;
  final String? fruitId;
  final String? description;
  final DateTime? plantedAt;

  const TreeInput({
    required this.name,
    this.fruitId,
    this.description,
    this.plantedAt,
  });

  void validate() {
    if (name.trim().isEmpty) {
      throw const ValidationException("Le nom de l'arbre est requis");
    }
  }
}
