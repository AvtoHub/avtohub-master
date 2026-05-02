import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/models/provider_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class ServiceIconWidget extends StatelessWidget {
  final ServiceType serviceType;
  final double size;
  final bool showLabel;

  const ServiceIconWidget({
    super.key,
    required this.serviceType,
    this.size = 40,
    this.showLabel = false,
  });

  static IconData iconFor(ServiceType type) {
    switch (type) {
      case ServiceType.towTruck:
        return Icons.fire_truck_rounded;
      case ServiceType.tireChange:
        return Icons.tire_repair_rounded;
      case ServiceType.batteryCharge:
        return Icons.battery_charging_full_rounded;
      case ServiceType.fuelDelivery:
        return Icons.local_gas_station_rounded;
      case ServiceType.emergencyRepair:
        return Icons.build_circle_rounded;
      case ServiceType.carDiagnostics:
        return Icons.search_rounded;
      case ServiceType.electricalRepair:
        return Icons.electrical_services_rounded;
      case ServiceType.suspensionRepair:
        return Icons.settings_rounded;
      case ServiceType.bodyWork:
        return Icons.car_repair_rounded;
      case ServiceType.oilChange:
        return Icons.opacity_rounded;
    }
  }

  static Color colorFor(ServiceType type) {
    switch (type) {
      case ServiceType.towTruck:
        return AppColors.towTruck;
      case ServiceType.tireChange:
        return AppColors.tireChange;
      case ServiceType.batteryCharge:
        return AppColors.batteryCharge;
      case ServiceType.fuelDelivery:
        return AppColors.fuelDelivery;
      case ServiceType.emergencyRepair:
        return AppColors.emergencyRepair;
      case ServiceType.carDiagnostics:
        return AppColors.carDiagnostics;
      case ServiceType.electricalRepair:
        return AppColors.electricalRepair;
      case ServiceType.suspensionRepair:
        return AppColors.suspensionRepair;
      case ServiceType.bodyWork:
        return AppColors.bodyWork;
      case ServiceType.oilChange:
        return AppColors.oilChange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = colorFor(serviceType);
    final icon = iconFor(serviceType);

    if (showLabel) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildIcon(color, icon),
          4.verticalSpace,
          Text(
            serviceType.label,
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      );
    }
    return _buildIcon(color, icon);
  }

  Widget _buildIcon(Color color, IconData icon) {
    return Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Icon(icon, color: color, size: (size * 0.55).r),
    );
  }
}
