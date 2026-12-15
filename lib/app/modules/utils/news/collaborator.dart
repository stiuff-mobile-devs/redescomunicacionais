// Colaborador de uma matéria. No NewsModel cada um é um texto só:
// "Nome <email>" (editor/admin escolhido na lista) ou "Nome" (digitado à mão e
// matérias antigas). Fica no mesmo campo para não mudar o texto assinado.
// Na tela mostre sempre `name`, nunca o texto completo.
class Collaborator {
  final String name;
  final String? email;

  const Collaborator({required this.name, this.email});

  static final RegExp _format = RegExp(r'^(.*)<([^<>\s]+@[^<>\s]+)>\s*$');

  // Leitura tolerante: sem e-mail válido no fim, o texto todo é o nome
  factory Collaborator.parse(String value) {
    final match = _format.firstMatch(value);
    if (match == null) return Collaborator(name: value.trim());

    final String email = match.group(2)!;
    final String name = match.group(1)!.trim();
    return Collaborator(name: name.isEmpty ? email : name, email: email);
  }

  String encode() {
    final String cleanName = name.replaceAll(RegExp('[<>]'), '').trim();
    final String cleanEmail = email?.trim() ?? '';
    return cleanEmail.isEmpty ? cleanName : '$cleanName <$cleanEmail>';
  }

  // Com e-mail nos dois lados, só o e-mail conta (nomes iguais não confundem).
  // Sem e-mail em um deles, resta comparar o nome.
  bool isSamePerson(Collaborator other) {
    final String mine = email?.trim().toLowerCase() ?? '';
    final String theirs = other.email?.trim().toLowerCase() ?? '';
    if (mine.isNotEmpty && theirs.isNotEmpty) return mine == theirs;

    final String myName = _normalize(name);
    return myName.isNotEmpty && myName == _normalize(other.name);
  }

  // Ignora maiúsculas, acentos e espaços repetidos
  static String _normalize(String text) {
    const accents = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
    const plain = 'aaaaaeeeeiiiiooooouuuucn';
    return text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), ' ')
        .split('')
        .map((char) {
      final int index = accents.indexOf(char);
      return index < 0 ? char : plain[index];
    }).join();
  }
}
