import 'package:flutter/material.dart';

import 'medicine_cabinet_view.dart';
import 'lab_results_screen.dart';
import 'vaccines_screen.dart';
import 'doctor_center_view.dart';
import '../widgets/health_dropdown_menu.dart';

class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  HealthViewType _currentView = HealthViewType.medicine;

  void _switchView(HealthViewType type) {
    setState(() {
      _currentView = type;
    });
  }

  @override
  Widget build(BuildContext context) {
    switch (_currentView) {
      case HealthViewType.medicine:
        return MedicineCabinetView(onSwitchView: _switchView);
      case HealthViewType.lab:
        return LabResultsScreen(onSwitchView: _switchView);
      case HealthViewType.vaccine:
        return VaccinesScreen(onSwitchView: _switchView);
      case HealthViewType.doctor:
        return DoctorCenterView(onSwitchView: _switchView);
    }
  }
}

