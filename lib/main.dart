import 'package:flutter/material.dart';
import 'package:xml/xml.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CurrencyScreen(),
    ),
  );
}

// 1. Veri Modeli
class CurrencyModel {
  final String code;
  final String buying;
  final String selling;
  final String name;

  CurrencyModel({
    required this.code,
    required this.buying,
    required this.selling,
    required this.name,
  });
}

// 2. Görsel Arayüz
class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  // TCMB'den veri çekme fonksiyonu
  Future<List<CurrencyModel>> fetchCurrencies() async {
    // Web'de CORS sorunu yaşanırsa terminalden özel komutla çalıştırın.
    final response = await http.get(
      Uri.parse('https://www.tcmb.gov.tr/kurlar/today.xml'),
    );

    if (response.statusCode == 200) {
      final document = XmlDocument.parse(response.body);
      final items = document.findAllElements('Currency');
      print(items);
      return items
          .where((node) => node.getAttribute('CurrencyCode') != null)
          .map((node) {
            return CurrencyModel(
              code: node.getAttribute('CurrencyCode') ?? '',
              name: node.findElements('Isim').first.innerText,
              buying: node.findElements('ForexBuying').first.innerText,
              selling: node.findElements('ForexSelling').first.innerText,
            );
          })
          .toList();
    } else {
      throw Exception('Kurlar yüklenemedi');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        title: const Text(
          "TCMB CANLI KURLAR",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.blueAccent,
        elevation: 5,
        centerTitle: true,
      ),
      body: FutureBuilder<List<CurrencyModel>>(
        future: fetchCurrencies(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  "Hata: Veri çekilemedi.\n\nWeb kullanıyorsanız CORS engelini kaldırmak için uygulamayı şu komutla başlatın:\nflutter run -d chrome --web-browser-flag \"--disable-web-security\"",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.red[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }

          final kurlar = snapshot.data!;

          return Padding(
            padding: const EdgeInsets.all(10.0),
            child: GridView.builder(
              // Yan yana 3 kutu düzeni
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, // 3 Sütun
                crossAxisSpacing: 10, // Yatay boşluk
                mainAxisSpacing: 10, // Dikey boşluk
                childAspectRatio: 0.8, // Kutuların boy/en oranı
              ),
              itemCount: kurlar.length,
              itemBuilder: (context, index) {
                final kur = kurlar[index];
                return _buildCurrencyCard(kur);
              },
            ),
          );
        },
      ),
    );
  }

  // Her bir döviz kutusunun tasarımı
  Widget _buildCurrencyCard(CurrencyModel kur) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.blueAccent.withOpacity(0.1)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Döviz Kodu (USD, EUR vb.)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.blueAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              kur.code,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blueAccent,
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Alış Bilgisi
          const Text(
            "ALIŞ",
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            kur.buying,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          const Divider(indent: 20, endIndent: 20),
          // Satış Bilgisi
          const Text(
            "SATIŞ",
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            kur.selling,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.redAccent,
            ),
          ),
        ],
      ),
    );
  }
}
