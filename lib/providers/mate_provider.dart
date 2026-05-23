import 'package:flutter/foundation.dart';

import '../models/mate.dart';
import '../services/firestore_service.dart';

class MateProvider extends ChangeNotifier {
  final FirestoreService service = FirestoreService();

  Stream<List<Mate>> watchMates() => service.watchMates();
}
