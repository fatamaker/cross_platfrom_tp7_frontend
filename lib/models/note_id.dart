class NoteId {
  final int etudiant;
  final int matiere;

  NoteId({
    required this.etudiant,
    required this.matiere,
  });

  Map<String, dynamic> toJson() {
    return {
      "etudiant": etudiant,
      "matiere": matiere,
    };
  }
}
