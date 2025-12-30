import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

class CurrencyModel {
  final String name;
  final String code;
  final String buying;
  final String selling;

  CurrencyModel({
    required this.name,
    required this.code,
    required this.buying,
    required this.selling,
  });
}

class CurrencyService {
  Future<List<CurrencyModel>> fetchCurrencies() async {
    final response = await http.get(
      Uri.parse('https://www.tcmb.gov.tr/kurlar/today.xml'),
    );

    if (response.statusCode == 200) {
      final document = XmlDocument.parse(response.body);
      final items = document.findAllElements('Currency');

      return items.map((node) {
        return CurrencyModel(
          name: node.findElements('Isim').first.innerText,
          code: node.getAttribute('CurrencyCode') ?? '',
          buying: node.findElements('ForexBuying').first.innerText,
          selling: node.findElements('ForexSelling').first.innerText,
        );
      }).toList();
    } else {
      throw Exception('Kurlar yüklenemedi');
    }
  }
}
