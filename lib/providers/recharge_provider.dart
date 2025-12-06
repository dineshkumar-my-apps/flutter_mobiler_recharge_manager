import 'package:flutter/material.dart';
import '../models/recharge_model.dart';
import '../db/database_helper.dart';
import '../services/notification_service.dart';

class RechargeProvider extends ChangeNotifier {
  List<RechargeModel> _recharges = [];
  Map<int, RechargeModel> _latestRecharges = {};

  List<RechargeModel> get recharges => _recharges;
  Map<int, RechargeModel> get latestRecharges => _latestRecharges;

  Future<void> fetchRecharges() async {
    _recharges = await DatabaseHelper.instance.readAllRecharges();
    notifyListeners();
  }

  Future<void> fetchRechargesForMobile(int mobileId) async {
    // This might be used for specific history view, but for now we fetch all or filter locally if needed
    // Or we can just update the main list.
    // Let's keep it simple and just refresh all for now or add specific method if needed.
    // Actually, let's just fetch all to calculate totals easily.
    await fetchRecharges();
  }

  Future<void> addRecharge(RechargeModel recharge) async {
    await DatabaseHelper.instance.createRecharge(recharge);
    await fetchRecharges();
    await fetchLatestRecharge(recharge.mobileId);

    // Schedule Notification
    // We need the mobile name for the notification
    final mobile = await DatabaseHelper.instance.readMobileNumber(
      recharge.mobileId,
    );
    await NotificationService().scheduleRechargeReminder(
      recharge.id!, // Use recharge ID as notification ID
      mobile.name,
      recharge.expiryDate,
    );
  }

  Future<void> fetchLatestRecharge(int mobileId) async {
    final latest = await DatabaseHelper.instance.getLatestRecharge(mobileId);
    if (latest != null) {
      _latestRecharges[mobileId] = latest;
      notifyListeners();
    }
  }

  Future<void> loadAllLatestRecharges(List<int> mobileIds) async {
    for (var id in mobileIds) {
      await fetchLatestRecharge(id);
    }
  }

  double getTotalExpense() {
    return _recharges.fold(0.0, (sum, item) => sum + item.amount);
  }

  double getExpenseForMobile(int mobileId) {
    return _recharges
        .where((r) => r.mobileId == mobileId)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  Future<void> updateRecharge(RechargeModel recharge) async {
    await DatabaseHelper.instance.updateRecharge(recharge);
    await fetchRecharges();
    await fetchLatestRecharge(recharge.mobileId);
  }

  Future<void> deleteRecharge(int id, int mobileId) async {
    await DatabaseHelper.instance.deleteRecharge(id);
    await fetchRecharges();
    await fetchLatestRecharge(mobileId);
  }

  Future<void> deleteAllRecharge(int mobileId) async {
    await DatabaseHelper.instance.deleteAllRecharge(mobileId);
    await fetchRecharges();
  }

  // Filter state
  int? _filterMobileId;
  String? _filterOperator;

  int? get filterMobileId => _filterMobileId;
  String? get filterOperator => _filterOperator;

  void setMobileFilter(int? mobileId) {
    _filterMobileId = mobileId;
    notifyListeners();
  }

  void setOperatorFilter(String? operator) {
    _filterOperator = operator;
    notifyListeners();
  }

  void clearFilters() {
    _filterMobileId = null;
    _filterOperator = null;
    notifyListeners();
  }

  List<RechargeModel> getFilteredRecharges() {
    var filtered = _recharges;

    if (_filterMobileId != null) {
      filtered = filtered.where((r) => r.mobileId == _filterMobileId).toList();
    }

    if (_filterOperator != null) {
      // We need to filter by operator, which requires mobile number lookup
      // This will be handled in the UI layer
    }

    return filtered;
  }

  Future<Map<String, double>> getMonthlyExpenses() async {
    return await DatabaseHelper.instance.getMonthlyExpenses();
  }
}
