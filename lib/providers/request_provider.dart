import 'package:flutter/foundation.dart';

import '../models/request_post.dart';
import '../services/firestore_service.dart';

class RequestProvider extends ChangeNotifier {
  final FirestoreService service = FirestoreService();

  Stream<List<RequestPost>> watchRequests() => service.watchRequests();

  Future<void> createRequest(RequestPost post) => service.createRequest(post);

  Future<void> createRequestData(Map<String, dynamic> data) =>
      service.createRequestData(data);
}
