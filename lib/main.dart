import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AccFlowDzRootApp());
}

const List<String> kAlgeriaWilayas = [
  '01 - أدرار', '02 - الشلف', '03 - الأغواط', '04 - أم البواقي', '05 - باتنة',
  '06 - بجاية', '07 - بسكرة', '08 - بشار', '09 - البليدة', '10 - البويرة',
  '11 - تمنراست', '12 - تبسة', '13 - تلمسان', '14 - تيارت', '15 - تيزي وزو',
  '16 - الجزائر', '17 - الجلفة', '18 - جيجل', '19 - سطيف', '20 - سعيدة',
  '21 - سكيكدة', '22 - سيدي بلعباس', '23 - عنابة', '24 - قالمة', '25 - قسنطينة',
  '26 - المدية', '27 - مستغانم', '28 - المسيلة', '29 - معسكر', '30 - ورقلة',
  '31 - وهران', '32 - البيض', '33 - إليزي', '34 - برج بوعريريج', '35 - بومرداس',
  '36 - الطارف', '37 - تندوف', '38 - تيسمسيلت', '39 - الوادي', '40 - خنشلة',
  '41 - سوق أهراس', '42 - تيبازة', '43 - ميلة', '44 - عين الدفلى', '45 - النعامة',
  '46 - عين تموشنت', '47 - غرداية', '48 - غليزان', '49 - تيميمون', '50 - برج باجي مختار',
  '51 - أولاد جلال', '52 - بني عباس', '53 - إن صالح', '54 - إن قزام', '55 - تقرت',
  '56 - جانت', '57 - المغير', '58 - المنيعة',
];

class AccFlowDzRootApp extends StatefulWidget {
  const AccFlowDzRootApp({super.key});

  @override
  State<AccFlowDzRootApp> createState() => _AccFlowDzRootAppState();
}

class _AccFlowDzRootAppState extends State<AccFlowDzRootApp> {
  bool _darkMode = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AccFlow DZ',
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF10B981),
          brightness: Brightness.dark,
        ),
      ),
      theme: ThemeData.light(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF059669),
          brightness: Brightness.light,
        ),
      ),
      home: AccFlowMasterShell(
        isDark: _darkMode,
        onToggleTheme: () => setState(() => _darkMode = !_darkMode),
      ),
    );
  }
}
enum DeptRoleType {
  equityOnly,          // ملكية / أسهم فقط (مؤسس، مستثمر)
  executiveAndProfit,  // قيادة ونسبة أرباح (مدير تنفيذي، نائب مدير)
  salesAndPricing,     // مبيعات وتسعير وتحصيل (مدير قسم مبيعات)
  marketingGrowth,     // تسويق ونمو وعروض (رئيس قسم تسويق)
  opsAndSuppliers,     // عمليات وموردون وتأهيل (موظف عمليات / متدرب)
  commissionBasic,     // عمولة مبدئية / موظف عادي
}

class CompanyDepartment {
  final String id;
  final String name;
  final String shortLabel;
  final String mission;
  final String conflictGuardRule;
  final bool requiresWeeklyReportToStrategy;

  const CompanyDepartment({
    required this.id,
    required this.name,
    required this.shortLabel,
    required this.mission,
    required this.conflictGuardRule,
    this.requiresWeeklyReportToStrategy = true,
  });
}

const List<CompanyDepartment> kCompanyDepartments = [
  CompanyDepartment(
    id: 'dept_strategy',
    name: 'مكتب التخطيط الاستراتيجي والمالي',
    shortLabel: 'التخطيط المالي',
    mission: 'عقل الشركة: التخطيط الشامل، صناعة القرارات الكبرى، اعتماد الكشوف والعمولات، وتأهيل القيادات العليا.',
    conflictGuardRule: 'يأخذ نصيبه من صافي الربح المحصّل بعد المصاريف والديون والاحتياطي، ولا يأخذ عمولة مبيعات تلقائية إلا بصفقة مباشرة موثقة.',
    requiresWeeklyReportToStrategy: false,
  ),
  CompanyDepartment(
    id: 'dept_sales',
    name: 'قسم المبيعات والتأكيد والتحصيل والتسعير',
    shortLabel: 'المبيعات والتسعير',
    mission: 'حساب سعر المنتج وتحديد العمولة المعقولة، ضبط المبيعات والمصاريف والأرباح، التأكيد، المتابعة، والتحصيل.',
    conflictGuardRule: 'العمولة معلّقة عند التأكيد، وتُصرف فقط بعد تحوّل الطرد إلى (مسلم) وبقاء هامش الربح موجباً وفق سقف المنتج.',
  ),
  CompanyDepartment(
    id: 'dept_marketing',
    name: 'قسم التسويق والنمو والعروض',
    shortLabel: 'التسويق والنمو',
    mission: 'إدارة الحسابات والإعلانات، الباكات والكوبونات والتقييمات، وجلب زبائن ذوي جودة عالية.',
    conflictGuardRule: 'يُقيَّم بصافي الربح المحصّل وجودة التسليم لكل قناة، ولا يأخذ عمولة إضافية على حملات ممولة من ميزانية الشركة ما لم يُتفق صراحة.',
  ),
  CompanyDepartment(
    id: 'dept_ops',
    name: 'قسم العمليات والموردين والتأهيل',
    shortLabel: 'العمليات والموردين',
    mission: 'تتبع الموردين وإحصاء أفضل العروض، إدارة المخزون والتجهيز، وتنفيذ المهام الاختبارية لقياس القدرة والترقية.',
    conflictGuardRule: 'ينفّذ المهام المعتمدة ويتابع الموردين والعروض دون صلاحية تعديل النسب أو سحب الأرباح، ويُرقَّى بناءً على نتائج المهام والالتزام.',
  ),
];

