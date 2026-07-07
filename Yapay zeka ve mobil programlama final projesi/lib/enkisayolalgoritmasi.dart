import 'dart:async';

import 'package:bulmacacoz/node.dart';

class AStarSearch {
  final int sutunsayisi;
  final int satirsayisi;

  AStarSearch({required this.sutunsayisi, required this.satirsayisi});

  Future<List<int>> hesapla({
    required int baslangic,
    required int hedef,
    required Function(int) onZiyaretEdildi, // Arayüzü güncellemek için callback
  }) async {
    List<Node> openList = [];
    Set<int> closedList = {};
    Map<int, Node> tumNodelar = {};

    Node startNode = Node(
      baslangic % sutunsayisi,
      baslangic ~/ sutunsayisi,
      baslangic,
    );
    Node targetNode = Node(hedef % sutunsayisi, hedef ~/ sutunsayisi, hedef);

    openList.add(startNode);
    tumNodelar[baslangic] = startNode;

    while (openList.isNotEmpty) {
      Node current = openList.reduce((a, b) => a.f < b.f ? a : b);

      if (current.index == hedef) {
        return _yoluOlustur(current, baslangic, hedef);
      }

      openList.remove(current);
      closedList.add(current.index);

      if (current.index != baslangic) {
        onZiyaretEdildi(current.index);
        await Future.delayed(const Duration(milliseconds: 10));
      }

      // Komşu kontrolü (Sağ, Sol, Üst, Alt)
      for (var pos in [
        [0, 1],
        [0, -1],
        [1, 0],
        [-1, 0],
      ]) {
        int nx = current.x + pos[0];
        int ny = current.y + pos[1];
        int nIdx = ny * sutunsayisi + nx;

        if (nx >= 0 &&
            nx < sutunsayisi &&
            ny >= 0 &&
            ny < satirsayisi &&
            !closedList.contains(nIdx)) {
          int yeniG = current.g + 1;
          Node neighbor = tumNodelar[nIdx] ??= Node(nx, ny, nIdx);

          if (yeniG < neighbor.g || !openList.contains(neighbor)) {
            neighbor.g = yeniG;
            neighbor.h = (nx - targetNode.x).abs() + (ny - targetNode.y).abs();
            neighbor.parent = current;
            if (!openList.contains(neighbor)) openList.add(neighbor);
          }
        }
      }
    }
    return [];
  }

  List<int> _yoluOlustur(Node? sonNode, int start, int end) {
    List<int> yol = [];
    Node? gecici = sonNode;
    while (gecici != null) {
      if (gecici.index != start && gecici.index != end) {
        yol.add(gecici.index);
      }
      gecici = gecici.parent;
    }
    return yol.reversed.toList();
  }
}
