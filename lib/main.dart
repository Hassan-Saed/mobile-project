import 'package:flutter/material.dart';
// استيراد مكتبات فايربيز
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // محاولة تشغيل فايربيز (هتشتغل لما التيم ليدر يديكي الإعدادات)
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint("Firebase not configured yet: $e");
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'أوردرات المصانع',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF1B3A2F),
      ),
      home: const FactoryOrdersPage(),
    );
  }
}

class FactoryOrdersPage extends StatefulWidget {
  const FactoryOrdersPage({super.key});

  @override
  State<FactoryOrdersPage> createState() => _FactoryOrdersPageState();
}

class _FactoryOrdersPageState extends State<FactoryOrdersPage> {
  // داتا احتياطية في حالة مفيش فايربيز متوصل
  final List<Map<String, dynamic>> _dummyOrders = [
    {
      'title': 'طلب المصنع (123) - داتا تجريبية',
      'subtitle': 'مهمة يومية - قسم التغليف',
      'progress': 0.75,
      'date': '2026-07-28',
      'isChecked': false,
    },
    {
      'title': 'طلب المصنع (124) - داتا تجريبية',
      'subtitle': 'مهمة يومية - قسم الإنتاج',
      'progress': 0.40,
      'date': '2026-07-27',
      'isChecked': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            'أوردرات المصانع',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.white),
          ),
          actions: [
            IconButton(icon: const Icon(Icons.search, color: Colors.white), onPressed: () {}),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 10, bottom: 20),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A4B3F),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const TextField(
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'ابحث عن أوردر...',
                    hintStyle: TextStyle(color: Colors.white54),
                    border: InputBorder.none,
                    icon: Icon(Icons.search, color: Colors.white54),
                  ),
                ),
              ),
              Expanded(
                // هنا بنستخدم StreamBuilder عشان لو الفايربيز شغال يسحب منه مباشرة
                child: StreamBuilder<QuerySnapshot>(
                  stream: _getOrdersFromFirebase(),
                  builder: (context, snapshot) {
                    // لو مفيش فايربيز أو مفيش داتا، هنعرض الداتا التجريبية
                    List<dynamic> ordersToDisplay = _dummyOrders;
                    
                    if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                      ordersToDisplay = snapshot.data!.docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return {
                          'title': data['title'] ?? 'طلب جديد',
                          'subtitle': data['subtitle'] ?? '','progress': (data['progress'] ?? 0.0).toDouble(),
                          'date': data['date'] ?? '',
                          'isChecked': data['isChecked'] ?? false,
                        };
                      }).toList();
                    }

                    return ListView.builder(
                      itemCount: ordersToDisplay.length,
                      itemBuilder: (context, index) {
                        return _buildAnimatedOrderCard(ordersToDisplay[index], index);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {},
          backgroundColor: const Color(0xFFF0DBA6),
          icon: const Icon(Icons.add, color: Colors.black),
          label: const Text('إضافة جديدة', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: const Color(0xFF1B3A2F),
          selectedItemColor: const Color(0xFFF0DBA6),
          unselectedItemColor: Colors.white54,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
            BottomNavigationBarItem(icon: Icon(Icons.list), label: 'الأوردرات'),
            BottomNavigationBarItem(icon: Icon(Icons.history), label: 'السجل'),
            BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'الإعدادات'),
          ],
        ),
      ),
    );
  }

  // دالة بتجيب الداتا من الفايربيز (مجموعة اسمها orders)
  Stream<QuerySnapshot>? _getOrdersFromFirebase() {
    try {
      return FirebaseFirestore.instance.collection('orders').snapshots();
    } catch (e) {
      return null;
    }
  }

  Widget _buildAnimatedOrderCard(Map<String, dynamic> order, int index) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 600 + (index * 200)),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, double value, Widget? child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order['title'],
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              order['subtitle'],
                              style: const TextStyle(fontSize: 12, color: Colors.black54),
                            ),],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            order['isChecked'] = !order['isChecked'];
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: order['isChecked'] ? const Color(0xFF8BC34A) : Colors.transparent,
                            border: Border.all(
                              color: order['isChecked'] ? const Color(0xFF8BC34A) : Colors.black26,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: order['isChecked']
                              ? const Icon(Icons.check, size: 18, color: Colors.white)
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        '${(order['progress'] * 100).toInt()}%',
                        style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: TweenAnimationBuilder<double>(
                            duration: const Duration(seconds: 1),
                            tween: Tween<double>(begin: 0.0, end: (order['progress'] as num).toDouble()),
                            curve: Curves.easeInOut,
                            builder: (context, double val, Widget? child) {
                              return LinearProgressIndicator(
                                value: val,
                                backgroundColor: Colors.grey.shade200,
                                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF8BC34A)),
                                minHeight: 8,
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      order['date'],
                      style: const TextStyle(fontSize: 10, color: Colors.black38),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}    