const Map<String, List<String>> kDepartmentTitles = {
  'dept_strategy': ['مؤسس شركة', 'مستثمر', 'مدير تنفيذي', 'نائب مدير تنفيذي', 'مخطط استراتيجي ومالي'],
  'dept_sales': ['مدير قسم مبيعات', 'مسؤول تسعير وتحصيل', 'موظف بالعمولة مبدئي'],
  'dept_marketing': ['رئيس قسم تسويق', 'مسؤول إعلانات وحسابات', 'موظف بالعمولة مبدئي'],
  'dept_ops': ['مسؤول موردين وعروض', 'موظف عادي في شركة', 'متدرب تحت التقييم'],
};
class ProductItem {
  String sku;
  String name;
  String supplierName;
  double wholesaleCost;
  double sellPrice;
  double maxFairCommission;
  int stockQty;
  int daysWithoutSale;

  ProductItem({
    required this.sku,
    required this.name,
    required this.supplierName,
    required this.wholesaleCost,
    required this.sellPrice,
    required this.maxFairCommission,
    required this.stockQty,
    this.daysWithoutSale = 0,
  });

  double get safeUnitProfit => sellPrice - wholesaleCost - maxFairCommission;

  Map<String, dynamic> toJson() => {
        'sku': sku,
        'name': name,
        'supplierName': supplierName,
        'wholesaleCost': wholesaleCost,
        'sellPrice': sellPrice,
        'maxFairCommission': maxFairCommission,
        'stockQty': stockQty,
        'daysWithoutSale': daysWithoutSale,
      };

  factory ProductItem.fromJson(Map<String, dynamic> j) => ProductItem(
        sku: j['sku'] ?? '',
        name: j['name'] ?? '',
        supplierName: j['supplierName'] ?? 'مورد محلي',
        wholesaleCost: (j['wholesaleCost'] ?? 0).toDouble(),
        sellPrice: (j['sellPrice'] ?? 0).toDouble(),
        maxFairCommission: (j['maxFairCommission'] ?? 0).toDouble(),
        stockQty: (j['stockQty'] ?? 0).toInt(),
        daysWithoutSale: (j['daysWithoutSale'] ?? 0).toInt(),
      );
}

class OrderItem {
  final String id;
  String customerName;
  String wilaya;
  String channel;
  String productSku;
  String productName;
  int qty;
  double unitPrice;
  double unitCost;
  double commissionAmount;
  String assignedPartnerId;
  String trackingCode;
  String status; // مؤكد | مسلم | مرتجع

  OrderItem({
    required this.id,
    required this.customerName,
    required this.wilaya,
    required this.channel,
    required this.productSku,
    required this.productName,
    required this.qty,
    required this.unitPrice,
    required this.unitCost,
    required this.commissionAmount,
    required this.assignedPartnerId,
    this.trackingCode = '',
    this.status = 'مؤكد',
  });

  double get netProfit => (unitPrice - unitCost) * qty - commissionAmount;

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerName': customerName,
        'wilaya': wilaya,
        'channel': channel,
        'productSku': productSku,
        'productName': productName,
        'qty': qty,
        'unitPrice': unitPrice,
        'unitCost': unitCost,
        'commissionAmount': commissionAmount,
        'assignedPartnerId': assignedPartnerId,
        'trackingCode': trackingCode,
        'status': status,
      };

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
        id: j['id'] ?? '',
        customerName: j['customerName'] ?? '',
        wilaya: j['wilaya'] ?? '27 - مستغانم',
        channel: j['channel'] ?? 'فيسبوك',
        productSku: j['productSku'] ?? '',
        productName: j['productName'] ?? '',
        qty: (j['qty'] ?? 1).toInt(),
        unitPrice: (j['unitPrice'] ?? 0).toDouble(),
        unitCost: (j['unitCost'] ?? 0).toDouble(),
        commissionAmount: (j['commissionAmount'] ?? 0).toDouble(),
        assignedPartnerId: j['assignedPartnerId'] ?? '',
        trackingCode: j['trackingCode'] ?? '',
        status: j['status'] ?? 'مؤكد',
      );
}

class DebtItem {
  final String id;
  String partyName;
  String type; // مورد | زبون
  double remainingAmount;
  String note;

  DebtItem({
    required this.id,
    required this.partyName,
    required this.type,
    required this.remainingAmount,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'partyName': partyName,
        'type': type,
        'remainingAmount': remainingAmount,
        'note': note,
      };

  factory DebtItem.fromJson(Map<String, dynamic> j) => DebtItem(
        id: j['id'] ?? '',
        partyName: j['partyName'] ?? '',
        type: j['type'] ?? 'مورد',
        remainingAmount: (j['remainingAmount'] ?? 0).toDouble(),
        note: j['note'] ?? '',
      );
}

class ScopedPartner {
  final String id;
  String name;
  String departmentId;
  String title;
  DeptRoleType roleType;
  double profitSharePercent;
  bool allowExtraSalesCommission;
  double pendingCommission;
  double earnedCommission;
  double forfeitedCommission;

