class DeviceItem {
  final String id;
  final String name;
  final String? description;
  final bool isConnected;
  final String? lastSyncTime;

  DeviceItem({
    required this.id,
    required this.name,
    this.description,
    required this.isConnected,
    this.lastSyncTime,
  });
}
