import 'package:bulmacacoz/enkisayolalgoritmasi.dart';
import 'package:flutter/material.dart';

class Arayuz extends StatefulWidget {
  const Arayuz({super.key});

  @override
  State<Arayuz> createState() => _ArayuzState();
}

class _ArayuzState extends State<Arayuz> {
  int satirsayisi = 12;
  int sutunsayisi = 25;

  int? baslangicIndex;
  int? hedefIndex;
  List<int> ziyaretEdilenler = [];
  List<int> yol = [];
  bool aramaTamamlandi = false;
  bool iptalEdildi = false;
  bool yukleniyor = false;

  Future<void> algoritmaCalistir() async {
    if (baslangicIndex == null || hedefIndex == null || aramaTamamlandi) return;

    setState(() {
      aramaTamamlandi = true;
      iptalEdildi = false;
      ziyaretEdilenler.clear();
      yukleniyor = true; // Yazı ve yükleme ekranı açılıyor
      yol.clear();
    });

    final arama = AStarSearch(sutunsayisi: 25, satirsayisi: 12);

    final sonucYol = await arama.hesapla(
      baslangic: baslangicIndex!,
      hedef: hedefIndex!,
      onZiyaretEdildi: (index) {
        ziyaretEdilenler.add(index);
      },
    );

    setState(() {
      yukleniyor = false;
    });

    setState(() {});

    for (var index in sonucYol) {
      if (iptalEdildi) break;
      setState(() {
        yol.add(index);
      });
      await Future.delayed(const Duration(milliseconds: 30));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "yenile",
            onPressed: () {
              setState(() {
                iptalEdildi = true;
                yukleniyor = false;
                baslangicIndex = null;
                hedefIndex = null;
                ziyaretEdilenler.clear();
                yol.clear();
                aramaTamamlandi = false;
              });
            },
            backgroundColor: Colors.purple,
            child: const Icon(Icons.refresh),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "oynat",
            onPressed: algoritmaCalistir,
            backgroundColor: (baslangicIndex != null && hedefIndex != null)
                ? Colors.purple
                : Colors.green,
            child: const Icon(Icons.play_arrow),
          ),
        ],
      ),
      body: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: satirsayisi * sutunsayisi,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 25,
                  mainAxisSpacing: 1,
                  crossAxisSpacing: 1,
                  childAspectRatio: 1.0,
                ),
                itemBuilder: (context, index) {
                  Color hucreRengi = Colors.white;

                  if (index == baslangicIndex) {
                    hucreRengi = Colors.green;
                  } else if (index == hedefIndex) {
                    hucreRengi = Colors.red;
                  } else if (yol.contains(index)) {
                    hucreRengi = Colors.yellow;
                  } else if (ziyaretEdilenler.contains(index)) {
                    hucreRengi = Colors.blue.shade100;
                  }

                  return GestureDetector(
                    onTap: () {
                      if (aramaTamamlandi) return;
                      setState(() {
                        if (baslangicIndex == null) {
                          baslangicIndex = index;
                        } else if (hedefIndex == null &&
                            index != baslangicIndex) {
                          hedefIndex = index;
                        }
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: hucreRengi,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: Colors.blue.shade200,
                          width: 0.5,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          if (yukleniyor)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(color: Colors.purple),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        "En Kısa Yol Hesaplanıyor...",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
