class Note {
  final int nce; // On garde ce nom en interne pour la cohérence Flutter
  final int codMat;
  final double valeurNote;

  Note({
    required this.nce,
    required this.codMat,
    required this.valeurNote,
  });

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      nce: json["etudiant"]?["etudiantId"] ??
          json["etudiantId"] ??
          json["nce"] ??
          0,
      codMat: json["matiere"]?["codMat"] ?? json["codMat"] ?? 0,
      valeurNote: (json["valeurNote"] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "etudiantId": nce, // ✅ Le backend attend 'etudiantId'
      "codMat": codMat, // ✅ Correct
      "valeurNote": valeurNote, // ✅ Correct
    };
  }
}
