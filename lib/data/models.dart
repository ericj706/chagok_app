typedef Json = Map<String, dynamic>;

class LoginSession {
  const LoginSession(this.token, this.role, this.id);
  final String token;
  final String role;
  final int id;

  factory LoginSession.fromJson(Json json) => LoginSession(
    json['token'] as String,
    json['role'] as String,
    json['id'] as int,
  );
}

class MemberProfile {
  const MemberProfile(this.id, this.loginId, this.name, this.grade);
  final int id;
  final String loginId;
  final String name;
  final String grade;
  String get gradeLabel => grade == 'VIP' ? 'VIP' : '일반';

  factory MemberProfile.fromJson(Json json) => MemberProfile(
    json['memberId'] as int,
    json['loginId'] as String,
    json['name'] as String,
    json['grade'] as String,
  );
}

class VehicleInfo {
  const VehicleInfo(this.id, this.plate, this.size, this.type, this.seatId);
  final int id;
  final String plate;
  final String? size;
  final String type;
  final int? seatId;
  String get description => [
    if (size != null && size!.isNotEmpty) size!,
    type == 'EV' ? '전기차' : '일반 차량',
  ].join(' · ');

  factory VehicleInfo.fromJson(Json json) => VehicleInfo(
    json['vehicleId'] as int,
    json['plateNumber'] as String,
    json['vehicleSize'] as String?,
    json['vehicleType'] as String,
    json['seatId'] as int?,
  );
}

class BranchInfo {
  const BranchInfo(this.id, this.name, this.address, this.status);
  final int id;
  final String name;
  final String? address;
  final String status;
  bool get operating => status == 'OPERATING';

  factory BranchInfo.fromJson(Json json) => BranchInfo(
    json['branchId'] as int,
    json['name'] as String,
    json['address'] as String?,
    json['status'] as String,
  );
}

class FloorInfo {
  const FloorInfo(this.id, this.name, this.order, this.type, this.active);
  final int id;
  final String name;
  final int order;
  final String type;
  final bool active;

  factory FloorInfo.fromJson(Json json) => FloorInfo(
    json['floorId'] as int,
    json['floorName'] as String,
    json['floorOrder'] as int,
    json['floorType'] as String,
    json['active'] as bool,
  );
}

class ZoneInfo {
  const ZoneInfo(this.id, this.name, this.active);
  final int id;
  final String name;
  final bool active;

  factory ZoneInfo.fromJson(Json json) => ZoneInfo(
    json['zoneId'] as int,
    json['zoneName'] as String,
    json['active'] as bool,
  );
}

class SeatInfo {
  const SeatInfo(this.id, this.number, this.type, this.active, this.occupancy);
  final int id;
  final String number;
  final String type;
  final bool active;
  final String occupancy;
  String get statusLabel => !active
      ? '사용 중지'
      : switch (occupancy) {
          'EMPTY' => '빈자리',
          'OCCUPIED' => '주차 중',
          _ => '확인 중',
        };
  String get typeLabel => switch (type) {
    'VIP' => 'VIP',
    'EV' => '전기차',
    'DISABLED' => '장애인',
    _ => '일반',
  };

  factory SeatInfo.fromJson(Json json) => SeatInfo(
    json['seatId'] as int,
    json['seatNo'] as String,
    json['seatType'] as String,
    json['active'] as bool,
    json['occupancyStatus'] as String,
  );
}

class ZoneParking {
  const ZoneParking(this.zone, this.seats, {required this.operating});
  final ZoneInfo zone;
  final List<SeatInfo> seats;
  final bool operating;
  bool get available => operating && zone.active;
  int get emptyCount => available
      ? seats.where((s) => s.active && s.occupancy == 'EMPTY').length
      : 0;
}

class FloorParking {
  const FloorParking(this.floor, this.zones);
  final FloorInfo floor;
  final List<ZoneParking> zones;
  int get emptyCount => zones.fold(0, (sum, z) => sum + z.emptyCount);
}

class BranchParking {
  const BranchParking(this.branch, this.floors, this.remainingSeats);
  final BranchInfo branch;
  final List<FloorParking> floors;
  final int remainingSeats;

  CarLocation? locate(int seatId) {
    for (final floor in floors) {
      for (final zone in floor.zones) {
        for (final seat in zone.seats) {
          if (seat.id == seatId) return CarLocation(this, floor, zone, seat);
        }
      }
    }
    return null;
  }
}

class CarLocation {
  const CarLocation(this.parking, this.floor, this.zone, this.seat);
  final BranchParking parking;
  final FloorParking floor;
  final ZoneParking zone;
  final SeatInfo seat;
  String get label =>
      '${parking.branch.name} · ${floor.floor.name} · ${zone.zone.name}구역 · ${seat.number}';
}
