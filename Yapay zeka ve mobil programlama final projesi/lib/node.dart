class Node {
  final int x, y, index;
  int g = 0; // Başlangıçtan uzaklık
  int h = 0; // Hedefe tahmini uzaklık
  Node? parent; // Yolu geri takip etmek için

  Node(this.x, this.y, this.index);

  int get f => g + h; // Toplam maliyet
}
