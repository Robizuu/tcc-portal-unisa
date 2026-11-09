import 'package:flutter_test/flutter_test.dart';

import 'package:portal_unisa/core/navigation/link_policy.dart';

/// Testes de unidade da política de links (RF08).
void main() {
  group('isHostInDomains', () {
    const domains = ['unisa.br'];

    test('aceita o domínio exato e seus subdomínios', () {
      expect(isHostInDomains('unisa.br', domains), isTrue);
      expect(isHostInDomains('portalaluno.unisa.br', domains), isTrue);
      expect(isHostInDomains('digital.unisa.br', domains), isTrue);
    });

    test('ignora maiúsculas e ponto final', () {
      expect(isHostInDomains('Portalaluno.UNISA.br', domains), isTrue);
      expect(isHostInDomains('unisa.br.', domains), isTrue);
    });

    test('rejeita domínios parecidos (segurança contra golpes)', () {
      expect(isHostInDomains('notunisa.br', domains), isFalse);
      expect(isHostInDomains('unisa.br.golpe.com', domains), isFalse);
      expect(isHostInDomains('unisa.com.br', domains), isFalse);
    });

    test('rejeita host vazio', () {
      expect(isHostInDomains('', domains), isFalse);
    });
  });

  group('decideLinkTarget', () {
    LinkTarget alvo(String url) => decideLinkTarget(Uri.parse(url));

    test('páginas do portal e domínios permitidos abrem no app', () {
      expect(alvo('https://portalaluno.unisa.br/inicio'), LinkTarget.inApp);
      expect(
        alvo('https://digital.unisa.br/course/view.php?id=1'),
        LinkTarget.inApp,
      );
      expect(alvo('https://avalia.grupoa.com.br/Aluno'), LinkTarget.inApp);
      expect(
        alvo('https://www.agendamentocoordenacaounisa.com/'),
        LinkTarget.inApp,
      );
    });

    test('reuniões do Zoom abrem fora do app', () {
      expect(
        alvo('https://unisa.zoom.us/j/123456789?pwd=abc'),
        LinkTarget.outsideApp,
      );
      expect(alvo('https://zoom.us/j/123456789'), LinkTarget.outsideApp);
    });

    test('outros sites abrem fora do app', () {
      expect(alvo('https://www.google.com/'), LinkTarget.outsideApp);
      // Só o subdomínio de avaliações é permitido, não o site comercial.
      expect(alvo('https://grupoa.com.br/'), LinkTarget.outsideApp);
    });

    test('esquemas de outros apps abrem fora do app', () {
      expect(alvo('tel:+551100000000'), LinkTarget.outsideApp);
      expect(alvo('mailto:alguem@exemplo.com'), LinkTarget.outsideApp);
      expect(alvo('zoomus://zoom.us/join?confno=123'), LinkTarget.outsideApp);
    });

    test('esquemas internos do navegador continuam no app', () {
      expect(alvo('about:blank'), LinkTarget.inApp);
      expect(alvo('data:text/plain,ola'), LinkTarget.inApp);
    });
  });

  group('prefersNativeApp', () {
    test('Zoom tenta primeiro o app nativo', () {
      expect(prefersNativeApp(Uri.parse('https://unisa.zoom.us/j/1')), isTrue);
      expect(prefersNativeApp(Uri.parse('https://zoom.com/j/1')), isTrue);
    });

    test('sites comuns vão direto ao navegador', () {
      expect(prefersNativeApp(Uri.parse('https://www.google.com/')), isFalse);
    });
  });
}
