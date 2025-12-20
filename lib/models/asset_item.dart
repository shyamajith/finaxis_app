class AssetItem {
  final String id;
  final String name;
  final String iconPath;
  final double price;
  final double changePct;
  final List<double> mockSeries;

  AssetItem({
    required this.id,
    required this.name,
    required this.iconPath,
    required this.price,
    required this.changePct,
    required this.mockSeries,
  });
}
