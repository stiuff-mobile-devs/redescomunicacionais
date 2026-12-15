import 'package:redescomunicacionais/app/modules/utils/news/test_cities_access.dart';

class CitiesCodes {
  Map<String, String> cities = {
    '1': 'São Sebastião do Alto',
    '2': 'Macuco',
    '3': 'Rio das Flores',
    '4': 'Comendador Levy Gasparian',
    '5': 'Laje do Muriaé',
    '6': 'São José de Ubá',
  };

  // Cidades fictícias da equipe de testes (ver TestCitiesAccess). Os códigos
  // ficam longe dos reais para não colidir com cidades novas.
  static const Map<String, String> testCities = {
    '9001': 'Asgard',
    '9002': 'Atlântida',
  };

  // Cidades que podem ser mostradas a quem está usando o app.
  // Use esta lista nas telas (dentro de um Obx ela acompanha o acesso).
  Map<String, String> get visibleCities => {
        ...cities,
        if (TestCitiesAccess.allowed.value) ...testCities,
      };
}
