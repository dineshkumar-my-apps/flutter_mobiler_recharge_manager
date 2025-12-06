import 'package:flutter/material.dart';
import '../models/mobile_number_model.dart';
import '../db/database_helper.dart';

class MobileNumberProvider extends ChangeNotifier {
  List<MobileNumberModel> _mobileNumbers = [];

  List<MobileNumberModel> get mobileNumbers => _mobileNumbers;

  List<MobileNumberModel> get myNumbers =>
      _mobileNumbers.where((m) => !m.isFamily).toList();

  List<MobileNumberModel> get familyNumbers =>
      _mobileNumbers.where((m) => m.isFamily).toList();

  Future<void> fetchMobileNumbers() async {
    _mobileNumbers = await DatabaseHelper.instance.readAllMobileNumbers();
    notifyListeners();
  }

  Future<void> addMobileNumber(MobileNumberModel mobileNumber) async {
    await DatabaseHelper.instance.createMobileNumber(mobileNumber);
    await fetchMobileNumbers();
  }

  Future<void> updateMobileNumber(MobileNumberModel mobileNumber) async {
    await DatabaseHelper.instance.updateMobileNumber(mobileNumber);
    await fetchMobileNumbers();
  }

  Future<void> deleteMobileNumber(int id) async {
    await DatabaseHelper.instance.deleteMobileNumber(id);
    await fetchMobileNumbers();
  }
}