  ScopedPartner({
    required this.id,
    required this.name,
    required this.departmentId,
    required this.title,
    required this.roleType,
    this.profitSharePercent = 0,
    this.allowExtraSalesCommission = false,
    this.pendingCommission = 0,
    this.earnedCommission = 0,
    this.forfeitedCommission = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'departmentId': departmentId,
        'title': title,
        'roleType': roleType.index,
        'profitSharePercent': profitSharePercent,
        'allowExtraSalesCommission': allowExtraSalesCommission,
        'pendingCommission': pendingCommission,
        'earnedCommission': earnedCommission,
        'forfeitedCommission': forfeitedCommission,
      };

  factory ScopedPartner.fromJson(Map<String, dynamic> j) => ScopedPartner(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        departmentId: j['departmentId'] ?? 'dept_ops',
        title: j['title'] ?? 'موظف عادي في شركة',
        roleType: DeptRoleType.values[(j['roleType'] ?? 5).clamp(0, DeptRoleType.values.length - 1)],
        profitSharePercent: (j['profitSharePercent'] ?? 0).toDouble(),
        allowExtraSalesCommission: j['allowExtraSalesCommission'] ?? false,
        pendingCommission: (j['pendingCommission'] ?? 0).toDouble(),
        earnedCommission: (j['earnedCommission'] ?? 0).toDouble(),
        forfeitedCommission: (j['forfeitedCommission'] ?? 0).toDouble(),
      );
}

class WeeklyDeptReport {
  final String id;
  final String departmentId;
  final String departmentName;
  final String submittedBy;
  final String achievements;
  final String mainProblem;
  final String immediateAction;
  final String neededDecisionFromStrategy;
  final String weekDate;
  bool approvedByStrategy;

  WeeklyDeptReport({
    required this.id,
    required this.departmentId,
    required this.departmentName,
    required this.submittedBy,
    required this.achievements,
    required this.mainProblem,
    required this.immediateAction,
    required this.neededDecisionFromStrategy,
    required this.weekDate,
    this.approvedByStrategy = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'departmentId': departmentId,
        'departmentName': departmentName,
        'submittedBy': submittedBy,
        'achievements': achievements,
        'mainProblem': mainProblem,
        'immediateAction': immediateAction,
        'neededDecisionFromStrategy': neededDecisionFromStrategy,
        'weekDate': weekDate,
        'approvedByStrategy': approvedByStrategy,
      };

  factory WeeklyDeptReport.fromJson(Map<String, dynamic> j) => WeeklyDeptReport(
        id: j['id'] ?? '',
        departmentId: j['departmentId'] ?? 'dept_sales',
        departmentName: j['departmentName'] ?? '',
        submittedBy: j['submittedBy'] ?? '',
        achievements: j['achievements'] ?? '',
        mainProblem: j['mainProblem'] ?? '',
        immediateAction: j['immediateAction'] ?? '',
        neededDecisionFromStrategy: j['neededDecisionFromStrategy'] ?? '',
        weekDate: j['weekDate'] ?? '',
        approvedByStrategy: j['approvedByStrategy'] ?? false,
      );
}
class GovernanceEngine {
  static double calculateFairCommission({
    required double wholesaleCost,
    required double packagingCost,
    required double shippingBuffer,
    required double sellPrice,
    required double fairPercentOfMargin,
  }) {
    final totalCost = wholesaleCost + packagingCost + shippingBuffer;
    final margin = sellPrice - totalCost;
    if (margin <= 0) return 0;
    final pct = fairPercentOfMargin.clamp(5, 40);
    return (margin * (pct / 100.0)).roundToDouble();
  }

  static String? validateCommission({
    required ScopedPartner? partner,
    required double requestedCommission,
    required double productFairCommission,
    required bool directPersonalDeal,
  }) {
    if (partner == null || requestedCommission <= 0) return null;
    if ((partner.roleType == DeptRoleType.equityOnly || partner.roleType == DeptRoleType.executiveAndProfit) &&
        !partner.allowExtraSalesCommission &&
        !directPersonalDeal) {
      return 'تضارب مصالح: صفة (${partner.title}) مرتبطة بالملكية/القيادة ولا تأخذ عمولة مبيعات تلقائية إلا في صفقة مباشرة معتمدة.';
    }
    if (productFairCommission > 0 && requestedCommission > productFairCommission) {
      return 'العمولة (${requestedCommission.toStringAsFixed(0)} دج) أعلى من العمولة المعقولة (${productFairCommission.toStringAsFixed(0)} دج).';
    }
    return null;
  }

  static void applyStatusTransition({
    required ScopedPartner? partner,
    required String oldStatus,
    required String newStatus,
    required double commission,
  }) {
    if (partner == null || commission <= 0 || oldStatus == newStatus) return;
    if (oldStatus == 'مؤكد') {
      partner.pendingCommission = (partner.pendingCommission - commission).clamp(0, double.infinity);
    } else if (oldStatus == 'مسلم') {
      partner.earnedCommission = (partner.earnedCommission - commission).clamp(0, double.infinity);
    } else if (oldStatus == 'مرتجع') {
      partner.forfeitedCommission = (partner.forfeitedCommission - commission).clamp(0, double.infinity);
    }

    if (newStatus == 'مؤكد') {
      partner.pendingCommission += commission;
    } else if (newStatus == 'مسلم') {
      partner.earnedCommission += commission;
    } else if (newStatus == 'مرتجع') {
      partner.forfeitedCommission += commission;
    }
  }
}
class AccFlowMasterShell extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;

