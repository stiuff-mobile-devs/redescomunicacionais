import 'package:flutter_test/flutter_test.dart';
import 'package:redescomunicacionais/app/modules/utils/news/collaborator.dart';

void main() {
  Collaborator person(String name, [String? email]) =>
      Collaborator(name: name, email: email);

  test('nome e e-mail vão e voltam no mesmo texto', () {
    final text = person('Ana Souza', 'ana@exemplo.com').encode();
    expect(text, 'Ana Souza <ana@exemplo.com>');

    final parsed = Collaborator.parse(text);
    expect(parsed.name, 'Ana Souza');
    expect(parsed.email, 'ana@exemplo.com');
  });

  test('só nome (digitado à mão ou matéria antiga) fica sem e-mail', () {
    final parsed = Collaborator.parse(' Ana Souza ');
    expect(parsed.name, 'Ana Souza');
    expect(parsed.email, isNull);
    expect(parsed.encode(), 'Ana Souza');
  });

  test('texto fora do formato vira nome, sem erro', () {
    for (final text in ['', '<>', 'Ana <sem email>', 'Ana <a@b.com> extra']) {
      expect(Collaborator.parse(text).name, text);
      expect(Collaborator.parse(text).email, isNull);
    }
    expect(Collaborator.parse('<a@b.com>').name, 'a@b.com');
  });

  test('nome com < e > não quebra o formato', () {
    final text = person('Ana <3', 'ana@exemplo.com').encode();
    expect(Collaborator.parse(text).email, 'ana@exemplo.com');
  });

  test('com e-mail nos dois, só o e-mail conta', () {
    expect(
        person('Ana', 'ANA@exemplo.com')
            .isSamePerson(person('Outro nome', 'ana@exemplo.com')),
        isTrue);
    expect(person('Ana', 'a@b.com').isSamePerson(person('Ana', 'c@d.com')),
        isFalse);
  });

  test('sem e-mail em um dos lados, compara o nome', () {
    expect(person('joao  conceicao').isSamePerson(person('João Conceição', 'j@b.com')),
        isTrue);
    expect(person('João').isSamePerson(person('Maria', 'm@b.com')), isFalse);
    expect(person('').isSamePerson(person('', 'm@b.com')), isFalse);
  });
}
