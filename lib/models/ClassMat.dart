class ClassMat {
  final String codMat;
  final String codClass;
  final double coef;
  final int chsm;

  ClassMat({
    required this.codMat,
    required this.codClass,
    required this.coef,
    required this.chsm,
  });

  factory ClassMat.fromJson(Map<String, dynamic> json) {
    return ClassMat(
      codMat: json['id']['codMat'],
      codClass: json['id']['nomClass'],
      coef: json['coef'],
      chsm: json['chsm'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": {
        "codMat": codMat,
        "codClass": codClass,
      },
      "coef": coef,
      "chsm": chsm,
    };
  }
}