  const AccFlowMasterShell({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  @override
  State<AccFlowMasterShell> createState() => _AccFlowMasterShellState();
}

class _AccFlowMasterShellState extends State<AccFlowMasterShell> {
  static const String _storageKey = 'accflow_dz_v14_state';

  int _tabIndex = 0;
  double _monthlyGoal = 150000;
  double _adsSpend = 0;
  double _otherExpenses = 0;
  double _reservePercent = 10;

  List<ProductItem> _products = [];
  List<OrderItem> _orders = [];
  List<DebtItem> _debts = [];
  List<ScopedPartner> _partners = [];
  List<WeeklyDeptReport> _reports = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      _seedDefaults();
      await _saveData();
      return;
    }
    try {
      final map = Map<String, dynamic>.from(jsonDecode(raw));
      setState(() {
        _monthlyGoal = (map['monthlyGoal'] ?? 150000).toDouble();
        _adsSpend = (map['adsSpend'] ?? 0).toDouble();
        _otherExpenses = (map['otherExpenses'] ?? 0).toDouble();
        _reservePercent = (map['reservePercent'] ?? 10).toDouble();
        _products = ((map['products'] ?? []) as List).map((e) => ProductItem.fromJson(Map<String, dynamic>.from(e))).toList();
        _orders = ((map['orders'] ?? []) as List).map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e))).toList();
        _debts = ((map['debts'] ?? []) as List).map((e) => DebtItem.fromJson(Map<String, dynamic>.from(e))).toList();
        _partners = ((map['partners'] ?? []) as List).map((e) => ScopedPartner.fromJson(Map<String, dynamic>.from(e))).toList();
        _reports = ((map['reports'] ?? []) as List).map((e) => WeeklyDeptReport.fromJson(Map<String, dynamic>.from(e))).toList();
      });
    } catch (_) {
      _seedDefaults();
    }
  }

  void _seedDefaults() {
    _products = [
      ProductItem(
        sku: 'CHG-30W',
        name: 'شاحن سريع 30W',
        supplierName: 'مورد مستغانم - عرض الجملة',
        wholesaleCost: 1100,
        sellPrice: 2200,
        maxFairCommission: 150,
        stockQty: 20,
      ),
      ProductItem(
        sku: 'TWS-PRO',
        name: 'سماعات لاسلكية',
        supplierName: 'مورد وهران',
        wholesaleCost: 1650,
        sellPrice: 3200,
        maxFairCommission: 220,
        stockQty: 12,
      ),
    ];
    _partners = [
      ScopedPartner(
        id: 'p_founder',
        name: 'عزالدين',
        departmentId: 'dept_strategy',
        title: 'مؤسس شركة',
        roleType: DeptRoleType.equityOnly,
        profitSharePercent: 60,
        allowExtraSalesCommission: false,
      ),
      ScopedPartner(
        id: 'p_sales',
        name: 'صلاح',
        departmentId: 'dept_sales',
        title: 'مدير قسم مبيعات',
        roleType: DeptRoleType.salesAndPricing,
        profitSharePercent: 40,
        allowExtraSalesCommission: true,
      ),
    ];
    _orders = [
      OrderItem(
        id: 'ORD-101',
        customerName: 'زبون مستغانم',
        wilaya: '27 - مستغانم',
        channel: 'فيسبوك',
        productSku: 'CHG-30W',
        productName: 'شاحن سريع 30W',
        qty: 1,
        unitPrice: 2200,
        unitCost: 1100,
        commissionAmount: 150,
        assignedPartnerId: 'p_sales',
        trackingCode: 'ZR-9012',
        status: 'مسلم',
      ),
    ];
    _partners[1].earnedCommission = 150;
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode({
        'monthlyGoal': _monthlyGoal,
        'adsSpend': _adsSpend,
        'otherExpenses': _otherExpenses,
        'reservePercent': _reservePercent,
        'products': _products.map((e) => e.toJson()).toList(),
        'orders': _orders.map((e) => e.toJson()).toList(),
        'debts': _debts.map((e) => e.toJson()).toList(),
        'partners': _partners.map((e) => e.toJson()).toList(),
        'reports': _reports.map((e) => e.toJson()).toList(),
      }),
    );
  }

  double get _deliveredProfitAfterCosts {
    double sum = 0;
    for (final o in _orders) {
      if (o.status == 'مسلم') sum += o.netProfit;
    }
    return sum - _adsSpend - _otherExpenses;
  }

  double get _pendingOrderProfit {
    double sum = 0;
    for (final o in _orders) {
      if (o.status == 'مؤكد') sum += o.netProfit;
    }
    return sum;
  }

  double get _returnedLoss {
    double sum = 0;
    for (final o in _orders) {
      if (o.status == 'مرتجع') sum += (o.unitCost * o.qty);
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildDashboardPage(),
      _buildInventoryPage(),
      _buildOrdersPage(),
      _buildDebtsPage(),
      _buildDepartmentsPage(),
      _buildStrategyAndPricingPage(),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('AccFlow DZ', style: TextStyle(fontWeight: FontWeight.w900)),
          actions: [
            IconButton(
              onPressed: widget.onToggleTheme,
              icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            ),
          ],
        ),
        body: pages[_tabIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: (i) => setState(() => _tabIndex = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.dashboard), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.inventory_2), label: 'المخزون'),
            NavigationDestination(icon: Icon(Icons.local_shipping), label: 'الطلبيات'),
            NavigationDestination(icon: Icon(Icons.account_balance_wallet), label: 'الديون'),
            NavigationDestination(icon: Icon(Icons.groups), label: 'الأقسام'),
            NavigationDestination(icon: Icon(Icons.analytics), label: 'التخطيط'),
          ],
        ),
      ),
    );
  }
    Widget _buildDashboardPage() {
    final net = _deliveredProfitAfterCosts;
    final reserveAmt = net > 0 ? net * (_reservePercent / 100.0) : 0.0;
    final distributableProfit = (net - reserveAmt) > 0 ? (net - reserveAmt) : 0.0;
    final goalRatio = _monthlyGoal > 0 ? (distributableProfit / _monthlyGoal).clamp(0.0, 1.0) : 0.0;

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('الربح الصافي المحصّل بعد المصاريف', style: TextStyle(fontSize: 12)),
                Text('${net.toStringAsFixed(0)} دج', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF10B981))),
                const SizedBox(height: 6),
                Text('الاحتياطي (${_reservePercent.toStringAsFixed(0)}%): ${reserveAmt.toStringAsFixed(0)} دج | القابل للتوزيع: ${distributableProfit.toStringAsFixed(0)} دج', style: const TextStyle(fontSize: 11.5)),
                Text('ربح معلّق (مؤكد): ${_pendingOrderProfit.toStringAsFixed(0)} دج | خسائر مرتجعات: ${_returnedLoss.toStringAsFixed(0)} دج', style: const TextStyle(fontSize: 11.5, color: Colors.amber)),
                const SizedBox(height: 10),
                LinearProgressIndicator(value: goalRatio),
                const SizedBox(height: 4),
                Text('الهدف الشهري: ${_monthlyGoal.toStringAsFixed(0)} دج (${(goalRatio * 100).toStringAsFixed(0)}%)', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue: _adsSpend.toStringAsFixed(0),
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'مصاريف الإعلانات', isDense: true),
                        onChanged: (v) {
                          setState(() => _adsSpend = double.tryParse(v) ?? 0);
                          _saveData();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        initialValue: _otherExpenses.toStringAsFixed(0),
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'مصاريف أخرى', isDense: true),
                        onChanged: (v) {
                          setState(() => _otherExpenses = double.tryParse(v) ?? 0);
                          _saveData();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text('حصص الأرباح والعمولات حسب الشركاء', style: TextStyle(fontWeight: FontWeight.w900)),
        ..._partners.map((p) {
          final share = distributableProfit * (p.profitSharePercent / 100.0);
          return Card(
            child: ListTile(
              title: Text('${p.name} • ${p.title}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
              subtitle: Text('نسبة الربح: ${p.profitSharePercent.toStringAsFixed(0)}% | عمولة مسلمة: ${p.earnedCommission.toStringAsFixed(0)} دج | معلّقة: ${p.pendingCommission.toStringAsFixed(0)} دج', style: const TextStyle(fontSize: 11)),
              trailing: Text('${share.toStringAsFixed(0)} دج', style: const TextStyle(fontWeight: FontWeight.w900)),
            ),
          );
        }),
      ],
    );
  }
    Widget _buildInventoryPage() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        ElevatedButton.icon(
          onPressed: _openAddProductDialog,
          icon: const Icon(Icons.add),
          label: const Text('إضافة منتج / مورد / عرض'),
        ),
        const SizedBox(height: 10),
        ..._products.map((p) {
          final isLow = p.stockQty <= 5;
          final isStagnant = p.daysWithoutSale >= 30;
          return Card(
            child: ListTile(
              title: Text('${p.name} (${p.sku})', style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(
                'المورد: ${p.supplierName} | الجملة: ${p.wholesaleCost.toStringAsFixed(0)} | البيع: ${p.sellPrice.toStringAsFixed(0)} | سقف العمولة: ${p.maxFairCommission.toStringAsFixed(0)} دج${isStagnant ? ' • راكد +30 يوم' : ''}',
                style: const TextStyle(fontSize: 11.5),
              ),
              trailing: Text(
                'الكمية: ${p.stockQty}',
                style: TextStyle(fontWeight: FontWeight.w900, color: isLow ? Colors.redAccent : const Color(0xFF10B981)),
              ),
            ),
          );
        }),
      ],
    );
  }
    void _openAddProductDialog() {
    final skuC = TextEditingController();
    final nameC = TextEditingController();
    final supC = TextEditingController(text: 'مورد محلي');
    final buyC = TextEditingController();
    final sellC = TextEditingController();
    final qtyC = TextEditingController(text: '10');

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة منتج'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: skuC, decoration: const InputDecoration(labelText: 'الرمز SKU')),
                TextField(controller: nameC, decoration: const InputDecoration(labelText: 'اسم المنتج')),
                TextField(controller: supC, decoration: const InputDecoration(labelText: 'المورد وأفضل عرض')),
                TextField(controller: buyC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سعر الجملة (دج)')),
                TextField(controller: sellC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سعر البيع (دج)')),
                TextField(controller: qtyC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الكمية')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                final buy = double.tryParse(buyC.text) ?? 0;
                final sell = double.tryParse(sellC.text) ?? 0;
                final fairComm = GovernanceEngine.calculateFairCommission(
                  wholesaleCost: buy,
                  packagingCost: 0,
                  shippingBuffer: 0,
                  sellPrice: sell,
                  fairPercentOfMargin: 20,
                );
                setState(() {
                  _products.add(
                    ProductItem(
                      sku: skuC.text.trim().isEmpty ? 'SKU-${_products.length + 1}' : skuC.text.trim(),
                      name: nameC.text.trim().isEmpty ? 'منتج جديد' : nameC.text.trim(),
                      supplierName: supC.text.trim(),
                      wholesaleCost: buy,
                      sellPrice: sell,
                      maxFairCommission: fairComm,
                      stockQty: int.tryParse(qtyC.text) ?? 0,
                    ),
                  );
                });
                _saveData();
                Navigator.pop(ctx);
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }
    Widget _buildOrdersPage() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        ElevatedButton.icon(
          onPressed: _products.isEmpty ? null : _openAddOrderDialog,
          icon: const Icon(Icons.add_shopping_cart),
          label: const Text('إضافة طلبية عبر 58 ولاية'),
        ),
        const SizedBox(height: 10),
        ..._orders.map((o) {
          return Card(
            child: ListTile(
              title: Text('${o.id} • ${o.productName} (${o.wilaya})', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
              subtitle: Text('الزبون: ${o.customerName} | المصدر: ${o.channel} | العمولة: ${o.commissionAmount.toStringAsFixed(0)} دج', style: const TextStyle(fontSize: 11)),
              trailing: DropdownButton<String>(
                value: o.status,
                items: const ['مؤكد', 'مسلم', 'مرتجع']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 12))))
                    .toList(),
                onChanged: (newStatus) {
                  if (newStatus == null || newStatus == o.status) return;
                  ScopedPartner? partner;
                  for (final p in _partners) {
                    if (p.id == o.assignedPartnerId) partner = p;
                  }
                  setState(() {
                    GovernanceEngine.applyStatusTransition(
                      partner: partner,
                      oldStatus: o.status,
                      newStatus: newStatus,
                      commission: o.commissionAmount,
                    );
                    if (o.status == 'مرتجع' && newStatus != 'مرتجع') {
                      for (final pr in _products) {
                        if (pr.sku == o.productSku) pr.stockQty = (pr.stockQty - o.qty).clamp(0, 999999);
                      }
                    } else if (newStatus == 'مرتجع') {
                      for (final pr in _products) {
                        if (pr.sku == o.productSku) pr.stockQty += o.qty;
                      }
                    }
                    o.status = newStatus;
                  });
                  _saveData();
                },
              ),
            ),
          );
        }),
      ],
    );
  }
    void _openAddOrderDialog() {
    ProductItem prod = _products.first;
    ScopedPartner? partner = _partners.isNotEmpty ? _partners.first : null;
    String wilaya = kAlgeriaWilayas.firstWhere((w) => w.contains('27'), orElse: () => kAlgeriaWilayas.first);
    String channel = 'فيسبوك';
    final custC = TextEditingController();
    final commC = TextEditingController(text: prod.maxFairCommission.toStringAsFixed(0));
    bool directDeal = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تسجيل طلبية'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: custC, decoration: const InputDecoration(labelText: 'اسم / رقم هاتف الزبون')),
                  DropdownButtonFormField<String>(
                    value: wilaya,
                    items: kAlgeriaWilayas.map((w) => DropdownMenuItem(value: w, child: Text(w, style: const TextStyle(fontSize: 12)))).toList(),
                    onChanged: (v) {
                      if (v != null) setLocal(() => wilaya = v);
                    },
                  ),
                  DropdownButtonFormField<String>(
                    value: channel,
                    items: const ['فيسبوك', 'تيك توك', 'إنستغرام', 'واتساب']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setLocal(() => channel = v);
                    },
                  ),
                  DropdownButtonFormField<ProductItem>(
                    value: prod,
                    items: _products.map((p) => DropdownMenuItem(value: p, child: Text(p.name))).toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setLocal(() {
                          prod = v;
                          commC.text = v.maxFairCommission.toStringAsFixed(0);
                        });
                      }
                    },
                  ),
                  if (_partners.isNotEmpty)
                    DropdownButtonFormField<ScopedPartner>(
                      value: partner,
                      items: _partners.map((p) => DropdownMenuItem(value: p, child: Text('${p.name} (${p.title})'))).toList(),
                      onChanged: (v) => setLocal(() => partner = v),
                    ),
                  TextField(controller: commC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'العمولة (دج)')),
                  CheckboxListTile(
                    value: directDeal,
                    onChanged: (v) => setLocal(() => directDeal = v ?? false),
                    title: const Text('صفقة مباشرة موثقة', style: TextStyle(fontSize: 12)),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () {
                  final reqComm = double.tryParse(commC.text) ?? 0;
                  final error = GovernanceEngine.validateCommission(
                    partner: partner,
                    requestedCommission: reqComm,
                    productFairCommission: prod.maxFairCommission,
                    directPersonalDeal: directDeal,
                  );
                  if (error != null) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
                    return;
                  }
                  setState(() {
                    prod.stockQty = (prod.stockQty - 1).clamp(0, 999999);
                    if (partner != null && reqComm > 0) {
                      partner!.pendingCommission += reqComm;
                    }
                    _orders.insert(
                      0,
                      OrderItem(
                        id: 'ORD-${100 + _orders.length + 1}',
                        customerName: custC.text.trim().isEmpty ? 'زبون' : custC.text.trim(),
                        wilaya: wilaya,
                        channel: channel,
                        productSku: prod.sku,
                        productName: prod.name,
                        qty: 1,
                        unitPrice: prod.sellPrice,
                        unitCost: prod.wholesaleCost,
                        commissionAmount: reqComm,
                        assignedPartnerId: partner?.id ?? '',
                        status: 'مؤكد',
                      ),
                    );
                  });
                  _saveData();
                  Navigator.pop(ctx);
                },
                child: const Text('حفظ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
    Widget _buildDebtsPage() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        ElevatedButton.icon(
          onPressed: _openAddDebtDialog,
          icon: const Icon(Icons.add),
          label: const Text('إضافة دين (مورد / زبون)'),
        ),
        const SizedBox(height: 10),
        ..._debts.map(
          (d) => Card(
            child: ListTile(
              title: Text('${d.partyName} (${d.type})', style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('المتبقي: ${d.remainingAmount.toStringAsFixed(0)} دج • ${d.note}', style: const TextStyle(fontSize: 11.5)),
              trailing: TextButton(
                onPressed: () {
                  setState(() {
                    d.remainingAmount = (d.remainingAmount - 1000).clamp(0, double.infinity);
                  });
                  _saveData();
                },
                child: const Text('تسديد 1000'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _openAddDebtDialog() {
    final nameC = TextEditingController();
    final amtC = TextEditingController();
    final noteC = TextEditingController();
    String type = 'مورد';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('دين جديد'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: type,
                  items: const ['مورد', 'زبون'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) {
                    if (v != null) setLocal(() => type = v);
                  },
                ),
                TextField(controller: nameC, decoration: const InputDecoration(labelText: 'الاسم')),
                TextField(controller: amtC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ (دج)')),
                TextField(controller: noteC, decoration: const InputDecoration(labelText: 'ملاحظة')),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () {
                  final amt = double.tryParse(amtC.text) ?? 0;
                  if (nameC.text.trim().isEmpty || amt <= 0) return;
                  setState(() {
                    _debts.add(
                      DebtItem(
                        id: 'dbt_${DateTime.now().millisecondsSinceEpoch}',
                        partyName: nameC.text.trim(),
                        type: type,
                        remainingAmount: amt,
                        note: noteC.text.trim(),
                      ),
                    );
                  });
                  _saveData();
                  Navigator.pop(ctx);
                },
                child: const Text('حفظ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
    Widget _buildDepartmentsPage() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        ElevatedButton.icon(
          onPressed: _openAssignPartnerDialog,
          icon: const Icon(Icons.person_add),
          label: const Text('تعيين شريك / عضو في قسم'),
        ),
        const SizedBox(height: 10),
        ...kCompanyDepartments.map((dept) {
          final members = _partners.where((p) => p.departmentId == dept.id).toList();
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(dept.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: Color(0xFF10B981))),
                  const SizedBox(height: 4),
                  Text(dept.mission, style: const TextStyle(fontSize: 11.5)),
                  const SizedBox(height: 4),
                  Text('ضابط عدم التداخل: ${dept.conflictGuardRule}', style: const TextStyle(fontSize: 11, color: Colors.amber)),
                  const Divider(),
                  if (members.isEmpty)
                    const Text('لا يوجد عضو مُعيَّن في هذا القسم.', style: TextStyle(fontSize: 11.5, color: Colors.grey))
                  else
                    ...members.map(
                      (m) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text('${m.name} — ${m.title}', style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text('نسبة الربح: ${m.profitSharePercent.toStringAsFixed(0)}% | عمولة مسلمة: ${m.earnedCommission.toStringAsFixed(0)} دج', style: const TextStyle(fontSize: 11)),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  void _openAssignPartnerDialog() {
    final nameC = TextEditingController();
    final shareC = TextEditingController(text: '20');
    String deptId = 'dept_ops';
    String title = kDepartmentTitles['dept_ops']!.first;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تعيين عضو في قسم'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameC, decoration: const InputDecoration(labelText: 'الاسم')),
                  DropdownButtonFormField<String>(
                    value: deptId,
                    items: kCompanyDepartments.map((d) => DropdownMenuItem(value: d.id, child: Text(d.shortLabel))).toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setLocal(() {
                          deptId = v;
                          title = kDepartmentTitles[v]!.first;
                        });
                      }
                    },
                  ),
                  DropdownButtonFormField<String>(
                    value: title,
                    items: kDepartmentTitles[deptId]!.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                    onChanged: (v) {
                      if (v != null) setLocal(() => title = v);
                    },
                  ),
                  TextField(controller: shareC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'نسبة الربح (%)')),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () {
                  if (nameC.text.trim().isEmpty) return;
                  DeptRoleType role = DeptRoleType.commissionBasic;
                  if (deptId == 'dept_strategy') {
                    role = (title.contains('مؤسس') || title.contains('مستثمر'))
                        ? DeptRoleType.equityOnly
                        : DeptRoleType.executiveAndProfit;
                  } else if (deptId == 'dept_sales') {
                    role = DeptRoleType.salesAndPricing;
                  } else if (deptId == 'dept_marketing') {
                    role = DeptRoleType.marketingGrowth;
                  } else if (deptId == 'dept_ops') {
                    role = DeptRoleType.opsAndSuppliers;
                  }

                  setState(() {
                    _partners.add(
                      ScopedPartner(
                        id: 'p_${DateTime.now().millisecondsSinceEpoch}',
                        name: nameC.text.trim(),
                        departmentId: deptId,
                        title: title,
                        roleType: role,
                        profitSharePercent: double.tryParse(shareC.text) ?? 0,
                        allowExtraSalesCommission: deptId == 'dept_sales' || deptId == 'dept_marketing',
                      ),
                    );
                  });
                  _saveData();
                  Navigator.pop(ctx);
                },
                child: const Text('حفظ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
    Widget _buildStrategyAndPricingPage() {
    final buyC = TextEditingController(text: '1100');
    final packC = TextEditingController(text: '100');
    final shipC = TextEditingController(text: '150');
    final sellC = TextEditingController(text: '2200');
    final senderC = TextEditingController();
    final achieveC = TextEditingController();
    final problemC = TextEditingController();
    final actionC = TextEditingController();
    final needC = TextEditingController();
    String reportDeptId = 'dept_sales';

    return StatefulBuilder(
      builder: (context, setTabState) {
        final buy = double.tryParse(buyC.text) ?? 0;
        final pack = double.tryParse(packC.text) ?? 0;
        final ship = double.tryParse(shipC.text) ?? 0;
        final sell = double.tryParse(sellC.text) ?? 0;
        final fairComm = GovernanceEngine.calculateFairCommission(
          wholesaleCost: buy,
          packagingCost: pack,
          shippingBuffer: ship,
          sellPrice: sell,
          fairPercentOfMargin: 20,
        );
        final netUnitProfit = sell - (buy + pack + ship) - fairComm;

        return ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('حاسبة سعر المنتج والعمولة المعقولة (المبيعات والتسعير)', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: buyC, keyboardType: TextInputType.number, onChanged: (_) => setTabState(() {}), decoration: const InputDecoration(labelText: 'الجملة', isDense: true))),
                        const SizedBox(width: 6),
                        Expanded(child: TextField(controller: packC, keyboardType: TextInputType.number, onChanged: (_) => setTabState(() {}), decoration: const InputDecoration(labelText: 'تغليف', isDense: true))),
                        const SizedBox(width: 6),
                        Expanded(child: TextField(controller: shipC, keyboardType: TextInputType.number, onChanged: (_) => setTabState(() {}), decoration: const InputDecoration(labelText: 'شحن', isDense: true))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(controller: sellC, keyboardType: TextInputType.number, onChanged: (_) => setTabState(() {}), decoration: const InputDecoration(labelText: 'سعر البيع (دج)', isDense: true)),
                    const SizedBox(height: 8),
                    Text('العمولة المعقولة المقترحة: ${fairComm.toStringAsFixed(0)} دج', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF10B981))),
                    Text('صافي ربح الوحدة بعد التكاليف والعمولة: ${netUnitProfit.toStringAsFixed(0)} دج', style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('تقرير أسبوعي إلى مكتب التخطيط الاستراتيجي والمالي', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: reportDeptId,
                      items: kCompanyDepartments
                          .where((d) => d.requiresWeeklyReportToStrategy)
                          .map((d) => DropdownMenuItem(value: d.id, child: Text(d.shortLabel)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setTabState(() => reportDeptId = v);
                      },
                    ),
                    TextField(controller: senderC, decoration: const InputDecoration(labelText: 'المرسل وصفته', isDense: true)),
                    TextField(controller: achieveC, decoration: const InputDecoration(labelText: 'إنجازات الأسبوع', isDense: true)),
                    TextField(controller: problemC, decoration: const InputDecoration(labelText: 'المشكلة أو الاختناق', isDense: true)),
                    TextField(controller: actionC, decoration: const InputDecoration(labelText: 'الحل المنفذ داخل القسم', isDense: true)),
                    TextField(controller: needC, decoration: const InputDecoration(labelText: 'المطلوب من التخطيط الاستراتيجي', isDense: true)),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {
                        if (achieveC.text.trim().isEmpty) return;
                        final dept = kCompanyDepartments.firstWhere((d) => d.id == reportDeptId);
                        setState(() {
                          _reports.insert(
                            0,
                            WeeklyDeptReport(
                              id: 'rep_${DateTime.now().millisecondsSinceEpoch}',
                              departmentId: dept.id,
                              departmentName: dept.name,
                              submittedBy: senderC.text.trim().isEmpty ? dept.shortLabel : senderC.text.trim(),
                              achievements: achieveC.text.trim(),
                              mainProblem: problemC.text.trim(),
                              immediateAction: actionC.text.trim(),
                              neededDecisionFromStrategy: needC.text.trim(),
                              weekDate: DateTime.now().toIso8601String().split('T').first,
                            ),
                          );
                        });
                        _saveData();
                        achieveC.clear();
                        problemC.clear();
                        actionC.clear();
                        needC.clear();
                      },
                      child: const Text('إرسال للتخطيط الاستراتيجي'),
                    ),
                    const Divider(),
                    ..._reports.map(
                      (r) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('${r.departmentName} • ${r.weekDate}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                        subtitle: Text('الإنجاز: ${r.achievements}\nالمشكلة: ${r.mainProblem} | الحل: ${r.immediateAction}\nالقرار المطلوب: ${r.neededDecisionFromStrategy}', style: const TextStyle(fontSize: 11)),
                        trailing: r.approvedByStrategy
                            ? const Text('معتمد ✓', style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w900))
                            : TextButton(
                                onPressed: () {
                                  setState(() => r.approvedByStrategy = true);
                                  _saveData();
                                },
                                child: const Text('اعتماد'),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
