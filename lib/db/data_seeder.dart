import '../models/mobile_number_model.dart';
import '../models/recharge_model.dart';
import '../db/database_helper.dart';

class DataSeeder {
  static Future<void> seedData() async {
    final db = DatabaseHelper.instance;

    // Check if data exists
    final existing = await db.readAllMobileNumbers();
    if (existing.isNotEmpty) return;

    // Add Mobile Numbers
    final dad = await db.createMobileNumber(
      MobileNumberModel(
        name: 'Dad',
        number: '9876543210',
        operator: 'Jio',
        isFamily: true,
        relationship: 'Father',
      ),
    );

    final mom = await db.createMobileNumber(
      MobileNumberModel(
        name: 'Mom',
        number: '8765432109',
        operator: 'Airtel',
        isFamily: true,
        relationship: 'Mother',
      ),
    );

    final myself = await db.createMobileNumber(
      MobileNumberModel(
        name: 'My Primary',
        number: '7654321098',
        operator: 'Vi',
        isFamily: false,
        relationship: '',
      ),
    );

    // Add Recharges
    final now = DateTime.now();

    // Dad's recharge (Expiring soon)
    await db.createRecharge(
      RechargeModel(
        mobileId: dad.id!,
        amount: 299,
        planName: 'Monthly Unlimited',
        validityDays: 28,
        rechargeDate: now.subtract(const Duration(days: 25)),
        expiryDate: now.add(const Duration(days: 3)),
      ),
    );

    // Mom's recharge (Safe)
    await db.createRecharge(
      RechargeModel(
        mobileId: mom.id!,
        amount: 479,
        planName: '56 Days Unlimited',
        validityDays: 56,
        rechargeDate: now.subtract(const Duration(days: 10)),
        expiryDate: now.add(const Duration(days: 46)),
      ),
    );

    // My recharge (Expired)
    await db.createRecharge(
      RechargeModel(
        mobileId: myself.id!,
        amount: 199,
        planName: 'Data Pack',
        validityDays: 28,
        rechargeDate: now.subtract(const Duration(days: 30)),
        expiryDate: now.subtract(const Duration(days: 2)),
      ),
    );
  }
}
